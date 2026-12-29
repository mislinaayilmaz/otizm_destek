import 'dart:async';

import 'package:otizm_destek/backend/logic/verification_code.dart';
import 'package:otizm_destek/backend/models/models.dart';

/// Bellek içi sahte veritabanı.
///
/// Firebase bağlanana kadar uygulamanın uçtan uca çalışmasını sağlar.
/// Uygulama kapanınca veriler sıfırlanır; demo için [MockDatabase.seeded]
/// her açılışta aynı örnek aileyi yükler.
class MockDatabase {
  MockDatabase();

  // Demo hesabı: giriş ekranında ipucu olarak gösterilir.
  static const demoEmail = 'demo@otizm.app';
  static const demoPassword = '123456';
  static const demoPairingCode = '123456';

  /// Demo tek telefonda çalışır; çocuğun telefonu da bu telefondur.
  static const thisDeviceId = 'bu_telefon';

  final Map<String, ParentUser> parents = {};
  final Map<String, String> passwordsByEmail = {};
  final Map<String, ChildProfile> children = {};
  final Map<String, ChildStatus> statuses = {};
  final Map<String, List<ScheduleItem>> schedules = {};
  final Map<String, List<ActivitySession>> sessions = {};
  final Map<String, List<EmotionEntry>> emotions = {};
  final Map<String, List<VoiceMessage>> voiceMessages = {};
  final Map<String, List<EmergencyAlert>> alerts = {};
  final Map<String, WalkiePresence> walkiePresence = {};

  /// Çocuk → bağlı telefonlar (kimlik → telefon).
  final Map<String, Map<String, ChildDevice>> devices = {};

  /// Kod → çocuk; demo kodu hep geçerlidir.
  final Map<String, String> pairingCodes = {demoPairingCode: 'child_demo'};

  /// Kaldırılmış veya reddedilmiş telefonlar (`çocuk/telefon`).
  final Set<String> removedDevices = {};

  /// Demoda onaylayacak ikinci telefon yoktur; istek kendiliğinden onaylanır.
  bool autoApproveDevices = true;

  /// Şifre sıfırlama / telefon doğrulama kodları.
  final verificationCodes = VerificationCodeIssuer();

  /// "Gönderilmiş" kodlar (demo: SMS / e-posta kutusu yerine).
  final List<({String destination, String code})> sentCodes = [];

  final _changes = StreamController<void>.broadcast();

  /// Herhangi bir veri değiştiğinde çağrılır; tüm `watch` akışları yenilenir.
  void notifyChanged() => _changes.add(null);

  /// [read] sonucunu hemen, sonra her değişiklikte yeniden yayınlar.
  /// Firestore'daki `snapshots()` davranışının basit bir taklididir.
  Stream<T> watch<T>(T Function() read) {
    late final StreamController<T> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        subscription = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  factory MockDatabase.seeded() {
    final db = MockDatabase();
    const parentId = 'parent_demo';
    const childId = 'child_demo';
    final now = DateTime.now();

    db.parents[parentId] = const ParentUser(
      id: parentId,
      name: 'Demo Ebeveyn',
      email: demoEmail,
    );
    db.passwordsByEmail[demoEmail] = demoPassword;

    db.children[childId] = const ChildProfile(
      id: childId,
      parentIds: [parentId],
      name: 'Deniz',
      age: 6,
      avatar: '🦊',
      interests: ['Hayvanlar', 'Trenler'],
      settings: ChildSettings(dailyLimitMinutes: 60),
    );

    db.statuses[childId] = ChildStatus(
      childId: childId,
      lastSeenAt: now.subtract(const Duration(minutes: 12)),
      latitude: 41.0082,
      longitude: 28.9784,
      locationUpdatedAt: now.subtract(const Duration(minutes: 12)),
      stars: 7,
    );

    db.schedules[childId] = const [
      ScheduleItem(
        id: 's1',
        title: 'Uyan',
        emoji: '🌞',
        order: 0,
        timeLabel: '07:30',
      ),
      ScheduleItem(
        id: 's2',
        title: 'Dişlerini fırçala',
        emoji: '🪥',
        order: 1,
        timeLabel: '07:45',
      ),
      ScheduleItem(
        id: 's3',
        title: 'Kahvaltı',
        emoji: '🥣',
        order: 2,
        timeLabel: '08:00',
      ),
      ScheduleItem(
        id: 's4',
        title: 'Okula git',
        emoji: '🏫',
        order: 3,
        timeLabel: '08:30',
      ),
      ScheduleItem(
        id: 's5',
        title: 'Oyun zamanı',
        emoji: '🧸',
        order: 4,
        timeLabel: '16:00',
      ),
      ScheduleItem(
        id: 's6',
        title: 'Akşam yemeği',
        emoji: '🍲',
        order: 5,
        timeLabel: '18:30',
      ),
      ScheduleItem(
        id: 's7',
        title: 'Uyku',
        emoji: '🌙',
        order: 6,
        timeLabel: '20:30',
      ),
    ];

    db.sessions[childId] = [
      ActivitySession(
        id: 'a1',
        childId: childId,
        activity: ActivityType.games,
        item: 'colors',
        startedAt: now.subtract(const Duration(days: 1, minutes: 10)),
        endedAt: now.subtract(const Duration(days: 1, minutes: 2)),
        correct: 10,
        wrong: 2,
        completed: 2,
        mistakes: const [
          Mistake(question: 'Mor olanı bul', picked: 'Mavi', expected: 'Mor'),
          Mistake(question: 'Mor olanı bul', picked: 'Mavi', expected: 'Mor'),
        ],
      ),
      ActivitySession(
        id: 'a2',
        childId: childId,
        activity: ActivityType.communication,
        startedAt: now.subtract(const Duration(hours: 3, minutes: 6)),
        endedAt: now.subtract(const Duration(hours: 3)),
      ),
      ActivitySession(
        id: 'a3',
        childId: childId,
        activity: ActivityType.videos,
        startedAt: now.subtract(const Duration(hours: 2, minutes: 4)),
        endedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    db.emotions[childId] = [
      EmotionEntry(
        id: 'e1',
        childId: childId,
        emotion: Emotion.happy,
        at: now.subtract(const Duration(hours: 5)),
      ),
    ];

    return db;
  }
}
