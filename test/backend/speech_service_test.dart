import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/app_language.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';

/// Telefonun ses motoru yerine geçer ve istenenleri biriktirir.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_tts');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'getVoices' => [
              {'name': 'Yelda', 'locale': 'tr-TR', 'quality': 'default'},
              {'name': 'Cem', 'locale': 'tr-TR', 'quality': 'enhanced'},
              {'name': 'Samantha', 'locale': 'en-US', 'quality': 'premium'},
            ],
            _ => 1,
          };
        });
  });

  Object? sent(String method) =>
      calls.firstWhere((c) => c.method == method).arguments;

  test('Türkçe metin en doğal Türkçe sesle okunur', () async {
    await TtsSpeechService(AppLanguage.turkish).speak('Merhaba.');
    expect(sent('setLanguage'), 'tr-TR');
    expect((sent('setVoice') as Map)['name'], 'Cem');
  });

  test('İngilizce metin İngilizce sesle okunur', () async {
    await TtsSpeechService(AppLanguage.english).speak('Hello.');
    expect(sent('setLanguage'), 'en-US');
    expect((sent('setVoice') as Map)['name'], 'Samantha');
  });
}
