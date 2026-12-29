import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'package:otizm_destek/backend/models/walkie.dart';
import 'package:otizm_destek/backend/services/simulator_audio.dart';
import 'package:otizm_destek/backend/services/walkie_service.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'firestore_refs.dart';

/// Canlı telsiz: ses iki cihaz arasında doğrudan (WebRTC) akar; Firestore
/// yalnızca bağlantının kurulması için kullanılır (sinyalleşme).
///
/// `children/{id}/walkieLive/channel` belgesi:
/// ```
/// parentHereAt, childHereAt   ekranda olanların son "buradayım" zamanı
/// childReady                  çocuğun bu girişe özel numarası
/// offer  { id, for, sdp, type }   ebeveynin teklifi (for = childReady)
/// answer { for, sdp, type }       çocuğun yanıtı (for = offer.id)
///   parentCandidates/, childCandidates/   ağ adayları { offerId, ... }
/// ```
/// Ebeveyn teklif eder, çocuk yanıtlar. Çocuk her girişte yeni bir
/// `childReady` yazar; ebeveyn bunu görünce yeni bir bağlantı kurar. Böylece
/// iki taraftan hangisi önce gelirse gelsin, ya da biri yeniden girerse,
/// bağlantı kendiliğinden yenilenir.
class WebRtcWalkieService implements WalkieService {
  WebRtcWalkieService(this._refs);

  final FirestoreRefs _refs;

  @override
  WalkieLink open(String childId, WalkieRole role) =>
      _WebRtcLink(_refs.walkieChannel(childId), role);

  @override
  Stream<WalkiePresence> watchPresence(String childId) => _refs
      .walkieChannel(childId)
      .snapshots()
      .map((snapshot) => _presence(snapshot.data()));
}

WalkiePresence _presence(Map<String, dynamic>? data) => WalkiePresence(
  parentHereAt: _time(data?['parentHereAt']),
  childHereAt: _time(data?['childHereAt']),
);

DateTime? _time(Object? value) =>
    value is int ? DateTime.fromMillisecondsSinceEpoch(value) : null;

class _WebRtcLink implements WalkieLink {
  _WebRtcLink(this._channel, this.role);

  static const _iceServers = {
    'iceServers': [
      {
        'urls': [
          'stun:stun.l.google.com:19302',
          'stun:stun1.l.google.com:19302',
        ],
      },
    ],
    'sdpSemantics': 'unified-plan',
  };

  /// Bağlantı koparsa ebeveyn bu süre sonra yeniden teklif eder.
  static const _reconnectAfter = Duration(seconds: 4);

  /// Teklif yanıtsız kalırsa veya hata çıkarsa bu süre sonra yenilenir.
  static const _offerTimeout = Duration(seconds: 15);

  final JsonDoc _channel;
  final WalkieRole role;
  final _states = StreamController<WalkieState>.broadcast();
  WalkieState _state = const WalkieState();

  final _simulatorAudio = SimulatorAudioGuard();
  MediaStream? _mic;
  RTCPeerConnection? _pc;
  RTCDataChannel? _talk;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _channelSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _candidateSub;
  Timer? _heartbeat;
  Timer? _reconnect;
  Map<String, dynamic>? _lastData;

  /// Sinyal olayları sırayla işlenir; iki teklif iç içe geçmesin.
  Future<void> _queue = Future.value();

  /// Çocuk: bu girişin numarası. Ebeveyn: en son teklif ettiği numara.
  String? _ready;

  /// Şu anki bağlantı denemesi.
  String? _offerId;
  bool _remoteSet = false;
  final _pendingCandidates = <RTCIceCandidate>[];
  bool _joined = false;
  bool _left = false;

  bool get _isParent => role == WalkieRole.parent;
  WalkieRole get _peerRole => _isParent ? WalkieRole.child : WalkieRole.parent;
  String get _hereField => _isParent ? 'parentHereAt' : 'childHereAt';
  String get _myCandidates =>
      _isParent ? 'parentCandidates' : 'childCandidates';
  String get _peerCandidates =>
      _isParent ? 'childCandidates' : 'parentCandidates';

  @override
  WalkieState get state => _state;

  @override
  Stream<WalkieState> get states => _states.stream;

