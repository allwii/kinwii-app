import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/dates.dart';
import 'data/providers.dart';
import 'data/repositories/settings_repository.dart';
import 'features/goals/goal_detail_screen.dart';
import 'features/goals/goals_screen.dart';
import 'features/journal/journal_day_screen.dart';
import 'features/journal/journal_screen.dart';
import 'features/lock/lock_gate.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/reflect/reflection_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/today/today_screen.dart';
import 'features/week/week_screen.dart';
import 'features/week/weekly_review_screen.dart';
import 'l10n/l10n.dart';
import 'services/notification_service.dart';
import 'services/subscription_service.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Whether onboarding is complete; drives the router redirect.
final onboardedNotifier = ValueNotifier<bool>(false);

GoRouter _buildRouter() => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/today',
      refreshListenable: onboardedNotifier,
      redirect: (context, state) {
        final onOnboarding = state.matchedLocation == '/onboarding';
        if (!onboardedNotifier.value) return onOnboarding ? null : '/onboarding';
        if (onOnboarding) return '/today';
        return null;
      },
      routes: [
        GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
        GoRoute(
          path: '/reflect',
          pageBuilder: (_, state) => MaterialPage(
            fullscreenDialog: true,
            child: ReflectionScreen(
                date: state.uri.queryParameters['date'] ?? Dates.todayKey()),
          ),
        ),
        GoRoute(
          path: '/week/review',
          pageBuilder: (_, state) => MaterialPage(
            fullscreenDialog: true,
            child: WeeklyReviewScreen(
              weekStart: state.uri.queryParameters['week'] ?? Dates.weekStartKey(Dates.today()),
            ),
          ),
        ),
        GoRoute(
          path: '/week/plan',
          pageBuilder: (_, state) => MaterialPage(
            fullscreenDialog: true,
            child: WeeklyReviewScreen(
              weekStart: state.uri.queryParameters['week'] ?? Dates.weekStartKey(Dates.today()),
              planOnly: true,
            ),
          ),
        ),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(
          path: '/goals/:id',
          builder: (_, state) =>
              GoalDetailScreen(goalId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/journal/day/:date',
          builder: (_, state) => JournalDayScreen(date: state.pathParameters['date']!),
        ),
        ShellRoute(
          builder: (_, __, child) => AppShell(child: child),
          routes: [
            GoRoute(
                path: '/today',
                pageBuilder: (_, __) => const NoTransitionPage(child: TodayScreen())),
            GoRoute(
                path: '/week',
                pageBuilder: (_, __) => const NoTransitionPage(child: WeekScreen())),
            GoRoute(
                path: '/goals',
                pageBuilder: (_, __) => const NoTransitionPage(child: GoalsScreen())),
            GoRoute(
                path: '/journal',
                pageBuilder: (_, __) => const NoTransitionPage(child: JournalScreen())),
          ],
        ),
      ],
    );

class KinwiiApp extends ConsumerStatefulWidget {
  const KinwiiApp({super.key, required this.initialSettings});
  final AppSettings initialSettings;

  @override
  ConsumerState<KinwiiApp> createState() => _KinwiiAppState();
}

class _KinwiiAppState extends ConsumerState<KinwiiApp> with WidgetsBindingObserver {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    onboardedNotifier.value = widget.initialSettings.onboardingComplete;
    _router = _buildRouter();
    WidgetsBinding.instance.addObserver(this);

    NotificationService.onRoute = (route) {
      if (!onboardedNotifier.value) return;
      if (route == '/today') {
        _router.go('/today');
      } else {
        _router.go('/today');
        _router.push(route);
      }
    };
    WidgetsBinding.instance.addPostFrameCallback((_) => NotificationService.flushPending());

    // What campaigns and the paywall can target: counts and flags only.
    final pro = ref.read(proStatusProvider.notifier);
    ref.listenManual(aiAvailableProvider, (_, next) {
      final ai = next.valueOrNull;
      if (ai != null) pro.describe({'ai_available': ai});
    }, fireImmediately: true);
    ref.listenManual(plannedDayCountProvider, (_, next) {
      final days = next.valueOrNull;
      if (days != null) pro.describe({'planned_days': days});
    }, fireImmediately: true);
    ref.listenManual(activeGoalsProvider, (_, next) {
      final goals = next.valueOrNull;
      if (goals != null) pro.describe({'active_goals': goals.length});
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Roll over to a new day if the app was left open overnight.
      final today = Dates.todayKey();
      if (ref.read(todayKeyProvider) != today) {
        ref.read(todayKeyProvider.notifier).state = today;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback: L10n.resolve,
        theme: AppTheme.light,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
        builder: (context, child) =>
            LockGate(initiallyLocked: widget.initialSettings.lockEnabled, child: child!),
      ),
    );
  }
}
