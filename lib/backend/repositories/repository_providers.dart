import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/firebase/firebase_auth_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_activity_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_child_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_communication_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/firebase/firestore_schedule_repository.dart';
import 'package:otizm_destek/backend/firebase/webrtc_walkie_service.dart';
import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/mock/mock_activity_repository.dart';
import 'package:otizm_destek/backend/mock/mock_auth_repository.dart';
import 'package:otizm_destek/backend/mock/mock_child_repository.dart';
import 'package:otizm_destek/backend/mock/mock_communication_repository.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/mock/mock_schedule_repository.dart';
import 'package:otizm_destek/backend/mock/mock_walkie_service.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/services/walkie_service.dart';

import 'activity_repository.dart';
import 'auth_repository.dart';
import 'child_repository.dart';
import 'communication_repository.dart';
import 'schedule_repository.dart';

// Uygulamanın geri kalanı yalnızca soyut repository'leri tanır.
// Hangi uygulamanın kullanılacağına burada, AppConfig.backend'e göre karar verilir.

final mockDatabaseProvider = Provider<MockDatabase>(
  (ref) => MockDatabase.seeded(ref.read(languageProvider)),
);

final firestoreRefsProvider = Provider<FirestoreRefs>(
  (ref) => FirestoreRefs(FirebaseFirestore.instance),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => switch (AppConfig.backend) {
    Backend.mock => MockAuthRepository(
      ref.watch(mockDatabaseProvider),
      () => ref.read(stringsProvider),
      // Demo: kod, telefona SMS / e-posta gelmiş gibi bildirimle görünür.
      onCodeSent: (destination, code) => ref
          .read(alertNotifierProvider)
          .notify(
            id: code.hashCode,
            title: destination.contains('@')
                ? ref.read(stringsProvider).demoNewEmail
                : ref.read(stringsProvider).demoNewSms,
            body: ref.read(stringsProvider).demoCodeBody(code),
          ),
    ),
    Backend.firebase => FirebaseAuthRepository(
      FirebaseAuth.instance,
      ref.watch(firestoreRefsProvider),
      () => ref.read(stringsProvider),
    ),
  },
);

final childRepositoryProvider = Provider<ChildRepository>(
  (ref) => switch (AppConfig.backend) {
    Backend.mock => MockChildRepository(ref.watch(mockDatabaseProvider)),
    Backend.firebase => FirestoreChildRepository(
      ref.watch(firestoreRefsProvider),
      () async {
        final auth = FirebaseAuth.instance;
        return (auth.currentUser ?? (await auth.signInAnonymously()).user!).uid;
      },
      () => ref.read(stringsProvider),
    ),
  },
);

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => switch (AppConfig.backend) {
    Backend.mock => MockScheduleRepository(ref.watch(mockDatabaseProvider)),
    Backend.firebase => FirestoreScheduleRepository(
      ref.watch(firestoreRefsProvider),
    ),
  },
);

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => switch (AppConfig.backend) {
    Backend.mock => MockActivityRepository(ref.watch(mockDatabaseProvider)),
    Backend.firebase => FirestoreActivityRepository(
      ref.watch(firestoreRefsProvider),
    ),
  },
);

final communicationRepositoryProvider = Provider<CommunicationRepository>(
  (ref) => switch (AppConfig.backend) {
    Backend.mock => MockCommunicationRepository(
      ref.watch(mockDatabaseProvider),
    ),
    Backend.firebase => FirestoreCommunicationRepository(
      ref.watch(firestoreRefsProvider),
    ),
  },
);

final walkieServiceProvider = Provider<WalkieService>(
  (ref) => switch (AppConfig.backend) {
    Backend.mock => MockWalkieService(ref.watch(mockDatabaseProvider)),
    Backend.firebase => WebRtcWalkieService(ref.watch(firestoreRefsProvider)),
  },
);
