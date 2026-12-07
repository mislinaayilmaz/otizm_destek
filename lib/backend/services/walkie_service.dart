import 'package:otizm_destek/backend/models/walkie.dart';

/// Bir telsiz ekranının canlı ses bağlantısı. Ekran açılınca [join],
/// kapanınca [leave] çağrılır.
abstract class WalkieLink {
  WalkieState get state;
  Stream<WalkieState> get states;

  /// Kanala girer: mikrofon izni istenir, diğer taraf varsa bağlanır.
  Future<void> join();

  /// Mikrofonu açar. Konuşulamıyorsa nedenini döner.
  Future<TalkRefusal?> startTalking();
  Future<void> stopTalking();

  Future<void> leave();
}

/// Telsiz kanalları: çocuk başına bir kanal, iki taraf (ebeveyn, çocuk).
abstract class WalkieService {
  WalkieLink open(String childId, WalkieRole role);

  /// Hangi tarafın telsiz ekranında olduğu.
  Stream<WalkiePresence> watchPresence(String childId);
}