  void _emit(WalkieState next) {
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  @override
  Future<void> join() async {
    if (_joined) return;
    _joined = true;
    _emit(const WalkieState());

    await _simulatorAudio.open();
    try {
      _mic = await navigator.mediaDevices.getUserMedia({
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
        'video': false,
      });
      // Düğmeye basılana kadar mikrofon kapalı (sessizlik gider).
      for (final track in _mic!.getAudioTracks()) {
        track.enabled = false;
      }
    } catch (e) {
      debugPrint('Telsiz: mikrofon açılamadı: $e');
      _emit(_state.copyWith(microphoneAllowed: false));
    }
    if (_left) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (_isParent) {
      await _channel.set({_hereField: now}, SetOptions(merge: true));
    } else {
      _ready = IdGenerator.id('hazir');
      await _channel.set({
        _hereField: now,
        'childReady': _ready,
      }, SetOptions(merge: true));
    }
    _emit(_state.copyWith(status: WalkieStatus.waitingForPeer));

    _heartbeat = Timer.periodic(WalkiePresence.heartbeat, (_) {
      _channel.set({
        _hereField: DateTime.now().millisecondsSinceEpoch,
      }, SetOptions(merge: true)).ignore();
      // Diğer taraf sessizce kaybolduysa (uygulama kapandı) fark edilsin.
      final data = _lastData;
      if (data != null) _enqueue(() => _onChannel(data));
    });
    _channelSub = _channel.snapshots().listen((snapshot) {
      final data = snapshot.data() ?? const <String, dynamic>{};
      _lastData = data;
      _enqueue(() => _onChannel(data));
    });
  }

  void _enqueue(Future<void> Function() step) {
    _queue = _queue.then((_) => _left ? null : step()).catchError((Object e) {
      debugPrint('Telsiz: $e');
    });
  }

  Future<void> _onChannel(Map<String, dynamic> data) async {
    final peerHere = _presence(data).isHere(_peerRole);
    if (!peerHere) {
      if (_pc != null || _state.status != WalkieStatus.waitingForPeer) {
        await _closeConnection();
        if (_isParent) _ready = null;
        _emit(
          _state.copyWith(
            status: WalkieStatus.waitingForPeer,
            peerTalking: false,
            talking: false,
          ),
        );
      }
      return;
    }

    if (_isParent) {
      final ready = data['childReady'] as String?;
      if (ready != null && ready != _ready) await _offer(ready);
      final answer = data['answer'] as Map<String, dynamic>?;
      if (answer != null &&
          answer['for'] == _offerId &&
          !_remoteSet &&
          _pc != null) {
        await _pc!.setRemoteDescription(
          RTCSessionDescription(
            answer['sdp'] as String,
            answer['type'] as String,
          ),
        );
        await _remoteReady();
      }
    } else {
      final offer = data['offer'] as Map<String, dynamic>?;
      if (offer != null && offer['for'] == _ready && offer['id'] != _offerId) {
        await _answer(offer);
      }
    }
  }

  /// Ebeveyn: [ready] numaralı çocuk girişine yeni bir bağlantı teklif eder.
  Future<void> _offer(String ready) async {
    _ready = ready;
    final offerId = IdGenerator.id('teklif');
    await _startConnection(offerId);
    await _clearCandidates();

    final talk = await _pc!.createDataChannel(
      'konusma',
      RTCDataChannelInit()..ordered = true,
    );
    _wireTalk(talk);

    final offer = await _pc!.createOffer({'offerToReceiveAudio': true});
    await _pc!.setLocalDescription(offer);
    await _channel.set({
      'offer': {
        'id': offerId,
        'for': ready,
        'sdp': offer.sdp,
        'type': offer.type,
      },
      'answer': null,
    }, SetOptions(merge: true));
  }

  /// Çocuk: ebeveynin teklifini yanıtlar.
  Future<void> _answer(Map<String, dynamic> offer) async {
    final offerId = offer['id'] as String;
    await _startConnection(offerId);
    _pc!.onDataChannel = _wireTalk;

    await _pc!.setRemoteDescription(
      RTCSessionDescription(offer['sdp'] as String, offer['type'] as String),
    );
    await _remoteReady();
    final answer = await _pc!.createAnswer();
    await _pc!.setLocalDescription(answer);
    await _channel.update({
      'answer': {'for': offerId, 'sdp': answer.sdp, 'type': answer.type},
    });
  }

  Future<void> _startConnection(String offerId) async {
    await _closeConnection();
    if (_isParent) _offerAgainAfter(_offerTimeout);
    _offerId = offerId;
    _remoteSet = false;
    _pendingCandidates.clear();
    _emit(
      _state.copyWith(
        status: WalkieStatus.connecting,
        talking: false,
        peerTalking: false,
      ),
    );

    final pc = await createPeerConnection(_iceServers);
    _pc = pc;
    final mic = _mic;
    if (mic != null) {
      for (final track in mic.getAudioTracks()) {
        await pc.addTrack(track, mic);
      }
    } else {
      // Mikrofon yoksa yalnızca dinler.
      await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
      );
    }

    pc.onIceCandidate = (candidate) {
      if (candidate.candidate == null || _left) return;
      _channel.collection(_myCandidates).add({
        'offerId': offerId,
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      }).ignore();
    };
    pc.onConnectionState = (connection) => _onConnection(offerId, connection);

    _candidateSub = _channel
        .collection(_peerCandidates)
        .where('offerId', isEqualTo: offerId)
        .snapshots()
        .listen((snapshot) {
          for (final change in snapshot.docChanges) {
            if (change.type != DocumentChangeType.added) continue;
            final c = change.doc.data()!;
            _addRemoteCandidate(
              RTCIceCandidate(
                c['candidate'] as String?,
                c['sdpMid'] as String?,
                c['sdpMLineIndex'] as int?,
              ),
            );
          }
        });
  }

