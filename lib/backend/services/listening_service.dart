import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/models/app_language.dart';

/// Çocuğun söylediklerini yazıya çevirir (Bulut ile sohbet).
///
/// Konuşmalar yalnızca telefonda yazıya çevrilir: ses internete gitmez ve
/// hiçbir yere kaydedilmez. Telefon bunu desteklemiyorsa mikrofon kapanır,
/// çocuk resimlerle konuşur.
abstract class ListeningService {
  /// Mikrofon izni önceden verilmiş mi? İzin penceresi açmaz.
  Future<bool> isAllowed();

  /// İzin ister ve cihazın desteklediğini kontrol eder. Telefonda çevirmenin
  /// desteklenmediği ancak ilk [listen] denemesinde anlaşılır; ondan sonra
  /// `false` döner.
  Future<bool> initialize();

  /// [onResult] konuşma sürerken de çağrılır; [isFinal] cümle bitince `true` olur.
  /// [onDone] çocuk sustuğunda (veya süre dolduğunda) çağrılır.
  /// [onLevel] sesin yüksekliğini 0–1 arasında verir (animasyon için).
  /// [patience]: ilk söz için ne kadar beklenir; verilmezse kısa beklenir.
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    void Function(double level)? onLevel,
    Duration? patience,
  });

  Future<void> stop();
}

class DeviceListeningService implements ListeningService {
  DeviceListeningService({
    SpeechToText? speech,
    this._language = AppLanguage.turkish,
  }) : _speech = speech ?? SpeechToText();

  final AppLanguage _language;
  final SpeechToText _speech;
  bool? _available;
  void Function()? _onDone;

  /// Çocuklar cümle arasında uzun duraklayabilir; hemen kesmeyelim.
  static const _pause = Duration(seconds: 3);
  static const _longestAnswer = Duration(seconds: 20);

  @override
  Future<bool> isAllowed() => _speech.hasPermission;

  @override
  Future<bool> initialize() async {
    return _available ??= await _speech.initialize(
      onError: (_) => _finish(),
      onStatus: (status) {
        if (status == SpeechToText.doneStatus ||
            status == SpeechToText.notListeningStatus) {
          _finish();
        }
      },
    );
  }

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    void Function(double level)? onLevel,
    Duration? patience,
  }) async {
    if (!await initialize()) {
      onDone();
      return;
    }
    _onDone = onDone;
    final firstPause = patience ?? _pause;
    var talking = false;
    try {
      await _speech.listen(
        onResult: (result) {
          if (!talking && result.recognizedWords.isNotEmpty) {
            talking = true;
            // Beklerken uzun, konuşma başlayınca kısa duraklama.
            if (firstPause > _pause && _speech.isListening) {
              _speech.changePauseFor(_pause);
            }
          }
          onResult(result.recognizedWords, result.finalResult);
        },
        onSoundLevelChange: onLevel == null
            ? null
            : (decibel) => onLevel(_loudness(decibel)),
        listenOptions: SpeechListenOptions(
          localeId: _language.hearing,
          listenFor: firstPause + _longestAnswer,
          pauseFor: firstPause,
          partialResults: true,
          cancelOnError: true,
          onDevice: true,
        ),
      );
    } on ListenFailedException catch (e) {
      debugPrint('Telefonda konuşma tanıma yok: ${e.message}');
      _available = false;
      // Paket hatayı bildirir ama dinlemeyi sürdürür.
      await _speech.cancel();
      _finish();
    }
  }

  /// iPhone sesi desibel olarak bildirir: sessiz oda −50, yakından konuşma −10.
  static double _loudness(double decibel) =>
      decibel.isNaN ? 0 : ((decibel + 50) / 40).clamp(0.0, 1.0);

  @override
  Future<void> stop() => _speech.stop();
}

final listeningServiceProvider = Provider<ListeningService>(
  (ref) => DeviceListeningService(language: ref.watch(languageProvider)),
);
