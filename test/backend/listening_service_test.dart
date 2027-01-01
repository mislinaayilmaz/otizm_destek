import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/app_language.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Çocuğun sesi yazıya çevrilmek için telefondan çıkmamalı.
class _FakeSpeech extends Fake implements SpeechToText {
  _FakeSpeech({required this.onDeviceSupported});

  final bool onDeviceSupported;
  SpeechListenOptions? options;
  SpeechResultListener? onResult;
  SpeechSoundLevelChange? onLevel;
  Duration? pause;
  bool cancelled = false;
  bool permitted = false;
  int asked = 0;

  @override
  Future<bool> get hasPermission async => permitted;

  @override
  bool get isListening => true;

  @override
  void changePauseFor(Duration pauseFor) => pause = pauseFor;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    asked++;
    return true;
  }

  @override
  Future<dynamic> listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    dynamic cancelOnError = false,
    dynamic partialResults = true,
    dynamic onDevice = false,
    ListenMode listenMode = ListenMode.confirmation,
    dynamic sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    options = listenOptions;
    pause = listenOptions?.pauseFor;
    this.onResult = onResult;
    onLevel = onSoundLevelChange;
    if (!onDeviceSupported) {
      throw ListenFailedException('on device recognition is not supported');
    }
  }

  @override
  Future<void> cancel() async => cancelled = true;
}

void main() {
  test('çocuk uygulamanın dilinde dinlenir', () async {
    for (final (language, locale) in [
      (AppLanguage.turkish, 'tr_TR'),
      (AppLanguage.english, 'en_US'),
    ]) {
      final speech = _FakeSpeech(onDeviceSupported: true);
      await DeviceListeningService(
        speech: speech,
        language: language,
      ).listen(onResult: (_, _) {}, onDone: () {});
      expect(speech.options?.localeId, locale);
    }
  });

  test('ses yalnızca telefonda yazıya çevrilir', () async {
    final speech = _FakeSpeech(onDeviceSupported: true);
    await DeviceListeningService(
      speech: speech,
      language: AppLanguage.turkish,
    ).listen(onResult: (_, _) {}, onDone: () => fail('dinleme sürüyor'));
    expect(speech.options!.onDevice, isTrue);
  });

  test('telefon desteklemiyorsa dinleme durur ve mikrofon kapanır', () async {
    final speech = _FakeSpeech(onDeviceSupported: false);
    final ears = DeviceListeningService(
      speech: speech,
      language: AppLanguage.turkish,
    );
    expect(await ears.initialize(), isTrue);

    var done = 0;
    await ears.listen(onResult: (_, _) {}, onDone: () => done++);
    expect(done, 1);
    // Paket hatayı bildirir ama dinlemeyi kendisi bitirmez.
    expect(speech.cancelled, isTrue);
    expect(await ears.initialize(), isFalse);
  });

  test(
    'ilk söz için sabırla beklenir, konuşma başlayınca süre kısalır',
    () async {
      final speech = _FakeSpeech(onDeviceSupported: true);
      await DeviceListeningService(
        speech: speech,
        language: AppLanguage.turkish,
      ).listen(
        patience: const Duration(seconds: 20),
        onResult: (_, _) {},
        onDone: () {},
      );
      expect(speech.pause, const Duration(seconds: 20));
      speech.onResult!(
        SpeechRecognitionResult([
          const SpeechRecognitionWords('masal', null, 1),
        ], ResultType.partial.value),
      );
      expect(speech.pause, const Duration(seconds: 3));
    },
  );

  test('ses seviyesi 0 ile 1 arasında verilir', () async {
    final speech = _FakeSpeech(onDeviceSupported: true);
    final levels = <double>[];
    await DeviceListeningService(
      speech: speech,
      language: AppLanguage.turkish,
    ).listen(onResult: (_, _) {}, onDone: () {}, onLevel: levels.add);
    for (final decibel in [double.negativeInfinity, -50.0, -30.0, 0.0]) {
      speech.onLevel!(decibel);
    }
    expect(levels.first, 0);
    expect(levels[2], inExclusiveRange(0, 1));
    expect(levels.last, 1);
  });

  test('izin olup olmadığı pencere açılmadan öğrenilir', () async {
    final speech = _FakeSpeech(onDeviceSupported: true);
    final ears = DeviceListeningService(
      speech: speech,
      language: AppLanguage.turkish,
    );
    expect(await ears.isAllowed(), isFalse);
    speech.permitted = true;
    expect(await ears.isAllowed(), isTrue);
    expect(speech.asked, 0);
  });
}