  void _onConnection(String offerId, RTCPeerConnectionState connection) {
    if (_left || offerId != _offerId) return;
    switch (connection) {
      case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
        _reconnect?.cancel();
        // Telsiz sesi ahizeden değil hoparlörden gelsin.
        Helper.setSpeakerphoneOn(true).ignore();
        _emit(_state.copyWith(status: WalkieStatus.connected));
      case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected ||
          RTCPeerConnectionState.RTCPeerConnectionStateFailed:
        _emit(
          _state.copyWith(
            status: WalkieStatus.connecting,
            talking: false,
            peerTalking: false,
          ),
        );
        if (_isParent) _offerAgainAfter(_reconnectAfter);
      default:
        break;
    }
  }

  /// Ebeveyn: [delay] sonra hâlâ bağlı değilse yeniden teklif eder.
  void _offerAgainAfter(Duration delay) {
    _reconnect?.cancel();
    _reconnect = Timer(delay, () {
      final ready = _ready;
      if (_state.status == WalkieStatus.connected || ready == null) return;
      _enqueue(() => _offer(ready));
    });
  }

  void _addRemoteCandidate(RTCIceCandidate candidate) {
    if (!_remoteSet) {
      _pendingCandidates.add(candidate);
      return;
    }
    _pc?.addCandidate(candidate).ignore();
  }

  Future<void> _remoteReady() async {
    _remoteSet = true;
    for (final c in _pendingCandidates) {
      await _pc?.addCandidate(c);
    }
    _pendingCandidates.clear();
  }

  /// Eski denemelerin ağ adayları birikmesin (yalnızca ebeveyn temizler).
  Future<void> _clearCandidates() async {
    final batch = _channel.firestore.batch();
    for (final name in ['parentCandidates', 'childCandidates']) {
      final old = await _channel.collection(name).get();
      for (final doc in old.docs) {
        batch.delete(doc.reference);
      }
    }
    await batch.commit();
  }

  void _wireTalk(RTCDataChannel channel) {
    _talk = channel;
    channel.onMessage = (message) {
      if (message.isBinary) return;
      _emit(_state.copyWith(peerTalking: message.text == 'konusuyor'));
    };
    channel.onDataChannelState = (s) {
      if (s == RTCDataChannelState.RTCDataChannelClosed) {
        _emit(_state.copyWith(peerTalking: false));
      }
    };
  }

  void _setMic(bool on) {
    for (final track in _mic?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      track.enabled = on;
    }
  }

  /// Karşıdan gelen ses verisi (bayt); cihaz testlerinde sesin gerçekten
  /// aktığını doğrulamak için.
  @visibleForTesting
  Future<int> receivedAudioBytes() async {
    final reports = await _pc?.getStats() ?? const <StatsReport>[];
    var total = 0;
    for (final r in reports) {
      if (r.type == 'inbound-rtp' && r.values['kind'] == 'audio') {
        total += (r.values['bytesReceived'] as num?)?.toInt() ?? 0;
      }
    }
    return total;
  }

  @override
  Future<TalkRefusal?> startTalking() async {
    if (!_state.microphoneAllowed) return TalkRefusal.noMicrophone;
    if (_state.status != WalkieStatus.connected) {
      return TalkRefusal.notConnected;
    }
    if (_state.peerTalking) return TalkRefusal.peerTalking;
    _setMic(true);
    _talk?.send(RTCDataChannelMessage('konusuyor')).ignore();
    _emit(_state.copyWith(talking: true));
    return null;
  }

  @override
  Future<void> stopTalking() async {
    _setMic(false);
    if (!_state.talking) return;
    _talk?.send(RTCDataChannelMessage('sustu')).ignore();
    _emit(_state.copyWith(talking: false));
  }

  Future<void> _closeConnection() async {
    await _candidateSub?.cancel();
    _candidateSub = null;
    _reconnect?.cancel();
    final talk = _talk;
    final pc = _pc;
    _talk = null;
    _pc = null;
    _offerId = null;
    await talk?.close();
    await pc?.close();
  }

  @override
  Future<void> leave() async {
    if (_left) return;
    _left = true;
    _setMic(false);
    _heartbeat?.cancel();
    await _channelSub?.cancel();
    await _queue;
    await _closeConnection();
    final mic = _mic;
    _mic = null;
    if (mic != null) {
      for (final track in mic.getTracks()) {
        await track.stop();
      }
      await mic.dispose();
    }
    await _simulatorAudio.close();
    if (_joined) {
      await _channel
          .set({
            _hereField: null,
            if (_isParent) ...{'offer': null, 'answer': null},
            if (!_isParent) 'childReady': null,
          }, SetOptions(merge: true))
          .catchError((Object _) {});
    }
    await _states.close();
  }
}
