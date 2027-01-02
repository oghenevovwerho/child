import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/app_icons.dart';
import 'package:child/app/subjects/app_models.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SubjectsStatsBanner extends StatelessWidget {
  final List<SubjectModel> subjects;

  const SubjectsStatsBanner({super.key, required this.subjects});

  @override
  Widget build(BuildContext context) {
    final totalXP = subjects.fold<int>(0, (sum, s) => sum + s.xp);
    final avgGrade =
        subjects.fold<double>(0, (sum, s) => sum + s.grade) / subjects.length;
    final totalDue = subjects.fold<int>(0, (sum, s) => sum + s.assignmentsDue);
    final maxStreak = subjects.fold<int>(
      0,
      (max, s) => s.streakDays > max ? s.streakDays : max,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Text(
                '2nd Term',
                style: GoogleFonts.winkySans(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(AppIcons.bolt, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatXP(totalXP)} XP',
                      style: GoogleFonts.winkySans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Stats row
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              _StatItem(
                icon: AppIcons.starFilled,
                iconColor: Colors.amber,
                value: '${avgGrade.toStringAsFixed(1)}%',
                label: 'Avg Grade',
              ),
              _VerticalDivider(),
              _StatItem(
                icon: AppIcons.streak,
                iconColor: const Color(0xFFFF6B35),
                value: '${maxStreak}d',
                label: 'Best Streak',
              ),
              _VerticalDivider(),
              _StatItem(
                icon: AppIcons.assignmentFilled,
                iconColor: totalDue > 0
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFF34D399),
                value: '$totalDue',
                label: 'Due Today',
              ),
              _VerticalDivider(),
              _StatItem(
                icon: AppIcons.bookOpenFilled,
                iconColor: Colors.white,
                value: '${subjects.length}',
                label: 'Subjects',
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          if(subjects.isNotEmpty)
          _OverallProgressBar(subjects: subjects),
        ],
      ),
    );
  }

  String _formatXP(int xp) {
    if (xp >= 1000) return '${(xp / 1000).toStringAsFixed(1)}k';
    return xp.toString();
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: .center,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 2),
            Text(
              value,
              style: GoogleFonts.winkySans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: GoogleFonts.winkySans(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white.withValues(alpha: 0.25),
    );
  }
}

class _OverallProgressBar extends StatelessWidget {
  final List<SubjectModel> subjects;

  const _OverallProgressBar({required this.subjects});

  @override
  Widget build(BuildContext context) {
    final overall =
        subjects.fold<double>(0, (sum, s) => sum + s.progressPercent) /
        subjects.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Overall Progress',
              style: GoogleFonts.winkySans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            Text(
              '${(overall * 100).toInt()}%',
              style: GoogleFonts.winkySans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: overall,
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ],
    );
  }
}
