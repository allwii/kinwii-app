import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/dates.dart';
import '../services/ai_service.dart';
import '../services/lock_service.dart';
import '../services/notification_service.dart';
import '../services/review_service.dart';
import 'backup_service.dart';
import 'database.dart';
import 'plan_limits.dart';
import 'repositories/goal_repository.dart';
import 'repositories/journal_repository.dart';
import 'repositories/routine_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/task_repository.dart';
import 'repositories/week_repository.dart';

// --- Core singletons (overridden in main) ---

final databaseProvider =
    Provider<AppDatabase>((ref) => throw UnimplementedError('override in main'));
final notificationServiceProvider = Provider<NotificationService>(
    (ref) => throw UnimplementedError('override in main'));

final goalRepoProvider = Provider((ref) => GoalRepository(ref.watch(databaseProvider)));
final weekRepoProvider = Provider((ref) => WeekRepository(ref.watch(databaseProvider)));
final taskRepoProvider = Provider((ref) => TaskRepository(ref.watch(databaseProvider)));
final journalRepoProvider =
    Provider((ref) => JournalRepository(ref.watch(databaseProvider)));
final settingsRepoProvider =
    Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));
final backupServiceProvider =
    Provider((ref) => BackupService(ref.watch(databaseProvider)));
final aiServiceProvider = Provider((ref) => AiService());
final routineRepoProvider = Provider((ref) => RoutineRepository(ref.watch(databaseProvider)));
final planLimitsProvider = Provider((ref) => PlanLimits(ref.watch(databaseProvider)));

/// Days planned so far (counts toward the free plan's limit).
final plannedDayCountProvider =
    StreamProvider<int>((ref) => ref.watch(planLimitsProvider).watchPlannedDayCount());
final lockServiceProvider = Provider((ref) => LockService());
final reviewServiceProvider =
    Provider((ref) => ReviewService(ref.watch(settingsRepoProvider)));

// --- Settings ---

final settingsProvider = StreamProvider<AppSettings>(
    (ref) => ref.watch(settingsRepoProvider).watch());

/// AI is usable when the device supports it and the user hasn't turned it off.
final aiAvailableProvider = FutureProvider<bool>((ref) async {
  final enabled = ref.watch(settingsProvider).valueOrNull?.aiEnabled ?? true;
  if (!enabled) return false;
  return ref.watch(aiServiceProvider).isAvailable();
});

// --- Dates ---

/// Today's key. Refreshed by the app when it resumes on a new day.
final todayKeyProvider = StateProvider<String>((ref) => Dates.todayKey());

// --- Goals ---

final activeGoalsProvider = StreamProvider<List<Goal>>(
    (ref) => ref.watch(goalRepoProvider).watchActive());
final inactiveGoalsProvider = StreamProvider<List<Goal>>(
    (ref) => ref.watch(goalRepoProvider).watchInactive());
final goalProvider = StreamProvider.family<Goal?, int>(
    (ref, id) => ref.watch(goalRepoProvider).watchGoal(id));

// --- Weeks ---

final weekProvider = StreamProvider.family<Week?, String>(
    (ref, weekStart) => ref.watch(weekRepoProvider).watchWeek(weekStart));
final prioritiesProvider = StreamProvider.family<List<PriorityWithGoal>, String>(
    (ref, weekStart) => ref.watch(weekRepoProvider).watchPriorities(weekStart));
final weekTasksProvider = StreamProvider.family<List<TaskItem>, String>(
    (ref, weekStart) => ref.watch(taskRepoProvider).watchWeek(weekStart));
final reflectedDaysProvider = StreamProvider.family<Set<String>, String>(
    (ref, weekStart) =>
        ref.watch(journalRepoProvider).watchReflectedDays(weekStart));
final weekDaysProvider = StreamProvider.family<List<Day>, String>(
    (ref, weekStart) => ref.watch(journalRepoProvider).watchDaysOfWeek(weekStart));
final weekEntriesProvider = StreamProvider.family<List<Entry>, String>(
    (ref, weekStart) =>
        ref.watch(journalRepoProvider).watchEntriesForWeek(weekStart));

// --- Days ---

final dayTasksProvider = StreamProvider.family<List<TaskItem>, String>(
    (ref, date) => ref.watch(taskRepoProvider).watchDay(date));
final overdueTasksProvider = StreamProvider.family<List<TaskItem>, String>(
    (ref, date) => ref.watch(taskRepoProvider).watchOverdue(date));
final laterTasksProvider = StreamProvider<List<TaskItem>>(
    (ref) => ref.watch(taskRepoProvider).watchLater());
final dayProvider = StreamProvider.family<Day?, String>(
    (ref, date) => ref.watch(journalRepoProvider).watchDay(date));
final dayEntriesProvider = StreamProvider.family<List<Entry>, String>(
    (ref, date) => ref.watch(journalRepoProvider).watchEntriesForDay(date));

// --- Routines ---

final activeRoutinesProvider = StreamProvider<List<Routine>>(
    (ref) => ref.watch(routineRepoProvider).watchActive());
final allRoutinesProvider = StreamProvider<List<Routine>>(
    (ref) => ref.watch(routineRepoProvider).watchAll());

/// Routine ids done on a day.
final routinesDoneProvider = StreamProvider.family<Set<int>, String>(
    (ref, date) => ref.watch(routineRepoProvider).watchDoneOn(date));

/// The week's checks, by routine id.
final weekRoutineChecksProvider = StreamProvider.family<Map<int, Set<String>>, String>(
    (ref, weekStart) => ref
        .watch(routineRepoProvider)
        .watchChecks(weekStart, Dates.addDaysKey(weekStart, 6)));
