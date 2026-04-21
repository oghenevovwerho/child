import 'package:child/features/auth/presentation/screens/login_screen.dart';
import 'package:child/features/auth/presentation/screens/splash_screen.dart';
import 'package:child/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:child/features/security/auth_screen.dart';
import 'package:child/features/settings_new/presentation/screens/faq.dart';
import 'package:child/features/grades/grades_screen.dart';
import 'package:child/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:child/features/payment/payment_bloc.dart';
import 'package:child/features/payment/payment_entry.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:child/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:child/features/settings_new/presentation/screens/settings_screen.dart';
import 'package:child/features/subjects/subjects_screen.dart';
import 'package:child/features/tasks/tasks_screen.dart';
import 'package:child/main_shell_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String subjects = '/old_subjects';
  static const String subjectDetail = '/old_subjects/:id';
  static const String assignments = '/assignments';
  static const String assignmentDetail = '/assignments/:id';
  static const String grades = '/grades';
  static const String schedule = '/schedule';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String payments = '/payments';

  static const wallet = '/wallet';
  static const school = '/school';
  static const auth = '/settings/auth';
  static const schoolDetail = '/school-detail';
  static const schoolChildren = '/school-children';
  static const transactions = '/transactions';
  static const personalInfo = '/personal-info';
  static const privacy = '/privacy';
  static const help = '/settings/help';
  static const calendar = '/calendar';
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'shell',
);

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: false,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const NotificationsScreen(),
    ),
    ShellRoute(
      // redirect: (context, state) async {
      //   await Future.delayed(Duration(milliseconds: 5000));
      //   return AppRoutes.auth;
      // },
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainShellScreen(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsScreen(),
          routes: [
            GoRoute(path: "/help", builder: (_, __) => const HelpScreen()),
            GoRoute(
              path: "/auth",
              builder: (context, state) => const AuthScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: DashboardScreen()),
        ),
        GoRoute(
          path: AppRoutes.subjects,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SubjectsScreen()),
        ),
        GoRoute(
          path: AppRoutes.assignments,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: TasksScreen()),
        ),
        GoRoute(
          path: AppRoutes.grades,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: StudentGradesScreen()),
        ),
        GoRoute(
          path: AppRoutes.schedule,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ScheduleScreen()),
        ),
        GoRoute(
          path: AppRoutes.payments,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final secretKey = extra?['secretKey'] as String? ?? '';
            final savedCards =
                extra?['savedCards'] as List<SavedCard>? ??
                [
                  SavedCard(
                    authorizationCode: "authorizationCode",
                    last4: "4563",
                    expMonth: "11",
                    expYear: "28",
                    cardType: "visa",
                    bank: "First Bank",
                    reusable: true,
                  ),
                  SavedCard(
                    authorizationCode: "authorizationCode",
                    last4: "8474",
                    expMonth: "02",
                    expYear: "29",
                    cardType: "mastercard",
                    bank: "Zenith Bank",
                    reusable: true,
                  ),
                ];

            return PaymentEntry(
              paystackSecretKey: secretKey,
              savedCards: savedCards,
              onSuccess: () {
                context.read<PaymentBloc>().add(PaymentReset());
                context.go(AppRoutes.dashboard);
              },
              onCancel: () => context.pop(),
            );
          },
        ),
      ],
    ),
  ],
);
