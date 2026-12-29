import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/walkie.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/walkie_service.dart';

import 'test_app.dart';

/// Ses bağlantısı bir türlü kurulamayan telsiz.
class _StuckWalkie implements WalkieService, WalkieLink {
  final _states = StreamController<WalkieState>.broadcast();
  WalkieState _state = const WalkieState();

  void emit(WalkieStatus status) {
    _state = WalkieState(status: status);
    _states.add(_state);
  }

  @override
  WalkieLink open(String childId, WalkieRole role) => this;

  @override
  Stream<WalkiePresence> watchPresence(String childId) =>
      Stream.value(const WalkiePresence());

  @override
  WalkieState get state => _state;

  @override
  Stream<WalkieState> get states => _states.stream;

  @override
  Future<void> join() async => emit(WalkieStatus.connecting);

  @override
  Future<TalkRefusal?> startTalking() async => TalkRefusal.notConnected;

  @override
  Future<void> stopTalking() async {}

  @override
  Future<void> leave() async {}
}

void main() {
  const childDevice = {
    'paired_child_id': 'child_demo',
    'shared_phone': false,
    'location_setup': 'done',
  };

  testWidgets('telsiz bağlanamazsa çocuk sonsuza kadar beklemez', (
    tester,
  ) async {
    final walkie = _StuckWalkie();
    await pumpApp(
      tester,
      prefs: childDevice,
      choice: 'Çocuk',
      overrides: [walkieServiceProvider.overrideWithValue(walkie)],
    );
    await openSection(tester, 'Telsiz');
    expect(find.text('Bağlanıyor'), findsWidgets);

    await tester.pump(const Duration(seconds: 21));
    expect(find.text('Telsiz şu an çalışmıyor'), findsOneWidget);
    expect(find.text('Ailenden yardım isteyebilirsin.'), findsOneWidget);

    // Bağlantı sonradan kurulursa ekran kendiliğinden düzelir.
    walkie.emit(WalkieStatus.connected);
    await tester.pumpAndSettle();
    expect(find.text('Ailen burada!'), findsOneWidget);
  });

  testWidgets('ebeveyn bağlantı kurulamadığını ve denemenin sürdüğünü görür', (
    tester,
  ) async {
    final walkie = _StuckWalkie();
    await pumpApp(
      tester,
      overrides: [walkieServiceProvider.overrideWithValue(walkie)],
    );
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Telsiz').last);
    await tester.pumpAndSettle();
    expect(find.text('Bağlanıyor…'), findsWidgets);

    await tester.pump(const Duration(seconds: 21));
    expect(find.text('Ses bağlantısı kurulamadı'), findsOneWidget);

    // Çocuk ayrılırsa uyarı kalkar, yeniden "bekleniyor" olur.
    walkie.emit(WalkieStatus.waitingForPeer);
    await tester.pumpAndSettle();
    expect(find.text('Ses bağlantısı kurulamadı'), findsNothing);
  });
}
