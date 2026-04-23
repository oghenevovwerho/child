// import 'package:child/core/state/app_icons.dart';
// import 'package:child/features/payment/payment_entry.dart';
// import 'package:child/features/payment/payment_models.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
//
// class AppRoutes {
//   static const String home = '/';
//   static const String payment = '/payment';
// }
//
// final GoRouter appRouter = GoRouter(
//   initialLocation: AppRoutes.home,
//   routes: [
//     GoRoute(
//       path: AppRoutes.home,
//       builder: (context, state) => const _HomeStub(),
//     ),
//     GoRoute(
//       path: AppRoutes.payment,
//       builder: (context, state) {
//         final extra = state.extra as Map<String, dynamic>?;
//         final order =
//             extra?['order'] as PaymentOrder? ?? DemoSchoolData.sampleOrder();
//         final secretKey = extra?['secretKey'] as String? ?? '';
//         final savedCards = extra?['savedCards'] as List<SavedCard>? ?? [];
//
//         return PaymentFlow(
//           order: order,
//           paystackSecretKey: secretKey,
//           savedCards: savedCards,
//           onSuccess: () => context.go(AppRoutes.home),
//           onCancel: () => context.pop(),
//         );
//       },
//     ),
//   ],
// );
//
// class _HomeStub extends StatelessWidget {
//   const _HomeStub();
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Scaffold(
//       appBar: AppBar(title: const Text('Child App — Demo')),
//       body: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               'Greenfield Academy',
//               style: Theme.of(context).textTheme.headlineMedium,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Tap below to open the school fee payment flow.',
//               style: Theme.of(context).textTheme.bodyMedium,
//             ),
//             const SizedBox(height: 32),
//             SizedBox(
//               width: double.infinity,
//               height: 56,
//               child: ElevatedButton.icon(
//                 onPressed: () => context.go(
//                   AppRoutes.payment,
//                   extra: {
//                     'order': DemoSchoolData.sampleOrder(),
//                     'secretKey': 'sk_test_YOUR_PAYSTACK_KEY_HERE',
//                     'savedCards': <SavedCard>[],
//                   },
//                 ),
//                 icon: Icon(AppIcons.schoolFilled, color: Colors.white),
//                 label: const Text('Pay School Fees'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
