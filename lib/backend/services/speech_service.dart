import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/models/app_language.dart';

/// Metni sesli okur (Bulut'un konuşması, kartlar, yönergeler).
abstract class SpeechService {
  /// Konuşma bitince tamamlanır. Yeni bir [speak] öncekini keser.
  Future<void> speak(String text);
  Future<void> stop();
}

/// Uygulamanın tek sesi: yumuşak, yavaş ve sakin.
///
/// Otizmli çocuklar için hızlı ve yüksek perdeli sesler rahatsız edici
/// olabildiğinden konuşma normalden yavaş, perde hafif düşük tutulur ve
/// cümleler arasında kısa nefes payları bırakılır.
abstract final class SoothingVoice {
  /// iOS'ta 0.5 normal hızdır.
  static const rate = 0.42;
  static const pitch = 0.95;
  static const volume = 0.9;

  /// Cümleler arasındaki sessizlik.
  static const sentencePause = Duration(milliseconds: 450);

  /// En doğal sesi seçmek için kalite sırası (iOS).
  static const qualityOrder = ['premium', 'enhanced', 'default'];

  static List<String> splitSentences(String text) => text
      .split(RegExp(r'(?<=[.!?…])\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

class TtsSpeechService implements SpeechService {
  TtsSpeechService(this._language);

  final AppLanguage _language;
  final _tts = FlutterTts();
  Future<void>? _ready;

  /// Her [speak]/[stop] çağrısında artar; eski konuşmanın kalan cümleleri atlanır.
  int _generation = 0;

  Future<void> _setUp() async {
    await _tts.setSharedInstance(true);
    // Mikrofonla (sohbet, telsiz) aynı ses oturumunu paylaşır ve
    // kulaklık yerine hoparlörden çalar.
    await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playAndRecord, [
      IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
      IosTextToSpeechAudioCategoryOptions.allowBluetooth,
      IosTextToSpeechAudioCategoryOptions.mixWithOthers,
    ], IosTextToSpeechAudioMode.spokenAudio);
    await _tts.setLanguage(_language.voice);
    await _tts.setSpeechRate(SoothingVoice.rate);
    await _tts.setPitch(SoothingVoice.pitch);
    await _tts.setVolume(SoothingVoice.volume);
    await _tts.awaitSpeakCompletion(true);

    final voice = await _bestVoice();
    if (voice != null) await _tts.setVoice(voice);
  }

  Future<Map<String, String>?> _bestVoice() async {
    final voices = (await _tts.getVoices as List? ?? const [])
        .cast<Map>()
        .map((v) => v.map((k, val) => MapEntry('$k', '$val')))
        .where(
          (v) => (v['locale'] ?? '').toLowerCase().startsWith(_language.code),
        )
        .toList();
    if (voices.isEmpty) return null;
    int rank(Map<String, String> v) {
      final i = SoothingVoice.qualityOrder.indexOf(v['quality'] ?? 'default');
      return i == -1 ? SoothingVoice.qualityOrder.length : i;
    }

    voices.sort((a, b) => rank(a).compareTo(rank(b)));
    return voices.first;
  }

  @override
  Future<void> speak(String text) async {
    await (_ready ??= _setUp());
    final generation = ++_generation;
    await _tts.stop();
    for (final sentence in SoothingVoice.splitSentences(text)) {
      if (generation != _generation) return;
      await _tts.speak(sentence);
      if (generation != _generation) return;
      await Future<void>.delayed(SoothingVoice.sentencePause);
    }
  }

  @override
  Future<void> stop() async {
    _generation++;
    await _tts.stop();
  }
}

/// Ebeveyn "Sesler"i kapattığında kullanılır: yazılar ekranda kalır, ses çıkmaz.
class SilentSpeechService implements SpeechService {
  const SilentSpeechService();

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

/// Testler için: yalnızca konsola yazar ve söylenenleri biriktirir.
class DebugSpeechService implements SpeechService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
    debugPrint('[Konuşma] $text');
  }

  @override
  Future<void> stop() async {}
}

/// Her zaman konuşan ses. Yalnızca Kartlar doğrudan kullanır: kart, çocuğun
/// kendi sözüdür. Uygulamanın sözleri için `guideSpeechProvider` kullanın.
final speechServiceProvider = Provider<SpeechService>(
  (ref) => TtsSpeechService(ref.watch(languageProvider)),
);
