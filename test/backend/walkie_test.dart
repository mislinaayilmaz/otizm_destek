import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/mock/mock_walkie_service.dart';
import 'package:otizm_destek/backend/models/walkie.dart';

void main() {
  late MockDatabase db;
  late MockWalkieService service;

  setUp(() {
    db = MockDatabase();
    service = MockWalkieService(db);
  });

  test('iki taraf kanala girince bağlanır; biri çıkınca bekler', () async {
    final parent = service.open('c1', WalkieRole.parent);
    final child = service.open('c1', WalkieRole.child);

    await parent.join();
    expect(parent.state.status, WalkieStatus.waitingForPeer);
    expect(db.walkiePresence['c1']!.isHere(WalkieRole.parent), isTrue);
    expect(await parent.startTalking(), TalkRefusal.notConnected);

    await child.join();
    expect(parent.state.status, WalkieStatus.connected);
    expect(child.state.status, WalkieStatus.connected);

    await child.leave();
    expect(parent.state.status, WalkieStatus.waitingForPeer);
    expect(db.walkiePresence['c1']!.isHere(WalkieRole.child), isFalse);
  });

  test('aynı anda yalnızca bir kişi konuşur', () async {
    final parent = service.open('c1', WalkieRole.parent);
    final child = service.open('c1', WalkieRole.child);
    await parent.join();
    await child.join();

    expect(await parent.startTalking(), isNull);
    expect(child.state.peerTalking, isTrue);
    expect(child.state.canTalk, isFalse);
    expect(await child.startTalking(), TalkRefusal.peerTalking);

    await parent.stopTalking();
    expect(child.state.peerTalking, isFalse);
    expect(await child.startTalking(), isNull);
    expect(parent.state.peerTalking, isTrue);
  });

  test('konuşan taraf çıkarsa diğerinde "konuşuyor" kalmaz', () async {
    final parent = service.open('c1', WalkieRole.parent);
    final child = service.open('c1', WalkieRole.child);
    await parent.join();
    await child.join();
    await parent.startTalking();

    await parent.leave();
    expect(child.state.peerTalking, isFalse);
    expect(child.state.status, WalkieStatus.waitingForPeer);
  });

  test('eskimiş "buradayım" işareti sayılmaz', () {
    final now = DateTime(2026, 11, 5, 12);
    final presence = WalkiePresence(
      parentHereAt: now.subtract(const Duration(minutes: 2)),
      childHereAt: now.subtract(const Duration(seconds: 10)),
    );
    expect(presence.isHere(WalkieRole.parent, now: now), isFalse);
    expect(presence.isHere(WalkieRole.child, now: now), isTrue);
  });
}
