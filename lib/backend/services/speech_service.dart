import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Metni sesli okur (konuşma kartları, okuma bilmeyen çocuklar için yönergeler).
abstract class SpeechService {
  Future<void> speak(String text);
  Future<void> stop();
}

/// Şimdilik yalnızca konsola yazar.
///
/// TODO(ses): `flutter_tts` ile Türkçe (tr-TR), yavaş ve sakin bir sesle okuma.
class DebugSpeechService implements SpeechService {
  @override
  Future<void> speak(String text) async => debugPrint('[Konuşma] $text');

  @override
  Future<void> stop() async {}
}

final speechServiceProvider = Provider<SpeechService>(
  (ref) => DebugSpeechService(),
);
