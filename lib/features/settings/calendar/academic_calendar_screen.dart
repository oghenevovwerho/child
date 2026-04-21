import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class _CalendarEvent {
  const _CalendarEvent({
    required this.title,
    required this.date,
    required this.type,
    this.description,
  });

  final String title;
  final DateTime date;
  final String type;
  final String? description;

  Color get color {
    switch (type) {
      case 'holiday':
        return AppColors.error;
      case 'exam':
        return AppColors.amber;
      case 'event':
        return AppColors.sky;
      case 'payment':
        return AppColors.emerald;
      default:
        return AppColors.primary;
    }
  }

  IconData get icon {
    switch (type) {
      case 'holiday':
        return AppIcons.star;
      case 'exam':
        return AppIcons.certificate;
      case 'event':
        return AppIcons.calendar;
      case 'payment':
        return AppIcons.payments;
      default:
        return AppIcons.info;
    }
  }
}

final _events = [
  _CalendarEvent(
    title: 'Good Friday',
    date: DateTime(2025, 4, 18),
    type: 'holiday',
    description: 'School closed for public holiday',
  ),
  _CalendarEvent(
    title: 'First Term Ends',
    date: DateTime(2025, 4, 26),
    type: 'event',
    description: 'Last day of first term 2024/2025',
  ),
  _CalendarEvent(
    title: 'Mid-Term Exams',
    date: DateTime(2025, 5, 5),
    type: 'exam',
    description: 'JSS 2 mid-term examinations commence',
  ),
  _CalendarEvent(
    title: 'Second Term Fees Due',
    date: DateTime(2025, 5, 15),
    type: 'payment',
    description: 'Second term school fees payment deadline',
  ),
  _CalendarEvent(
    title: 'Inter-House Sports',
    date: DateTime(2025, 5, 24),
    type: 'event',
    description: 'Annual inter-house sports competition',
  ),
  _CalendarEvent(
    title: 'Second Term Begins',
    date: DateTime(2025, 5, 26),
    type: 'event',
    description: 'Resumption for second term',
  ),
  _CalendarEvent(
    title: 'Parents\' Day',
    date: DateTime(2025, 6, 14),
    type: 'event',
    description: 'Annual parents\' day and prize giving ceremony',
  ),
  _CalendarEvent(
    title: 'WAEC Mock Exams',
    date: DateTime(2025, 6, 23),
    type: 'exam',
    description: 'WAEC mock examinations for JSS 3 students',
  ),
];

// Monthly spending data for chart
final _monthlySpend = [
  (month: 'Aug', amount: 100000.0),
  (month: 'Sep', amount: 313500.0),
  (month: 'Oct', amount: 45000.0),
  (month: 'Nov', amount: 28000.0),
  (month: 'Dec', amount: 12000.0),
  (month: 'Jan', amount: 195000.0),
];

class AcademicCalendarScreen extends StatelessWidget {
  const AcademicCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = NumberFormat('#,###', 'en_NG');
    final dateFmt = DateFormat('d MMM yyyy');
    final maxSpend = _monthlySpend
        .map((m) => m.amount)
        .reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Academic Calendar'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Session pill
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B0764), AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        AppIcons.school,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '2024 / 2025 Session',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            DummyData.school.name,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(label: 'Term 1', color: AppColors.success),
                  ],
                ),
              ),
            ),

            // ── Spending chart ─────────────────────────────────────────
            const SectionHeader(title: 'Monthly Spending'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.cardLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Text(
                      'Total: ₦${fmt.format(_monthlySpend.fold(0.0, (s, m) => s + m.amount))}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 160,
                    child: BarChart(
                      BarChartData(
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => isDark
                                ? AppColors.cardDark2
                                : AppColors.surfaceLight,
                            getTooltipItem: (group, _, rod, __) {
                              final m = _monthlySpend[group.x];
                              return BarTooltipItem(
                                '₦${fmt.format(m.amount)}',
                                TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, _) {
                                final i = value.toInt();
                                if (i < 0 || i >= _monthlySpend.length) {
                                  return const SizedBox.shrink();
                                }
                                return Text(
                                  _monthlySpend[i].month,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.textSecDark
                                        : AppColors.textSecLight,
                                  ),
                                );
                              },
                              reservedSize: 24,
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxSpend / 4,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _monthlySpend
                            .asMap()
                            .entries
                            .map(
                              (e) => BarChartGroupData(
                                x: e.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: e.value.amount,
                                    width: 22,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.secondary,
                                      ],
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                    ),
                                    backDrawRodData: BackgroundBarChartRodData(
                                      show: true,
                                      toY: maxSpend,
                                      color: isDark
                                          ? AppColors.borderDark.withValues(
                                              alpha: 0.3,
                                            )
                                          : AppColors.borderLight,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Upcoming events ────────────────────────────────────────
            const SectionHeader(title: 'Upcoming Events', topPadding: 16),
            ...(_events.map(
              (event) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.cardLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: event.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: event.color.withValues(
                            alpha: isDark ? 0.18 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: event.color.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(event.icon, size: 20, color: event.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall?.copyWith(fontSize: 13),
                            ),
                            if (event.description != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                event.description!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            dateFmt.format(event.date),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: event.color,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          StatusPill(label: event.type, color: event.color),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
