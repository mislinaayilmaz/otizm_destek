import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/activity_repository.dart';
import 'package:otizm_destek/backend/repositories/child_repository.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

/// Bir etkinlik oturumunda olanları biriktirir (ebeveyn raporu).
class SessionTracker {
  /// Rapora en fazla bu kadar yanlış yazılır.
  static const _maxMistakes = 30;

  int correct = 0;
  int wrong = 0;
  int tries = 0;
  int completed = 0;
  final mistakes = <Mistake>[];

  void recordCorrect() => correct++;

  void recordWrong(Mistake mistake) {
    wrong++;
    if (mistakes.length < _maxMistakes) mistakes.add(mistake);
  }

  /// Hafıza: iki kart açıldı.
  void recordTry() => tries++;

  /// Oyun sonuna kadar oynandı.
  void recordCompleted() => completed++;

  bool get isEmpty => correct + wrong + tries + completed == 0;

  void _reset() {
    correct = wrong = tries = completed = 0;
    mistakes.clear();
  }
}

/// Etkinlik ekranını sarar ve ebeveyne iki şey bildirir:
/// 1. Açıldığında: "çocuk şu an bu etkinlikte" (canlı durum).
/// 2. Kapandığında: süre ve cevaplarla oturum kaydı (raporlar). Uygulamadan
///    çıkmak da kapatmak sayılır; dönünce yeni bir oturum başlar.
class ActivityScope extends ConsumerStatefulWidget {
  const ActivityScope({
    super.key,
    required this.activity,
    this.item,
    required this.child,
  });

  final ActivityType activity;

  /// Bölümün içinde açılan oyun veya videonun kimliği.
  final String? item;
  final Widget child;

  static SessionTracker? trackerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrackerScope>()?.tracker;

  @override
  ConsumerState<ActivityScope> createState() => _ActivityScopeState();
}

class _ActivityScopeState extends ConsumerState<ActivityScope>
    with WidgetsBindingObserver {
  /// Bundan kısa oturumlar (yanlışlıkla açıp kapatma) kaydedilmez.
  static const _minSessionLength = Duration(seconds: 5);

  final _tracker = SessionTracker();

  /// Oturum sürmüyorsa (uygulama arka planda) `null`.
  DateTime? _startedAt;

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
    WidgetsBinding.instance.addObserver(this);
    _begin();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _end();
    if (state == AppLifecycleState.resumed && _startedAt == null) _begin();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _end();
    super.dispose();
  }

  void _begin() {
    _tracker._reset();
    _startedAt = DateTime.now();
    final childId = _childId;
    if (childId != null) {
      _childRepository.setCurrentActivity(childId, widget.activity);
    }
  }

  void _end() {
    final startedAt = _startedAt;
    _startedAt = null;
    final childId = _childId;
    if (startedAt == null || childId == null) return;
    _childRepository.setCurrentActivity(childId, null);
    final endedAt = DateTime.now();
    if (_tracker.isEmpty && endedAt.difference(startedAt) < _minSessionLength) {
      return;
    }
    _activityRepository.logSession(
      ActivitySession(
        id: IdGenerator.id('session'),
        childId: childId,
        activity: widget.activity,
        item: widget.item,
        startedAt: startedAt,
        endedAt: endedAt,
        correct: _tracker.correct,
        wrong: _tracker.wrong,
        tries: _tracker.tries,
        completed: _tracker.completed,
        mistakes: [..._tracker.mistakes],
      ),
    );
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
