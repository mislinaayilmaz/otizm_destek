import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Kaydı bitmiş kısa ses.
class RecordedClip {
  const RecordedClip(this.bytes, this.durationMs);

  final Uint8List bytes;
  final int durationMs;
}

/// Telsiz için bas-konuş kaydı.
abstract class VoiceRecorder {
  Future<bool> hasPermission();
  Future<void> start();

  /// Kaydı bitirir; çok kısa veya başarısızsa `null`.
  Future<RecordedClip?> stop();
  Future<void> cancel();
}

/// Telsiz mesajlarını çalar.
abstract class VoicePlayer {
  Future<void> play(Uint8List audio);
  Future<void> stop();

  /// Çalma bitince olay yayar.
  Stream<void> get onComplete;
}

class DeviceVoiceRecorder implements VoiceRecorder {
  /// Bundan kısa basışlar yanlışlıkla sayılır ve gönderilmez.
  static const _minDuration = Duration(milliseconds: 600);

  final _recorder = AudioRecorder();
  DateTime? _startedAt;

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/walkie_${DateTime.now().millisecondsSinceEpoch}.m4a';
    // Konuşma için düşük bit hızı yeterli: 20 sn ≈ 80 KB.
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 32000,
        sampleRate: 22050,
        numChannels: 1,
        noiseSuppress: true,
      ),
      path: path,
    );
    _startedAt = DateTime.now();
  }

  @override
  Future<RecordedClip?> stop() async {
    final path = await _recorder.stop();
    final startedAt = _startedAt;
    _startedAt = null;
    if (path == null || startedAt == null) return null;

    final file = File(path);
    final duration = DateTime.now().difference(startedAt);
    final bytes = await file.readAsBytes();
    await file.delete();
    if (duration < _minDuration) return null;
    return RecordedClip(bytes, duration.inMilliseconds);
  }

  @override
  Future<void> cancel() async {
    _startedAt = null;
    await _recorder.cancel();
  }
}

class DeviceVoicePlayer implements VoicePlayer {
  final _player = AudioPlayer();

  @override
  Future<void> play(Uint8List audio) async {
    await _player.stop();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/walkie_play.m4a');
    await file.writeAsBytes(audio, flush: true);
    await _player.play(DeviceFileSource(file.path));
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;
}

/// Testler için: kayıt ve çalma yapılmış gibi davranır.
class FakeVoiceRecorder implements VoiceRecorder {
  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> start() async {}

  @override
  Future<RecordedClip?> stop() async =>
      RecordedClip(Uint8List.fromList(const [1, 2, 3]), 1500);

  @override
  Future<void> cancel() async {}
}

class FakeVoicePlayer implements VoicePlayer {
  final _complete = StreamController<void>.broadcast();
  int plays = 0;

  @override
  Future<void> play(Uint8List audio) async {
    plays++;
    _complete.add(null);
  }

  @override
  Future<void> stop() async {}

  @override
  Stream<void> get onComplete => _complete.stream;
}

final voiceRecorderProvider = Provider<VoiceRecorder>(
  (ref) => DeviceVoiceRecorder(),
);

final voicePlayerProvider = Provider<VoicePlayer>((ref) => DeviceVoicePlayer());
