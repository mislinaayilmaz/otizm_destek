import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/firebase/webrtc_walkie_service.dart';
import 'package:otizm_destek/backend/models/walkie.dart';
import 'package:otizm_destek/backend/services/walkie_service.dart';

/// Gerçek WebRTC ile canlı telsiz: ebeveyn ve çocuk bağlantısı aynı cihazda,
/// bellek içi Firestore üzerinden birbirini bulur ve ses akar.
///
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/walkie_webrtc_test.dart -d SIMULATOR_ID
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> until(
    String what,
    bool Function() condition, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    final end = DateTime.now().add(timeout);
    while (!condition()) {
      if (DateTime.now().isAfter(end)) fail('Zaman aşımı: $what');
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<int> received(WalkieLink link) =>
      (link as dynamic).receivedAudioBytes() as Future<int>;

  testWidgets('canlı telsiz: bağlanır, ses akar, sırayla konuşulur', (
    tester,
  ) async {
    final service = WebRtcWalkieService(FirestoreRefs(FakeFirebaseFirestore()));
    final parent = service.open('cocuk1', WalkieRole.parent);
    var child = service.open('cocuk1', WalkieRole.child);

    await parent.join();
    expect(parent.state.status, WalkieStatus.waitingForPeer);
    expect(parent.state.microphoneAllowed, isTrue, reason: 'mikrofon izni');

    await child.join();
    await until(
      'ikisi de bağlandı',
      () =>
          parent.state.status == WalkieStatus.connected &&
          child.state.status == WalkieStatus.connected,
    );

    // Ebeveyn konuşur: çocuk "konuşuyor" görür ve ses verisi gelir.
    final before = await received(child);
    expect(await parent.startTalking(), isNull);
    await until('çocuk ebeveyni duyuyor', () => child.state.peerTalking);
    expect(await child.startTalking(), TalkRefusal.peerTalking);
    await Future<void>.delayed(const Duration(seconds: 2));
    final after = await received(child);
    debugPrintReceived('çocuğa gelen ses', after - before);
    expect(after - before, greaterThan(1000), reason: 'ses akmalı');
    await parent.stopTalking();
    await until('ebeveyn sustu', () => !child.state.peerTalking);

    // Sıra çocukta.
    expect(await child.startTalking(), isNull);
    await until('ebeveyn çocuğu duyuyor', () => parent.state.peerTalking);
    await child.stopTalking();
    await until('çocuk sustu', () => !parent.state.peerTalking);

    // Çocuk çıkar ve yeniden girer: bağlantı kendiliğinden yenilenir.
    await child.leave();
    await until(
      'ebeveyn bekliyor',
      () => parent.state.status == WalkieStatus.waitingForPeer,
    );
    child = service.open('cocuk1', WalkieRole.child);
    await child.join();
    await until(
      'yeniden bağlandı',
      () =>
          parent.state.status == WalkieStatus.connected &&
          child.state.status == WalkieStatus.connected,
    );
    expect(await child.startTalking(), isNull);
    await until('yeniden duyuluyor', () => parent.state.peerTalking);

    await child.leave();
    await parent.leave();
  });
}

void debugPrintReceived(String label, int bytes) =>
    // ignore: avoid_print
    print('$label: $bytes bayt');
