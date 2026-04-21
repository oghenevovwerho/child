import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/utils/extensions.dart';
import 'package:child/features/payment/fee_item_bloc.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  bool _headerExpanded = true;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();

    _scroll.addListener(() {
      final shouldExpand = _scroll.offset < 60;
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
      appBar: AppBar(
        elevation: 24,
        title: Text("Pending fees", style: context.textTheme.headlineLarge),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: ListView.separated(
            itemCount: sampleFees.length,
            separatorBuilder: (context, index) {
              return Divider(
                color: Colors.black45,
                height: 0.1,
                thickness: 0.0,
              );
            },
            controller: _scroll,
            itemBuilder: (context, index) {
              final item = sampleFees[index];
              return GestureDetector(
                onTap: () {
                  context.read<FeeItemBloc>().add(SelectFeeItem(feeItem: item));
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

// ─────────────────────────────────────────────────────────────────────────────
// class _TotalsSummary extends StatelessWidget {
//   final int selectedTotal;
//   final bool isDark;
//   final int itemCount;
//
//   const _TotalsSummary({
//     required this.selectedTotal,
//     required this.isDark,
//     required this.itemCount,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final allTotal = order.lineItems.fold(0, (s, i) => s + i.amountKobo);
//     final paidTotal = order.lineItems
//         .where((i) => i.isPaid)
//         .fold(0, (s, i) => s + i.amountKobo);
//     final outstanding = allTotal - paidTotal;
//
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.darkCard : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isDark ? AppColors.darkBorder : const Color(0xFFE8E4FF),
//         ),
//       ),
//       child: Column(
//         children: [
//           _row(context, 'Total Fees', order.formatAmount(allTotal)),
//           if (paidTotal > 0) ...[
//             const SizedBox(height: 7),
//             _row(
//               context,
//               'Already Paid',
//               '− ${order.formatAmount(paidTotal)}',
//               valueColor: AppColors.success,
//             ),
//           ],
//           const SizedBox(height: 7),
//           _row(
//             context,
//             'Outstanding',
//             order.formatAmount(outstanding),
//             valueColor: AppColors.error,
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 10),
//             child: Divider(
//               height: 1,
//               color: isDark ? AppColors.darkBorder : const Color(0xFFEEEBFF),
//             ),
//           ),
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Paying for',
//                       style: Theme.of(context).textTheme.labelMedium?.copyWith(
//                         color: isDark
//                             ? AppColors.textSecDark
//                             : AppColors.textSecLight,
//                       ),
//                     ),
//                     Text(
//                       "$itemCount of ${order.lineItems.length} ${order.lineItems.length == 1 ? 'item' : 'items'}",
//                       style: Theme.of(context).textTheme.labelSmall?.copyWith(
//                         color: isDark
//                             ? AppColors.textSecDark
//                             : AppColors.textSecLight,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               ShaderMask(
//                 shaderCallback: (b) => const LinearGradient(
//                   colors: [AppColors.primary, AppColors.secondary],
//                 ).createShader(b),
//                 child: Text(
//                   order.formatAmount(selectedTotal),
//                   style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _row(
//     BuildContext ctx,
//     String label,
//     String value, {
//     Color? valueColor,
//   }) => Row(
//     crossAxisAlignment: .center,
//     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//     children: [
//       Text(
//         label,
//         style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
//           color: ctx.dark ? AppColors.textSecDark : AppColors.textSecLight,
//         ),
//       ),
//       Text(
//         value,
//         style: Theme.of(ctx).textTheme.titleMedium?.copyWith(color: valueColor),
//       ),
//     ],
//   );
// }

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
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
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
                    if (DateFormat(
                      "MMMM dd, yyyy",
                    ).parse(item.dueDate).isBefore(DateTime.now()))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withAlpha(80),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "Due",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error.withAlpha(250),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),

                // Child info
                Row(
                  children: [
                    Icon(item.category.icon, size: 18),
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
                            color: AppColors.primary.withAlpha(180),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 1.85,
                              height: 14,
                              decoration: BoxDecoration(
                                color: AppColors.error.withAlpha(160),
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              "Due at ${item.dueDate}",
                              style: TextStyle(
                                color: Colors.black54,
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
                        Text(
                          'Amount',
                          style: const TextStyle(
                            fontSize: 12,
                            // color: FeeTheme.textMuted,
                          ),
                        ),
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

                // Progress bar
                // if (!invoice.isFullyPaid) ...[
                //   const SizedBox(height: 10),
                //   ClipRRect(
                //     borderRadius: BorderRadius.circular(4),
                //     child: LinearProgressIndicator(
                //       value: invoice.progressPercent,
                //       backgroundColor: FeeTheme.divider,
                //       valueColor: AlwaysStoppedAnimation<Color>(
                //         invoice.status == FeeStatus.overdue
                //             ? FeeTheme.error
                //             : FeeTheme.primary,
                //       ),
                //       minHeight: 5,
                //     ),
                //   ),
                //   const SizedBox(height: 4),
                //   Text(
                //     '${(invoice.progressPercent * 100).toStringAsFixed(0)}% paid',
                //     style: const TextStyle(
                //       fontSize: 11,
                //       color: FeeTheme.textMuted,
                //     ),
                //   ),
                // ],

                // if (canPay) ...[
                //   const SizedBox(height: 14),
                //   SizedBox(
                //     width: double.infinity,
                //     child: FilledButton(
                //       onPressed: onPay,
                //       style: FilledButton.styleFrom(
                //         backgroundColor: invoice.status == FeeStatus.overdue
                //             ? FeeTheme.error
                //             : FeeTheme.primary,
                //         padding: const EdgeInsets.symmetric(vertical: 12),
                //         shape: RoundedRectangleBorder(
                //           borderRadius: BorderRadius.circular(10),
                //         ),
                //       ),
                //       child: Text(
                //         invoice.status == FeeStatus.overdue
                //             ? 'Pay Now (Overdue)'
                //             : invoice.status == FeeStatus.partiallyPaid
                //             ? 'Continue Payment'
                //             : 'Pay Fee',
                //         style: const TextStyle(
                //           fontWeight: FontWeight.w600,
                //           fontSize: 14,
                //         ),
                //       ),
                //     ),
                //   ),
                // ],
              ],
            ),
          ),
        );
      },
    );
  }
}
