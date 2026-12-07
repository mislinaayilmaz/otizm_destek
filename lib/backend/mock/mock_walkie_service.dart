import 'dart:async';

import 'package:otizm_destek/backend/models/walkie.dart';
import 'package:otizm_destek/backend/services/walkie_service.dart';

import 'mock_database.dart';

/// Bellek içi telsiz: ses taşımaz ama bağlantı, sıra ve "konuşuyor"
/// durumlarını gerçeğiyle aynı kurallarla yürütür (testler ve demo için).
class MockWalkieService implements WalkieService {
  MockWalkieService(this._db);

  final MockDatabase _db;
  final _channels = <String, Map<WalkieRole, _MockLink>>{};

  @override
  WalkieLink open(String childId, WalkieRole role) =>
      _MockLink(this, childId, role);

  @override
  Stream<WalkiePresence> watchPresence(String childId) =>
      _db.watch(() => _db.walkiePresence[childId] ?? const WalkiePresence());

  void _join(_MockLink link) {
    final channel = _channels.putIfAbsent(link.childId, () => {});
    channel[link.role] = link;
    _setPresence(link, DateTime.now());
    _refresh(channel);
  }

  void _leave(_MockLink link) {
    final channel = _channels[link.childId];
    if (channel == null || channel[link.role] != link) return;
    channel.remove(link.role);
    _setPresence(link, null);
    _refresh(channel);
  }

  void _setPresence(_MockLink link, DateTime? at) {
    final current = _db.walkiePresence[link.childId] ?? const WalkiePresence();
    _db.walkiePresence[link.childId] = link.role == WalkieRole.parent
        ? WalkiePresence(parentHereAt: at, childHereAt: current.childHereAt)
        : WalkiePresence(parentHereAt: current.parentHereAt, childHereAt: at);
    _db.notifyChanged();
  }

  _MockLink? _peerOf(_MockLink link) => _channels[link.childId]?[link.peerRole];

  void _refresh(Map<WalkieRole, _MockLink> channel) {
    final both = channel.length == 2;
    for (final link in channel.values) {
      final peer = _peerOf(link);
      link._emit(
        link.state.copyWith(
          status: both ? WalkieStatus.connected : WalkieStatus.waitingForPeer,
          talking: both && link.state.talking,
          peerTalking: both && (peer?.state.talking ?? false),
        ),
      );
    }
  }
}

class _MockLink implements WalkieLink {
  _MockLink(this._service, this.childId, this.role);

  final MockWalkieService _service;
  final String childId;
  final WalkieRole role;
  final _states = StreamController<WalkieState>.broadcast();
  WalkieState _state = const WalkieState();
  bool _joined = false;

  WalkieRole get peerRole =>
      role == WalkieRole.parent ? WalkieRole.child : WalkieRole.parent;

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
    _service._join(this);
  }

  @override
  Future<TalkRefusal?> startTalking() async {
    if (_state.status != WalkieStatus.connected) {
      return TalkRefusal.notConnected;
    }
    if (_state.peerTalking) return TalkRefusal.peerTalking;
    _setTalking(true);
    return null;
  }

  @override
  Future<void> stopTalking() async {
    if (_state.talking) _setTalking(false);
  }

  void _setTalking(bool talking) {
    _emit(_state.copyWith(talking: talking));
    final peer = _service._peerOf(this);
    peer?._emit(peer.state.copyWith(peerTalking: talking));
  }

  @override
  Future<void> leave() async {
    if (!_joined) return;
    _joined = false;
    await stopTalking();
    _service._leave(this);
    await _states.close();
  }
}
