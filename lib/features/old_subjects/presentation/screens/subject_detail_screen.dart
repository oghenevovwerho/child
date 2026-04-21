import 'package:flutter/material.dart';

import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_models.dart';

class SubjectDetailScreen extends StatelessWidget {
  final String subjectId;

  const SubjectDetailScreen({super.key, required this.subjectId});

  @override
  Widget build(BuildContext context) {
    final subject = DummyData.subjects.firstWhere(
      (s) => s.id == subjectId,
      orElse: () => DummyData.subjects.first,
    );
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final subjectGrades = DummyData.grades
        .where((g) => g.subjectId == subjectId)
        .toList();
    final subjectAssignments = DummyData.assignments
        .where((a) => a.subjectId == subjectId)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      subject.color,
                      subject.color.withValues(alpha: 0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            subject.icon,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                subject.name,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                subject.teacher,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            foregroundColor: Colors.white,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats row
                  Row(
                    children: [
                      _StatBox(
                        label: 'Grade',
                        value: subject.letterGrade,
                        sub: '${subject.currentGrade.toStringAsFixed(1)}%',
                        color: subject.color,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      _StatBox(
                        label: 'Attendance',
                        value:
                            '${(subject.attendanceRate * 100).toStringAsFixed(0)}%',
                        sub:
                            '${subject.attendedClasses}/${subject.totalClasses}',
                        color: AppColors.accent,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      _StatBox(
                        label: 'Room',
                        value: subject.room.split(' ').last,
                        sub: subject.room.split(' ').first,
                        color: AppColors.amber,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Grade progress
                  _SectionTitle(title: 'Grade Progress'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.cardLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: subject.color.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Current Average',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '${subject.currentGrade.toStringAsFixed(1)}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: subject.color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: subject.currentGrade / 100,
                            backgroundColor: subject.color.withValues(
                              alpha: 0.12,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              subject.color,
                            ),
                            minHeight: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Topics
                  _SectionTitle(title: 'Topics Covered'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: subject.topics
                        .map(
                          (t) => Chip(
                            label: Text(t),
                            backgroundColor: subject.color.withValues(
                              alpha: 0.1,
                            ),
                            side: BorderSide(
                              color: subject.color.withValues(alpha: 0.3),
                            ),
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: subject.color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),

                  // Recent grades
                  if (subjectGrades.isNotEmpty) ...[
                    _SectionTitle(title: 'Recent Grades'),
                    const SizedBox(height: 12),
                    ...subjectGrades.map(
                      (g) => _GradeRow(grade: g, isDark: isDark),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Assignments
                  if (subjectAssignments.isNotEmpty) ...[
                    _SectionTitle(title: 'Assignments'),
                    const SizedBox(height: 12),
                    ...subjectAssignments.map(
                      (a) => _AssignmentRow(assignment: a, isDark: isDark),
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  final bool isDark;

  const _StatBox({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              sub,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.headlineSmall);
  }
}

class _GradeRow extends StatelessWidget {
  final GradeEntry grade;
  final bool isDark;

  const _GradeRow({required this.grade, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = grade.percentage;
    final gradeColor = pct >= 85
        ? AppColors.primary
        : pct >= 70
        ? AppColors.amber
        : AppColors.rose;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2A3A2A) : const Color(0xFFE8F5E9),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: gradeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                grade.letterGrade,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: gradeColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(grade.title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  grade.type.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${grade.score.toInt()}/${grade.maxScore.toInt()}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: gradeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignmentRow extends StatelessWidget {
  final Assignment assignment;
  final bool isDark;

  const _AssignmentRow({required this.assignment, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = assignment.status == AssignmentStatus.graded
        ? AppColors.primary
        : assignment.status == AssignmentStatus.submitted
        ? AppColors.accent
        : assignment.status == AssignmentStatus.overdue
        ? AppColors.rose
        : AppColors.amber;
    final statusLabel =
        assignment.status.name[0].toUpperCase() +
        assignment.status.name.substring(1);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF2A3A2A) : const Color(0xFFE8F5E9),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(assignment.title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  assignment.maxScore != null
                      ? 'Max: ${assignment.maxScore!.toInt()} pts'
                      : '',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
