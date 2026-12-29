import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Çocuğun söylediklerini yazıya çevirir (Bulut ile sohbet).
///
/// Konuşmalar yalnızca telefonda yazıya çevrilir: ses internete gitmez ve
/// hiçbir yere kaydedilmez. Telefon bunu desteklemiyorsa mikrofon kapanır,
/// çocuk resimlerle konuşur.
abstract class ListeningService {
  /// İzin ister ve cihazın desteklediğini kontrol eder. Telefonda çevirmenin
  /// desteklenmediği ancak ilk [listen] denemesinde anlaşılır; ondan sonra
  /// `false` döner.
  Future<bool> initialize();

  /// [onResult] konuşma sürerken de çağrılır; [isFinal] cümle bitince `true` olur.
  /// [onDone] çocuk sustuğunda (veya süre dolduğunda) çağrılır.
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
  });

  Future<void> stop();
}

class DeviceListeningService implements ListeningService {
  DeviceListeningService([SpeechToText? speech])
    : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool? _available;
  void Function()? _onDone;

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
  }) async {
    if (!await initialize()) {
      onDone();
      return;
    }
    _onDone = onDone;
    try {
      await _speech.listen(
        onResult: (result) =>
            onResult(result.recognizedWords, result.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: 'tr_TR',
          listenFor: const Duration(seconds: 20),
          // Çocuklar cümle arasında uzun duraklayabilir; hemen kesmeyelim.
          pauseFor: const Duration(seconds: 3),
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

  @override
  Future<void> stop() => _speech.stop();
}

/// Konuşma tanıma olmayan ortamlar (testler) için.
class UnavailableListeningService implements ListeningService {
  @override
  Future<bool> initialize() async => false;

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
  }) async => onDone();

  @override
  Future<void> stop() async {}
}

final listeningServiceProvider = Provider<ListeningService>(
  (ref) => DeviceListeningService(),
);
