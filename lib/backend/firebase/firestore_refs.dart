import 'package:cloud_firestore/cloud_firestore.dart';

typedef JsonCollection = CollectionReference<Map<String, dynamic>>;
typedef JsonDoc = DocumentReference<Map<String, dynamic>>;

/// Firestore'daki tüm yollar tek yerde. Güvenlik kuralları (firebase/firestore.rules)
/// bu yapıya göre yazılmıştır; burada değişiklik yaparsanız kuralları da güncelleyin.
///
/// ```
/// parents/{uid}
/// pairingCodes/{code}                 { childId, parentId, createdAt, usedBy }
/// children/{childId}                  ChildProfile + settings
///   devices/{deviceUid}               bağlı telefonlar { code, pairedAt, approved, check }
///   live/status                       ChildStatus (anlık durum)
///   schedule/{itemId}                 ScheduleItem
///   sessions/{sessionId}              ActivitySession
///   emotions/{entryId}                EmotionEntry
///   walkie/{messageId}                VoiceMessage (telsiz, ses belgede)
///   alerts/{alertId}                  EmergencyAlert (acil yardım)
///   walkieLive/channel                canlı telsizin bağlantı kurulumu
///     parentCandidates/, childCandidates/
/// ```
class FirestoreRefs {
  const FirestoreRefs(this._db);

  final FirebaseFirestore _db;

  JsonCollection get parents => _db.collection('parents');
  JsonCollection get pairingCodes => _db.collection('pairingCodes');
  JsonCollection get children => _db.collection('children');

  JsonDoc child(String childId) => children.doc(childId);
  JsonCollection devices(String childId) =>
      child(childId).collection('devices');
  JsonDoc status(String childId) =>
      child(childId).collection('live').doc('status');
  JsonCollection schedule(String childId) =>
      child(childId).collection('schedule');
  JsonCollection sessions(String childId) =>
      child(childId).collection('sessions');
  JsonCollection emotions(String childId) =>
      child(childId).collection('emotions');
  JsonCollection walkie(String childId) => child(childId).collection('walkie');
  JsonCollection alerts(String childId) => child(childId).collection('alerts');
  JsonDoc walkieChannel(String childId) =>
      child(childId).collection('walkieLive').doc('channel');
}
