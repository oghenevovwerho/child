import 'package:child/app_router.dart';
import 'package:child/core/claude_notes.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/theme/theme_bloc.dart';
import 'package:child/features/schedule/schedules_bloc.dart';
import 'package:child/features/payment/fee_item_bloc.dart';
import 'package:child/features/payment/payment_bloc.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:child/features/payment/paystack_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// =============================================================================
// 5️⃣ MAIN ENTRY POINT (Freeze Fixed)
// =============================================================================

void main() async {
  // WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  //
  // // 1️⃣ Non-blocking setup (listeners, plugin init, token fetch if already authorized)
  // await NotificationManager.setup();
  // runApp(const ChildApp());
  //
  // // 3️⃣ Defer permission prompt until after first frame is rendered
  // WidgetsBinding.instance.addPostFrameCallback((_) {
  //   NotificationManager.requestPermission();
  // });

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.instance.initialize();
  NotificationNavigator.instance.attach(appRouter);
  NotificationImageHelper.clearOldCache().ignore();
  runApp(const ChildApp());
}

String _key({required bool live}) => live
    ? "sk_live_f5277f6db9e8dcfc2f992e53b93b79ede23e800c"
    : "sk_test_13aba9b5b093a5f49162faa9f915c841f75bc1a0";

class ChildApp extends StatefulWidget {
  const ChildApp({super.key});

  @override
  State<ChildApp> createState() => _ChildAppState();
}

class _ChildAppState extends State<ChildApp> {
  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Future.delayed(Duration(seconds: 5), () async {
    //     await NotificationManager.initialize();
    //   });
    // });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => PaymentBloc(
            repository: PaystackRepository(secretKey: _key(live: true)),
          ),
        ),
        BlocProvider(create: (_) => SchedulesBloc()),
        BlocProvider(
          create: (_) => FeeItemBloc(
            FeeLineItem(
              id: "",
              createdAt: "10 Apr 2026",
              amount: 0,
              dueDate: "31 Apr 2026",
              category: FeeCategory.boarding,
              description: "",
            ),
          ),
        ),
        BlocProvider(create: (_) => ThemeBloc()..add(const ThemeLoaded())),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: 'HOT Child',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
