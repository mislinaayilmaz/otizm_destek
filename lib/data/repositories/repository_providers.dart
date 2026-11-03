import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_activity_repository.dart';
import '../mock/mock_auth_repository.dart';
import '../mock/mock_child_repository.dart';
import '../mock/mock_database.dart';
import '../mock/mock_schedule_repository.dart';
import 'activity_repository.dart';
import 'auth_repository.dart';
import 'child_repository.dart';
import 'schedule_repository.dart';

// Uygulamanın geri kalanı yalnızca soyut repository'leri tanır.
// Firebase'e geçerken sadece bu dosyadaki sağ taraflar değişir:
//   MockChildRepository(...)  ->  FirestoreChildRepository(...)

final mockDatabaseProvider = Provider<MockDatabase>(
  (ref) => MockDatabase.seeded(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(ref.watch(mockDatabaseProvider)),
);

final childRepositoryProvider = Provider<ChildRepository>(
  (ref) => MockChildRepository(ref.watch(mockDatabaseProvider)),
);

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => MockScheduleRepository(ref.watch(mockDatabaseProvider)),
);

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => MockActivityRepository(ref.watch(mockDatabaseProvider)),
);
