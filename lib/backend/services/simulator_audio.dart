import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

/// iOS simülatöründe telsizin uygulamayı kapatmasını önler.
///
/// Simülatörün ses servisi, WebRTC mikrofonu ilk kez açarken yaklaşık her iki
/// denemeden birinde kilitlenir ve iOS uygulamayı kapatır ("RPC timeout.
/// Apparently deadlocked"). Mikrofon önceden açık tutulursa kilitlenme olmaz.
/// Gerçek iPhone'da WebRTC başka bir ses birimi kullanır; orada hiçbir şey yapmaz.
class SimulatorAudioGuard {
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _audio;

  static final _onSimulator =
      Platform.isIOS && Platform.resolvedExecutable.contains('CoreSimulator');

  Future<void> open() async {
    if (!_onSimulator) return;
    final recorder = _recorder = AudioRecorder();
    try {
      if (!await recorder.hasPermission()) return;
      final stream = await recorder.startStream(
        const RecordConfig(encoder: AudioEncoder.pcm16bits),
      );
      final started = Completer<void>();
      // Ses kullanılmaz; yalnızca mikrofonun gerçekten açıldığı beklenir.
      _audio = stream.listen((_) {
        if (!started.isCompleted) started.complete();
      });
      await started.future.timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Simülatör mikrofonu hazırlanamadı: $e');
    }
  }

  Future<void> close() async {
    await _audio?.cancel();
    await _recorder?.dispose();
    _audio = null;
    _recorder = null;
  }
}
