import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/features/payment/fee_item_bloc.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentChannelScreen extends StatefulWidget {
  final ValueChanged<PaymentChannel> onChannelSelected;
  final VoidCallback onBack;

  const PaymentChannelScreen({
    super.key,
    required this.onChannelSelected,
    required this.onBack,
  });

  @override
  State<PaymentChannelScreen> createState() => _PaymentChannelScreenState();
}

class _PaymentChannelScreenState extends State<PaymentChannelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _headerExpanded = true;
  final ScrollController _scroll = ScrollController();

  static const _groups = [
    {
      'title': '⚡  Instant',
      'channels': [
        PaymentChannel.card,
        PaymentChannel.applePay,
        PaymentChannel.bank,
      ],
    },
    {
      'title': '📱  Mobile',
      'channels': [
        PaymentChannel.ussd,
        PaymentChannel.mobileMoney,
        PaymentChannel.payAttitude,
      ],
    },
    {
      'title': '🏦  Transfer & QR',
      'channels': [
        PaymentChannel.bankTransfer,
        PaymentChannel.qr,
        PaymentChannel.eft,
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _ctrl.forward();

    _scroll.addListener(() {
      final shouldExpand = _scroll.offset < 50;
      if (shouldExpand != _headerExpanded) {
        setState(() => _headerExpanded = shouldExpand);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF0EDFF),
      body: Column(
        children: [
          // ── Pinned header ─────────────────────────────────────────────
          _ChannelHeader(
            isDark: isDark,
            expanded: _headerExpanded,
            onBack: widget.onBack,
          ),
          // ── Scrollable channel list ───────────────────────────────────
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
              children: [
                for (final group in _groups) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 2),
                    child: Text(
                      group['title'] as String,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.white.withAlpha(200)
                                : const Color(0xFF1A1A2E),
                          ),
                    ),
                  ),
                  ...(group['channels'] as List<PaymentChannel>)
                      .asMap()
                      .entries
                      .map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: _ChannelCard(
                            channel: e.value,
                            isDark: isDark,
                            animDelay: e.key * 0.07,
                            animCtrl: _ctrl,
                            onTap: () => widget.onChannelSelected(e.value),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _ChannelHeader extends StatelessWidget {
  final bool isDark, expanded;
  final VoidCallback onBack;

  const _ChannelHeader({
    required this.isDark,
    required this.expanded,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final item = context.read<FeeItemBloc>().state;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5B21B6), Color(0xFF3730A3)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(right: -35, top: -35, child: _c(150, 0.07)),
            Positioned(left: -15, bottom: -15, child: _c(80, 0.05)),
            AnimatedPadding(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.fromLTRB(16, 12, 16, expanded ? 18 : 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: onBack,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(28),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            AppIcons.arrowBackIos,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Choose Payment',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            if (!expanded)
                              Builder(
                                builder: (context) {
                                  return Text(
                                    item.formattedAmount,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: Colors.white.withAlpha(200),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      // badges.Badge(
                      //   badgeContent: Text(
                      //     "1",
                      //     style: TextStyle(
                      //       color: Colors.white,
                      //       fontSize: 12,
                      //       fontWeight: FontWeight.w500,
                      //     ),
                      //   ),
                      //   position: badges.BadgePosition.topEnd(
                      //     top: -13,
                      //     end: -11,
                      //   ),
                      //   badgeStyle: const badges.BadgeStyle(
                      //     padding: EdgeInsets.fromLTRB(8, 2, 8, 2),
                      //     shape: badges.BadgeShape.twitter,
                      //   ),
                      //   child: Container(
                      //     padding: const EdgeInsets.symmetric(
                      //       horizontal: 8,
                      //       vertical: 8,
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white.withAlpha(22),
                      //       borderRadius: BorderRadius.circular(14),
                      //     ),
                      //     child: Text(
                      //       'Pending items',
                      //       style: Theme.of(context).textTheme.labelLarge
                      //           ?.copyWith(color: Colors.white.withAlpha(230)),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                  // Expanded amount + school strip
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 250),
                    crossFadeState: expanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(18),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withAlpha(35)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.schoolFilled,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Fees to pay",
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  Text(
                                    "James may",
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: Colors.white.withAlpha(190),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              "${item.totalWithOperations}",
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    secondChild: const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _c(double s, double o) => Container(
    width: s,
    height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withAlpha((o * 255).round()),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
class _ChannelCard extends StatefulWidget {
  final PaymentChannel channel;
  final bool isDark;
  final double animDelay;
  final AnimationController animCtrl;
  final VoidCallback onTap;

  const _ChannelCard({
    required this.channel,
    required this.isDark,
    required this.animDelay,
    required this.animCtrl,
    required this.onTap,
  });

  @override
  State<_ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends State<_ChannelCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ch = widget.channel;
    final color = ch.color;
    final isDark = widget.isDark;

    return AnimatedBuilder(
      animation: widget.animCtrl,
      builder: (_, child) {
        final delay = widget.animDelay.clamp(0.0, 0.7);
        final t = ((widget.animCtrl.value - delay) / (1 - delay)).clamp(
          0.0,
          1.0,
        );
        final curved = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: curved,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - curved)),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFE8E4FF),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withAlpha(210)],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: color.withAlpha(60),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(ch.icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ch.label,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (ch.isInstant)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withAlpha(
                                    isDark ? 38 : 22,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'INSTANT',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 9,
                                      ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ch.subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: isDark
                                    ? AppColors.textSecDark
                                    : AppColors.textSecLight,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withAlpha(isDark ? 28 : 14),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: color.withAlpha(70)),
                        ),
                        child: Text(
                          ch.processingTime,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Icon(
                        AppIcons.chevronRight,
                        size: 13,
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
