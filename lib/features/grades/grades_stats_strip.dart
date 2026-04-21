import 'package:child/features/grades/grades_bloc.dart';
import 'package:child/features/grades/grades_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GradesStatsStrip extends StatelessWidget {
  const GradesStatsStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GradesBloc, GradesState>(
      builder: (context, state) {
        final subjects = state.subjects;
        if (subjects.isEmpty) return const SizedBox.shrink();

        final avg =
            subjects.map((s) => s.currentGrade).reduce((a, b) => a + b) /
            subjects.length;
        final best = subjects.reduce(
          (a, b) => a.currentGrade > b.currentGrade ? a : b,
        );
        final worst = subjects.reduce(
          (a, b) => a.currentGrade < b.currentGrade ? a : b,
        );
        final improving = subjects
            .where((s) => s.trend == TrendDirection.up)
            .length;

        return SizedBox(
          height: 55,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              _StatCard(
                label: 'Class Avg',
                value: '${avg.toStringAsFixed(1)}%',
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFF4F46E5),
                subtitle: "Excellent",
              ),
              const SizedBox(width: 4),
              _StatCard(
                label: 'Best',
                value: best.name.split(' ').first,
                subtitle: '${best.currentGrade.toStringAsFixed(0)}%',
                icon: best.icon,
                color: best.color,
              ),
              const SizedBox(width: 4),
              _StatCard(
                label: 'Needs Work',
                value: worst.name.split(' ').first,
                subtitle: '${worst.currentGrade.toStringAsFixed(0)}%',
                icon: worst.icon,
                color: worst.color,
              ),
              const SizedBox(width: 4),
              _StatCard(
                label: 'Improving',
                value: '$improving/${subjects.length}',
                icon: Icons.trending_up_rounded,
                color: const Color(0xFF10B981),
                subtitle:
                    '${((improving / subjects.length) * 100).toStringAsFixed(0)}%',
              ),
              const SizedBox(width: 4),
              _StatCard(
                label: 'Credits',
                value: subjects.fold(0, (s, e) => s + e.creditHours).toString(),
                icon: Icons.school_rounded,
                color: const Color(0xFF0EA5E9),
                subtitle: 'Credit hours',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 106,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 30 : 15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withAlpha(40),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 15),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: isDark
                        ? Colors.white.withAlpha(120)
                        : Colors.black.withAlpha(120),
                    fontSize: 9,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 9,
                      color: isDark
                          ? Colors.white.withAlpha(100)
                          : Colors.black.withAlpha(100),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
