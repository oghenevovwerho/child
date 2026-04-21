import 'package:child/features/auth/presentation/screens/login_screen.dart';
import 'package:child/features/auth/presentation/screens/splash_screen.dart';
import 'package:child/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:child/features/settings/calendar/academic_calendar_screen.dart';
import 'package:child/features/settings/help/faq.dart';
import 'package:child/features/grades/grades_screen.dart';
import 'package:child/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:child/features/payment/payment_bloc.dart';
import 'package:child/features/payment/payment_entry.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:child/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:child/features/settings/personal_info/peorsonal_info_screen.dart';
import 'package:child/features/settings/privacy/privacy_screen.dart';
import 'package:child/features/settings/school/school_children_screen.dart';
import 'package:child/features/settings/school/school_detail_screen.dart';
import 'package:child/features/settings/settings_screen.dart';
import 'package:child/features/settings/security/security_screen.dart';
import 'package:child/features/settings/transactions/transactions_screen.dart';
import 'package:child/features/settings/wallet/wallet_screen.dart';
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

  static const wallet = '/settings/wallet';
  static const school = '/settings/school';
  static const securitySettings = '/settings/security-settings';
  static const schoolDetail = '/settings/school-detail';
  static const schoolChildren = '/settings/school-children';
  static const transactions = '/settings/transactions';
  static const personalInfo = '/settings/personal-info';
  static const privacy = '/settings/privacy';
  static const helpAndFaqs = '/settings/help-and-faqs';
  static const calendar = '/settings/calendar';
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
            GoRoute(
              path: "/help-and-faqs",
              builder: (_, __) => const HelpScreen(),
            ),
            GoRoute(
              path: "/security-settings",
              builder: (context, state) => const SecuritySettingScreen(),
            ),
            GoRoute(
              path: "/personal-info",
              builder: (context, state) => const PersonalInfoScreen(),
            ),
            GoRoute(
              path: "/transactions",
              builder: (context, state) => const TransactionsScreen(),
            ),
            GoRoute(
              path: "/school-detail",
              builder: (context, state) => const SchoolDetailScreen(),
            ),
            GoRoute(
              path: "/school-children",
              builder: (context, state) => const SchoolChildrenScreen(),
            ),
            GoRoute(
              path: "/calendar",
              builder: (context, state) => const AcademicCalendarScreen(),
            ),
            GoRoute(
              path: "/privacy",
              builder: (context, state) => const PrivacyScreen(),
            ),
            GoRoute(
              path: "/wallet",
              builder: (context, state) => const WalletScreen(),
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
