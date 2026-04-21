import 'package:badges/badges.dart' as badges;
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/features/payment/fee_item_bloc.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:child/features/payment/payment_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentReceiptScreen extends StatefulWidget {
  final PaymentChannel channel;
  final TransactionVerification? verification;
  final VoidCallback onDone;
  final String reference;

  const PaymentReceiptScreen({
    super.key,
    required this.reference,
    required this.channel,
    required this.verification,
    required this.onDone,
  });

  @override
  State<PaymentReceiptScreen> createState() => _PaymentReceiptScreenState();
}

class _PaymentReceiptScreenState extends State<PaymentReceiptScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkCtrl;
  late AnimationController _confettiCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _checkScale, _checkOpacity, _fade;

  @override
  void initState() {
    super.initState();
    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );

    _checkScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.25), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOut));
    _checkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkCtrl, curve: const Interval(0, 0.4)),
    );
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) {
        _checkCtrl.forward();
        _confettiCtrl.forward();
      }
    });
    Future.delayed(const Duration(milliseconds: 380), () {
      if (mounted) _fadeCtrl.forward();
    });
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    _confettiCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final v = widget.verification;
    final item = context.read<FeeItemBloc>().state;
    final tt = Theme.of(context).textTheme;
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}  '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
    final ref = v?.reference ?? widget.reference;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF0EDFF),
      body: Stack(
        children: [
          // Confetti layer
          AnimatedBuilder(
            animation: _confettiCtrl,
            builder: (_, _) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _ConfettiPainter(_confettiCtrl.value),
            ),
          ),
          // Pinned header + scrollable receipt + pinned done button
          Column(
            children: [
              _ReceiptHeader(isDark: isDark),
              Expanded(
                child: FadeTransition(
                  opacity: _fade,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    children: [
                      // Success circle
                      Center(
                        child: ScaleTransition(
                          scale: _checkScale,
                          child: FadeTransition(
                            opacity: _checkOpacity,
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.success,
                                    Color(0xFF34D399),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.success.withAlpha(90),
                                    blurRadius: 28,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                AppIcons.check,
                                color: Colors.white,
                                size: 52,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          'Payment Successful! 🎉',
                          style: tt.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Center(
                        child: Text(
                          'School fee payment confirmed',
                          style: tt.bodyMedium?.copyWith(
                            color: isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Amount pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withAlpha(75),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'AMOUNT PAID',
                              style: tt.labelSmall?.copyWith(
                                color: Colors.white.withAlpha(175),
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '\u20A6${item.totalWithOperations}',
                              style: tt.displayLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              "NGN",
                              style: tt.labelSmall?.copyWith(
                                color: Colors.white.withAlpha(170),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Receipt card
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFE8E4FF),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Card header
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.success.withAlpha(
                                  isDark ? 22 : 14,
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(18),
                                ),
                                border: Border(
                                  bottom: BorderSide(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : const Color(0xFFE8E4FF),
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withAlpha(
                                        isDark ? 38 : 22,
                                      ),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      AppIcons.receiptFilled,
                                      color: AppColors.success,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Official Receipt',
                                          style: tt.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          "Excellent Pillars",
                                          style: tt.labelSmall?.copyWith(
                                            color: isDark
                                                ? AppColors.textSecDark
                                                : AppColors.textSecLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  badges.Badge(
                                    badgeContent: const Text(
                                      'PAID',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    badgeStyle: const badges.BadgeStyle(
                                      badgeColor: AppColors.success,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      AppIcons.checkCircleFill,
                                      color: AppColors.success,
                                      size: 22,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Receipt rows
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  ...[
                                    _row(
                                      context,
                                      'Student',
                                      "Tobore Humble",
                                      isDark,
                                    ),
                                    _div(isDark),
                                    _row(context, 'Admission', "432", isDark),
                                    _div(isDark),
                                    _row(context, 'Class', "Grade 5", isDark),
                                    _div(isDark),
                                  ],
                                  ...[
                                    _row(context, 'Term', "1st Term", isDark),
                                    _div(isDark),
                                  ],
                                  ...[
                                    _row(context, 'Year', "2025", isDark),
                                    _div(isDark),
                                  ],
                                  _rowWithAction(
                                    context,
                                    'Reference',
                                    ref,
                                    isDark,
                                    onCopy: () {
                                      Clipboard.setData(
                                        ClipboardData(text: ref),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Reference copied'),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                  _div(isDark),
                                  _row(
                                    context,
                                    'Channel',
                                    widget.channel.label,
                                    isDark,
                                  ),
                                  _div(isDark),
                                  _row(context, 'Date', dateStr, isDark),
                                  _div(isDark),
                                  _row(
                                    context,
                                    'Status',
                                    'Successful ✓',
                                    isDark,
                                    valueColor: AppColors.success,
                                  ),

                                  const SizedBox(height: 14),
                                  // Fee breakdown mini
                                  Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkSurface
                                          : const Color(0xFFF8F6FF),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: isDark
                                            ? AppColors.darkBorder
                                            : const Color(0xFFE8E4FF),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Fee Breakdown',
                                          style: tt.labelMedium?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppColors.textSecDark
                                                : AppColors.textSecLight,
                                          ),
                                        ),
                                        const SizedBox(height: 9),
                                        FeeItemTile(),
                                        Divider(
                                          height: 1,
                                          color: isDark
                                              ? AppColors.darkBorder
                                              : const Color(0xFFEEEBFF),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'TOTAL',
                                                style: tt.titleSmall?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '\u20A6${item.totalWithOperations}',
                                              style: tt.titleSmall?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Action row
                      Row(
                        children: [
                          Expanded(
                            child: _actionBtn(
                              context,
                              AppIcons.share,
                              'Share',
                              AppColors.info,
                              isDark,
                              () {},
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: _actionBtn(
                              context,
                              AppIcons.download,
                              'Download',
                              AppColors.primary,
                              isDark,
                              () {},
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      _actionBtn(
                        context,
                        AppIcons.supportAgent,
                        'Contact Bursar',
                        AppColors.amber,
                        isDark,
                        () {},
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              // Pinned Done button
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : const Color(0xFFE8E4FF),
                    ),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  MediaQuery.of(context).padding.bottom + 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: widget.onDone,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(AppIcons.home2, color: Colors.white, size: 18),
                        const SizedBox(width: 9),
                        Text(
                          'Back to Home',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext ctx,
    String label,
    String value,
    bool isDark, {
    Color? valueColor,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _rowWithAction(
    BuildContext ctx,
    String label,
    String value,
    bool isDark, {
    required VoidCallback onCopy,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(
          label,
          style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(
              ctx,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: onCopy,
          child: Icon(AppIcons.copy, size: 15, color: AppColors.primary),
        ),
      ],
    ),
  );

  Widget _div(bool isDark) => Divider(
    height: 1,
    color: isDark
        ? AppColors.darkBorder.withAlpha(100)
        : const Color(0xFFEEEBFF),
  );

  Widget _actionBtn(
    BuildContext ctx,
    IconData icon,
    String label,
    Color color,
    bool isDark,
    VoidCallback onTap,
  ) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 22 : 14),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 7),
          Text(
            label,
            style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
class _ReceiptHeader extends StatelessWidget {
  final bool isDark;

  const _ReceiptHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.success, Color(0xFF059669)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(25),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  AppIcons.checkCircleFill,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Payment Receipt',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              badges.Badge(
                badgeContent: const Text(
                  '✓',
                  style: TextStyle(color: Colors.white, fontSize: 9),
                ),
                badgeStyle: const badges.BadgeStyle(
                  badgeColor: Colors.white24,
                  padding: EdgeInsets.all(4),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(22),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    'CONFIRMED',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CONFETTI PAINTER (unchanged logic, just cleaned up)
// ─────────────────────────────────────────────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final double progress;

  _ConfettiPainter(this.progress);

  static const _colors = [
    AppColors.primary,
    AppColors.success,
    AppColors.amber,
    AppColors.info,
    AppColors.rose,
    AppColors.secondary,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 55; i++) {
      final delay = ((i * 41.3) % 60) / 100;
      final speed = 0.4 + ((i * 17.7) % 60) / 100;
      final t = ((progress - delay) * speed).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final x = ((i * 137.5) % 100) / 100 * size.width;
      final y = -20 + (size.height + 40) * Curves.easeIn.transform(t);
      final opacity = t < 0.7 ? 1.0 : 1.0 - (t - 0.7) / 0.3;
      final sz = 4.0 + ((i * 7.3) % 8);

      final paint = Paint()
        ..color = _colors[i % _colors.length].withAlpha((opacity * 210).round())
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(((i * 23.5) % 360) * 3.14159 / 180 * t * 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: sz, height: sz * 0.5),
          const Radius.circular(1),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
