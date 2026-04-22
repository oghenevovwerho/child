import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/utils/extensions.dart';
import 'package:child/core/widgets/generic_bar.dart';
import 'package:child/features/payment/fee_item_bloc.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PaymentSummaryScreen extends StatefulWidget {
  final VoidCallback onProceed;
  final VoidCallback onCancel;

  const PaymentSummaryScreen({
    super.key,
    required this.onProceed,
    required this.onCancel,
  });

  @override
  State<PaymentSummaryScreen> createState() => _PaymentSummaryScreenState();
}

class _PaymentSummaryScreenState extends State<PaymentSummaryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _headerExpanded = true;
  final ScrollController _scroll = ScrollController();
  late final ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _ctrl.forward();

    _scroll.addListener(() {
      final shouldExpand = _scroll.offset < 60;
      if (shouldExpand != _headerExpanded) {
        setState(() => _headerExpanded = shouldExpand);
      }
    });
    _scrollController = ScrollController()
      ..addListener(() {
        final scrolled = _scrollController.offset > 60;
        if (scrolled != _isScrolled) setState(() => _isScrolled = scrolled);
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF0EDFF),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        controller: _scrollController,
        slivers: [
          GenericExpandableBar(
            context: context,
            scrolled: _isScrolled,
            expandedContent: _ExpandedBarContent(
              isDark: isDark,
              overdueCount: 3,
            ),
            collapsedTitle: Text(
              'Pending fees',
              style: GoogleFonts.winkySans(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.bgDark,
              ),
            ),
          ),
          SliverToBoxAdapter(child: StatsBanner()),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              childCount: sampleFees.length,
              (context, index) {
                final item = sampleFees[index];
                return GestureDetector(
                  onTap: () {
                    context.read<FeeItemBloc>().add(
                      SelectFeeItem(feeItem: item),
                    );
                    showModalBottomSheet(
                      isScrollControlled: true,
                      sheetAnimationStyle: AnimationStyle(
                        duration: Duration(milliseconds: 500),
                      ),
                      constraints: BoxConstraints(maxHeight: 450),
                      enableDrag: true,
                      showDragHandle: true,
                      context: context,
                      builder: (context) {
                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: FeeItemTile(),
                            ),
                            _CostBreakDown(item: item),
                            Spacer(),
                            _PaymentNotes(isDark: isDark),
                            SizedBox(height: 4),
                            _BottomPayBar(
                              item: item,
                              isDark: isDark,
                              onProceed: widget.onProceed,
                            ),
                          ],
                        );
                      },
                    );
                  },
                  child: FeeInvoiceCard(feeItem: item),
                );
              },
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 4)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class FeeItemTile extends StatelessWidget {
  final FeeLineItem? feeItem;

  const FeeItemTile({super.key, this.feeItem});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeeItemBloc, FeeLineItem>(
      builder: (context, stateFeeItem) {
        final item = feeItem ?? stateFeeItem;
        final color = item.category.color;
        final dark = context.dark;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            border: BoxBorder.all(color: color.withAlpha(40)),
            color: dark
                ? AppColors.darkCard.withAlpha(100)
                : Colors.white.withAlpha(180),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color, color.withAlpha(210)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.category.icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.category.label,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: (dark
                                        ? AppColors.textSecDark
                                        : Colors.black87),
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: dark ? AppColors.textSecDark : Colors.black87,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.pending,
                              size: 12,
                              color: AppColors.amber,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Due ${item.dueDate}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: AppColors.amber,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.formattedAmount,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CostBreakDown extends StatelessWidget {
  final FeeLineItem item;

  const _CostBreakDown({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 0),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            "Breakdown",
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [Text("+ Fee to pay"), Text(item.formattedAmount)],
          ),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [Text("+ Processing fee"), Text(item.processingSummary)],
          ),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [Text("+ Stamp duty"), Text('\u20A650')],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                "Total Cost",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                '\u20A6${item.totalWithOperations}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _PaymentNotes extends StatelessWidget {
  final bool isDark;

  const _PaymentNotes({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        AppIcons.shieldFilled,
        AppColors.success,
        'Payments are secured with a 256-bit SSL encryption',
      ),
      (
        AppIcons.receiptFilled,
        AppColors.info,
        "The transaction's receipt will be sent to your email",
      ),
      (
        AppIcons.supportAgent,
        AppColors.primary,
        'All transaction records are kept for future reference',
      ),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Column(
        children: items
            .map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(t.$1, size: 20, color: t.$2),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        t.$3,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.textSecDark
                              : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _BottomPayBar extends StatelessWidget {
  final FeeLineItem item;
  final bool isDark;
  final VoidCallback onProceed;

  const _BottomPayBar({
    required this.item,
    required this.isDark,
    required this.onProceed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8E4FF),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(isDark ? 35 : 18),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        8,
        8,
        8,
        MediaQuery.of(context).padding.bottom + 8,
      ),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Payable',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
              ),
              Text(
                '\u20A6${item.totalWithOperations}',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          SizedBox(
            height: 52,
            width: 180,
            child: ElevatedButton(
              onPressed: onProceed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
                padding: EdgeInsets.zero,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.lockFilled, color: Colors.white, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    'Proceed to payment',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(AppIcons.chevronRight, color: Colors.white, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Invoice Card ──────────────────────────────────────────────────────────────
class FeeInvoiceCard extends StatelessWidget {
  final FeeLineItem? feeItem;

  const FeeInvoiceCard({super.key, this.feeItem});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeeItemBloc, FeeLineItem>(
      builder: (context, stateItem) {
        final item = feeItem ?? stateItem;
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          margin: EdgeInsets.symmetric(vertical: 3.5, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.category.label,
                          style: context.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.description,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: Colors.black.withAlpha(180),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Builder(
                    builder: (context) {
                      if (DateUtils.isSameDay(
                        DateFormat("MMMM dd, yyyy").parse(item.dueDate),
                        DateTime.now(),
                      )) {
                        return Container(
                          padding: const EdgeInsets.only(
                            left: 5,
                            right: 5,
                            bottom: 2.5,
                            top: 2,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: item.category.color.withAlpha(80),
                              width: 0.75,
                            ),
                            color: item.category.color.withAlpha(50),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Due today",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: item.category.color.withAlpha(250),
                            ),
                          ),
                        );
                      } else {
                        if (DateFormat(
                          "MMMM dd, yyyy",
                        ).parse(item.dueDate).isBefore(DateTime.now())) {
                          return Container(
                            padding: const EdgeInsets.only(
                              left: 5,
                              right: 5,
                              bottom: 2.5,
                              top: 2,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.error.withAlpha(80),
                                width: 0.75,
                              ),
                              color: AppColors.error.withAlpha(30),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "Overdue",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                          );
                        }
                        return SizedBox();
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Child info
              Row(
                children: [
                  Icon(
                    item.category.icon,
                    size: 18,
                    color: item.category.color,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Tobore Humble · Basic 3',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const Spacer(),
                  Text(
                    "1st Term, 2024/2025",
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Amount row
              Row(
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        "from ${item.createdAt}",
                        style: TextStyle(
                          color: item.category.color.withAlpha(220),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 1.85,
                            height: 14,
                            decoration: BoxDecoration(
                              color: item.category.color.withAlpha(170),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            "Due at ${item.dueDate}",
                            style: TextStyle(
                              color: Colors.black.withAlpha(180),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Amount', style: const TextStyle(fontSize: 12)),
                      Text(
                        item.formattedAmount,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.black.withAlpha(200),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExpandedBarContent extends StatelessWidget {
  final bool isDark;
  final int overdueCount;

  const _ExpandedBarContent({required this.isDark, required this.overdueCount});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                '3rd Term  |  2026',
                style: tt.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Pending fees',
          style: GoogleFonts.winkySans(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.bgDark,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "All the fees to pay for Tobore",
          style: tt.bodySmall?.copyWith(
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
      ],
    );
  }
}

class Data {
  int totalPoints, todayCount, overdueCount, doneCount;

  Data({
    required this.todayCount,
    required this.totalPoints,
    required this.overdueCount,
    required this.doneCount,
  });
}

class StatsBanner extends StatelessWidget {
  const StatsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 12, 8, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 50,
            bottom: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: title + points pill
                Row(
                  children: [
                    Text(
                      'Fees Statistics',
                      style: tt.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    _PointsPill(),
                  ],
                ),
                const SizedBox(height: 20),
                // Four stat tiles
                Row(
                  mainAxisAlignment: .spaceBetween,
                  mainAxisSize: .max,
                  children: [
                    _StatTile(
                      value: '$dueTodayCount',
                      label: 'Today',
                      icon: AppIcons.today,
                      iconColor: Colors.amber,
                    ),
                    _VDivider(),
                    _StatTile(
                      value: '$overdueCount',
                      label: 'Overdue',
                      icon: AppIcons.warning,
                      iconColor: AppColors.error,
                    ),
                    _VDivider(),
                    _StatTile(
                      value:
                          '${sampleFees.length - (overdueCount + dueTodayCount)}',
                      label: 'Coming up',
                      icon: AppIcons.receipt2,
                      iconColor: AppColors.amber,
                    ),
                    _VDivider(),
                    _StatTile(
                      value: '$categoryCount',
                      label: 'Groups',
                      icon: AppIcons.receipt2,
                      iconColor: AppColors.amber,
                    ),
                    _VDivider(),
                    _StatTile(
                      value: "${sampleFees.length}",
                      label: 'Total',
                      icon: AppIcons.listAlt,
                      iconColor: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

int get dueTodayCount {
  return sampleFees.fold(0, (initial, item) {
    return DateUtils.isSameDay(
          DateFormat("MMMM dd, yyyy").parse(item.dueDate),
          DateTime.now(),
        )
        ? initial + 1
        : initial;
  });
}

num get totalAmount {
  return sampleFees.fold(0, (initial, item) {
    return initial + item.amount;
  });
}

int get overdueCount {
  return sampleFees.fold(0, (initial, item) {
    if (DateUtils.isSameDay(
      DateFormat("MMMM dd, yyyy").parse(item.dueDate),
      DateTime.now(),
    )) {
      //if is same day don't count it as overdue
      return initial;
    }
    final overdue = DateFormat(
      "MMMM dd, yyyy",
    ).parse(item.dueDate).isBefore(DateTime.now());
    if (overdue) {
      return initial + 1;
    }
    return initial;
  });
}

int get categoryCount {
  final Set<FeeCategory> foundCategories = {};
  for (final item in sampleFees) {
    if (foundCategories.contains(item.category)) {
      continue;
    }
    foundCategories.add(item.category);
  }
  return foundCategories.length;
}

class _PointsPill extends StatelessWidget {
  const _PointsPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        'Total \u20A6${NumberFormat.decimalPattern("en_US").format(totalAmount)}',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;

  const _StatTile({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      children: [
        Row(
          crossAxisAlignment: .center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 4),
            Text(
              value,
              style: tt.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: tt.labelLarge?.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 30,
    color: Colors.white.withValues(alpha: 0.2),
  );
}
