import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/habit.dart';
import '../data/habit_repository.dart';
import '../../notifications/notification_service.dart';

final habitRepositoryProvider = Provider<HabitRepository?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.whenOrNull(
    data: (user) => user != null ? HabitRepository(user.uid) : null,
  );
});

final habitsStreamProvider = StreamProvider<List<Habit>>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchHabits();
});

final todayProgressProvider = Provider<({int total, int completed, double pct})>((ref) {
  final habitsAsync = ref.watch(habitsStreamProvider);
  return habitsAsync.when(
    data: (habits) {
      final total = habits.length;
      final today = DateTime.now();
      final completed = habits.where((h) => h.isCompletedOn(today)).length;
      final pct = total == 0 ? 0.0 : completed / total;
      return (total: total, completed: completed, pct: pct);
    },
    loading: () => (total: 0, completed: 0, pct: 0.0),
    error: (e, st) => (total: 0, completed: 0, pct: 0.0),
  );
});

final habitActionsProvider = Provider<HabitActions>((ref) {
  return HabitActions(ref);
});

class HabitActions {
  final Ref _ref;
  final _uuid = const Uuid();

  HabitActions(this._ref);

  HabitRepository? get _repo => _ref.read(habitRepositoryProvider);
  NotificationService get _notif => NotificationService();

  Future<void> add(Habit habit) async {
    final repo = _repo;
    if (repo == null) return;
    final h = habit.id.isEmpty ? habit.copyWith(id: _uuid.v4()) : habit;
    await repo.addHabit(h);
    if (h.reminder.enabled) {
      await _notif.scheduleHabitReminder(h);
    }
  }

  Future<void> update(Habit habit) async {
    final repo = _repo;
    if (repo == null) return;
    await _notif.cancelHabitReminder(habit.id);
    await repo.updateHabit(habit);
    if (habit.reminder.enabled) {
      await _notif.scheduleHabitReminder(habit);
    }
  }

  Future<void> delete(Habit habit) async {
    final repo = _repo;
    if (repo == null) return;
    await _notif.cancelHabitReminder(habit.id);
    await repo.deleteHabit(habit.id);
  }

  Future<void> toggleCompletion(Habit habit) async {
    final repo = _repo;
    if (repo == null) return;
    await repo.toggleCompletion(habit, DateTime.now());
  }
}
