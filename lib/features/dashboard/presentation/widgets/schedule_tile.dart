import 'package:flutter/material.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_models.dart';
import 'package:child/core/utils/app_icons.dart';

class ScheduleTile extends StatelessWidget {
  final ClassSchedule schedule;
  const ScheduleTile({super.key, required this.schedule});

  String _fmt(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $p';
  }

  bool get _isCurrent {
    final now = TimeOfDay.now();
    final start = schedule.startTime.hour * 60 + schedule.startTime.minute;
    final end = schedule.endTime.hour * 60 + schedule.endTime.minute;
    final cur = now.hour * 60 + now.minute;
    return cur >= start && cur <= end;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final active = _isCurrent;
    final c = schedule.subjectColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: active
            ? c.withValues(alpha: isDark ? 0.18 : 0.07)
            : isDark
            ? AppColors.cardDark
            : AppColors.cardLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? c.withValues(alpha: 0.5)
              : isDark
              ? AppColors.borderDark
              : AppColors.borderLight,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Time column
          SizedBox(
            width: 58,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fmt(schedule.startTime),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: active
                        ? c
                        : (isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      width: 1.5,
                      height: 12,
                      color: c.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _fmt(schedule.endTime),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.textHintDark
                            : AppColors.textHintLight,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Left border
          Container(
            width: 3,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        schedule.subjectName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: active ? c : null,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (active) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'NOW',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 9,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      AppIcons.person,
                      size: 11,
                      color: isDark
                          ? AppColors.textHintDark
                          : AppColors.textHintLight,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      schedule.teacher,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      AppIcons.classroom,
                      size: 11,
                      color: isDark
                          ? AppColors.textHintDark
                          : AppColors.textHintLight,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      schedule.room,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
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
