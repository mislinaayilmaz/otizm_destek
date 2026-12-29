import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/app_language.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Çocuğun sesi yazıya çevrilmek için telefondan çıkmamalı.
class _FakeSpeech extends Fake implements SpeechToText {
  _FakeSpeech({required this.onDeviceSupported});

  final bool onDeviceSupported;
  SpeechListenOptions? options;
  bool cancelled = false;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async => true;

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
    await DeviceListeningService(speech: speech)
        .listen(onResult: (_, _) {}, onDone: () => fail('dinleme sürüyor'));
    expect(speech.options!.onDevice, isTrue);
  });

  test('telefon desteklemiyorsa dinleme durur ve mikrofon kapanır', () async {
    final speech = _FakeSpeech(onDeviceSupported: false);
    final ears = DeviceListeningService(speech: speech);
    expect(await ears.initialize(), isTrue);

    var done = 0;
    await ears.listen(onResult: (_, _) {}, onDone: () => done++);
    expect(done, 1);
    // Paket hatayı bildirir ama dinlemeyi kendisi bitirmez.
    expect(speech.cancelled, isTrue);
    expect(await ears.initialize(), isFalse);
  });
}
