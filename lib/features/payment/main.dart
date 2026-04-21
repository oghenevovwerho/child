// import 'package:child/core/app_router.dart';
// import 'package:child/core/app_theme.dart';
// import 'package:child/core/theme_bloc.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);
//   runApp(const ChildApp());
// }
//
// class ChildApp extends StatelessWidget {
//   const ChildApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => ThemeBloc()..add(LoadTheme()),
//       child: BlocBuilder<ThemeBloc, ThemeState>(
//         builder: (context, state) {
//           return MaterialApp.router(
//             title: 'Child',
//             debugShowCheckedModeBanner: false,
//             theme: AppTheme.light,
//             darkTheme: AppTheme.dark,
//             themeMode: state.themeMode,
//             routerConfig: appRouter,
//           );
//         },
//       ),
//     );
//   }
// }
