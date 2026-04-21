import 'package:child/features/payment/payment_bloc.dart';
import 'package:child/features/payment/payment_channel_screen.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:child/features/payment/payment_processing_screen.dart';
import 'package:child/features/payment/payment_receipt_screen.dart';
import 'package:child/features/payment/payment_summary_screen.dart';
import 'package:child/features/payment/paystack_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Entry point for the entire payment flow.
/// Wraps everything in a single BlocProvider and manages step routing.
class PaymentEntry extends StatelessWidget {
  final String paystackSecretKey;
  final List<SavedCard> savedCards;
  final VoidCallback onSuccess;
  final VoidCallback? onCancel;

  const PaymentEntry({
    super.key,
    required this.paystackSecretKey,
    this.savedCards = const [],
    required this.onSuccess,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentBloc(
        repository: PaystackRepository(secretKey: paystackSecretKey),
      ),
      child: _PaymentFlowNavigator(
        savedCards: savedCards,
        onSuccess: onSuccess,
        onCancel: onCancel,
      ),
    );
  }
}

class _PaymentFlowNavigator extends StatefulWidget {
  final List<SavedCard> savedCards;
  final VoidCallback onSuccess;
  final VoidCallback? onCancel;

  const _PaymentFlowNavigator({
    required this.savedCards,
    required this.onSuccess,
    this.onCancel,
  });

  @override
  State<_PaymentFlowNavigator> createState() => _PaymentFlowNavigatorState();
}

class _PaymentFlowNavigatorState extends State<_PaymentFlowNavigator> {
  void _goToChannel(BuildContext ctx) {
    Navigator.of(ctx).push<void>(
      _slide(
        PaymentChannelScreen(
          onChannelSelected: (ch) {
            _toChannelScreen(ctx, ch);
          },
          onBack: () => GoRouter.of(context).pop(),
        ),
      ),
    );
  }

  void _toChannelScreen(BuildContext ctx, PaymentChannel channel) {
    Navigator.of(ctx).push<void>(
      _slide(
        PaymentProcessingScreen(
          channel: channel,
          savedCards: widget.savedCards,
          onSuccess: (verification, reference) {
            Navigator.of(ctx).pushAndRemoveUntil(
              _fade(
                PaymentReceiptScreen(
                  reference: reference,
                  channel: channel,
                  verification: verification,
                  onDone: widget.onSuccess,
                ),
              ),
              (route) => route.isFirst,
            );
          },
          onBack: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PaymentSummaryScreen(
      onProceed: () => _goToChannel(context),
      onCancel: widget.onCancel ?? () => GoRouter.of(context).pop(),
    );
  }

  static Route<void> _slide(Widget page) => PageRouteBuilder<void>(
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, anim, _, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 350),
  );

  static Route<void> _fade(Widget page) => PageRouteBuilder<void>(
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, anim, _, child) =>
        FadeTransition(opacity: anim, child: child),
    transitionDuration: const Duration(milliseconds: 400),
  );
}
