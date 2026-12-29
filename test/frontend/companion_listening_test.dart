import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';

import 'test_app.dart';

/// İlk denemede sesi telefonda çeviremediği anlaşılan telefon.
class _UnsupportedEars implements ListeningService {
  bool _available = true;

  @override
  Future<bool> isAllowed() async => true;

  @override
  Future<bool> initialize() async => _available;

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    void Function(double level)? onLevel,
    Duration? patience,
  }) async {
    _available = false;
    onDone();
  }

  @override
  Future<void> stop() async {}
}

void main() {
  testWidgets('telefon sesi çeviremiyorsa mikrofon kalkar, resimler kalır', (
    tester,
  ) async {
    await pumpApp(
      tester,
      choice: 'Çocuk',
      prefs: {
        'paired_child_id': 'child_demo',
        'shared_phone': false,
        'location_setup': 'done',
      },
      device: TestDevice(ears: _UnsupportedEars()),
    );
    await openSection(tester, 'Konuşalım');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(Icons.mic_rounded));
    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.mic_rounded), findsNothing);
    expect(
      find.text('Resimlerden birini seçerek konuşabilirsin.'),
      findsOneWidget,
    );
  });
}
