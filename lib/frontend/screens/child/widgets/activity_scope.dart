import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/activity_repository.dart';
import 'package:otizm_destek/backend/repositories/child_repository.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

/// Bir etkinlik oturumundaki doğru / yanlış cevapları sayar.
class SessionTracker {
  int correct = 0;
  int wrong = 0;

  void recordAnswer({required bool isCorrect}) =>
      isCorrect ? correct++ : wrong++;
}

/// Etkinlik ekranını sarar ve ebeveyne iki şey bildirir:
/// 1. Açıldığında: "çocuk şu an bu etkinlikte" (canlı durum).
/// 2. Kapandığında: süre ve cevap sayılarıyla oturum kaydı (raporlar).
class ActivityScope extends ConsumerStatefulWidget {
  const ActivityScope({super.key, required this.activity, required this.child});

  final ActivityType activity;
  final Widget child;

  static SessionTracker? trackerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrackerScope>()?.tracker;

  @override
  ConsumerState<ActivityScope> createState() => _ActivityScopeState();
}

class _ActivityScopeState extends ConsumerState<ActivityScope> {
  /// Bundan kısa oturumlar (yanlışlıkla açıp kapatma) kaydedilmez.
  static const _minSessionLength = Duration(seconds: 5);

  final _tracker = SessionTracker();
  final _startedAt = DateTime.now();

  // dispose() içinde `ref` kullanılamadığı için baştan alınır.
  late final String? _childId;
  late final ChildRepository _childRepository;
  late final ActivityRepository _activityRepository;

  @override
  void initState() {
    super.initState();
    _childId = ref.read(pairedChildIdProvider);
    _childRepository = ref.read(childRepositoryProvider);
    _activityRepository = ref.read(activityRepositoryProvider);
    if (_childId != null) {
      _childRepository.setCurrentActivity(_childId, widget.activity);
    }
  }

  @override
  void dispose() {
    final childId = _childId;
    if (childId != null) {
      _childRepository.setCurrentActivity(childId, null);
      final endedAt = DateTime.now();
      if (endedAt.difference(_startedAt) >= _minSessionLength) {
        _activityRepository.logSession(
          ActivitySession(
            id: IdGenerator.id('session'),
            childId: childId,
            activity: widget.activity,
            startedAt: _startedAt,
            endedAt: endedAt,
            correct: _tracker.correct,
            wrong: _tracker.wrong,
          ),
        );
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _TrackerScope(tracker: _tracker, child: widget.child);
}

class _TrackerScope extends InheritedWidget {
  const _TrackerScope({required this.tracker, required super.child});

  final SessionTracker tracker;

  @override
  bool updateShouldNotify(_TrackerScope oldWidget) => false;
}
