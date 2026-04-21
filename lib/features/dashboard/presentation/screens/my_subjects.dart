import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// Model extensions & helpers
// ─────────────────────────────────────────────

enum SubjectStatus { onTrack, needsWork, dueToday, newTask }

extension SubjectStatusX on SubjectStatus {
  String get label {
    switch (this) {
      case SubjectStatus.onTrack:
        return 'On track';
      case SubjectStatus.needsWork:
        return 'Needs work';
      case SubjectStatus.dueToday:
        return 'Due today';
      case SubjectStatus.newTask:
        return 'New task';
    }
  }

  Color badgeBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (this) {
      case SubjectStatus.onTrack:
        return isDark
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.success.withValues(alpha: 0.08);
      case SubjectStatus.needsWork:
      case SubjectStatus.dueToday:
        return isDark
            ? AppColors.error.withValues(alpha: 0.15)
            : AppColors.error.withValues(alpha: 0.08);
      case SubjectStatus.newTask:
        return isDark
            ? AppColors.amber.withValues(alpha: 0.12)
            : AppColors.amber.withValues(alpha: 0.08);
    }
  }

  Color badgeForeground(BuildContext context) {
    switch (this) {
      case SubjectStatus.onTrack:
        return AppColors.success;
      case SubjectStatus.needsWork:
      case SubjectStatus.dueToday:
        return AppColors.error;
      case SubjectStatus.newTask:
        return AppColors.amber;
    }
  }
}

class SubjectItem {
  final String id;
  final String name;
  final String teacher;
  final String nextClass;
  final double progress; // 0.0 – 1.0
  final SubjectStatus status;
  final Color subjectColor;
  final IconData icon;

  const SubjectItem({
    required this.id,
    required this.name,
    required this.teacher,
    required this.nextClass,
    required this.progress,
    required this.status,
    required this.subjectColor,
    required this.icon,
  });
}

// ─────────────────────────────────────────────
// Dummy data
// ─────────────────────────────────────────────

final List<SubjectItem> kDummySubjects = [
  SubjectItem(
    id: '1',
    name: 'Mathematics',
    teacher: 'Mr. Adeyemi',
    nextClass: 'Today 2:00 PM',
    progress: 0.78,
    status: SubjectStatus.dueToday,
    subjectColor: AppColors.primary,
    icon: AppIcons.mathFilled,
  ),
  SubjectItem(
    id: '2',
    name: 'Science',
    teacher: 'Mrs. Okafor',
    nextClass: 'Thu 9:00 AM',
    progress: 0.92,
    status: SubjectStatus.onTrack,
    subjectColor: AppColors.success,
    icon: AppIcons.scienceFilled,
  ),
  SubjectItem(
    id: '3',
    name: 'English',
    teacher: 'Ms. Bello',
    nextClass: 'Fri 11:00 AM',
    progress: 0.45,
    status: SubjectStatus.needsWork,
    subjectColor: AppColors.rose,
    icon: AppIcons.englishFilled,
  ),
  SubjectItem(
    id: '4',
    name: 'History',
    teacher: 'Mr. Taiwo',
    nextClass: 'Wed 1:00 PM',
    progress: 0.61,
    status: SubjectStatus.onTrack,
    subjectColor: AppColors.amber,
    icon: AppIcons.historyFilled,
  ),
  SubjectItem(
    id: '5',
    name: 'Art',
    teacher: 'Ms. Eze',
    nextClass: 'Mon 3:00 PM',
    progress: 0.88,
    status: SubjectStatus.onTrack,
    subjectColor: AppColors.secondary,
    icon: AppIcons.artFilled,
  ),
  SubjectItem(
    id: '6',
    name: 'Phys. Ed.',
    teacher: 'Coach Tobore',
    nextClass: 'Tue 7:00 AM',
    progress: 0.55,
    status: SubjectStatus.newTask,
    subjectColor: AppColors.info,
    icon: FluentIcons.run_28_filled,
  ),
];

// ─────────────────────────────────────────────
// Main Card Widget
// ─────────────────────────────────────────────

class MySubjectsCard extends StatelessWidget {
  final List<SubjectItem> subjects;
  final VoidCallback? onSeeAll;
  final void Function(SubjectItem subject)? onSubjectTap;

  const MySubjectsCard({
    super.key,
    required this.subjects,
    this.onSeeAll,
    this.onSubjectTap,
  });

  double get _averageProgress {
    if (subjects.isEmpty) return 0;
    return subjects.map((s) => s.progress).reduce((a, b) => a + b) /
        subjects.length;
  }

  int get _onTrackCount =>
      subjects.where((s) => s.status == SubjectStatus.onTrack).length;

  int get _needsAttentionCount => subjects
      .where(
        (s) =>
            s.status == SubjectStatus.needsWork ||
            s.status == SubjectStatus.dueToday,
      )
      .length;

  SubjectItem? get _nextSubject {
    return subjects.firstWhere(
      (s) => s.status == SubjectStatus.dueToday,
      orElse: () => subjects.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              _HeroHeader(
                subjectCount: subjects.length,
                onTrackCount: _onTrackCount,
                needsAttentionCount: _needsAttentionCount,
                subjects: subjects,
              ),
              _SubjectsGrid(subjects: subjects, onTap: onSubjectTap),
              if (_nextSubject != null) _UpcomingStrip(subject: _nextSubject!),
              _CardFooter(
                onTrackCount: _onTrackCount,
                needsAttentionCount: _needsAttentionCount,
                averageProgress: _averageProgress,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Hero Header
// ─────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final int subjectCount;
  final int onTrackCount;
  final int needsAttentionCount;
  final List<SubjectItem> subjects;

  const _HeroHeader({
    required this.subjectCount,
    required this.onTrackCount,
    required this.needsAttentionCount,
    required this.subjects,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        gradient: LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFF9B2FB3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(bottom: -20, left: 60, child: _DecorCircle(size: 80)),
          Positioned(
            top: 10,
            right: 80,
            child: _DecorCircle(size: 50, opacity: 0.06),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Count block
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ENROLLED',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 11,
                                letterSpacing: 1.2,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$subjectCount',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Subjects this term',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.65),
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Status pills
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _StatusPill(
                        color: const Color(0xFF34D399),
                        label: '$onTrackCount on track',
                      ),
                      const SizedBox(height: 6),
                      _StatusPill(
                        color: const Color(0xFFF87171),
                        label: '$needsAttentionCount needs attention',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Progress strip
              Row(
                children: subjects.map((s) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: FractionallySizedBox(
                        widthFactor: s.progress,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _DecorCircle({required this.size, this.opacity = 0.1});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final Color color;
  final String label;

  const _StatusPill({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Subjects Grid (2-column)
// ─────────────────────────────────────────────

class _SubjectsGrid extends StatelessWidget {
  final List<SubjectItem> subjects;
  final void Function(SubjectItem)? onTap;

  const _SubjectsGrid({required this.subjects, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dividerColor = AppColors.secondary.withValues(alpha: 0.12);

    // We render rows of 2
    final rows = <Widget>[];
    for (int i = 0; i < subjects.length; i += 2) {
      final left = subjects[i];
      final right = i + 1 < subjects.length ? subjects[i + 1] : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SubjectTile(
                  subject: left,
                  onTap: onTap != null ? () => onTap!(left) : null,
                ),
              ),
              Container(width: 0.75, color: dividerColor),
              if (right != null)
                Expanded(
                  child: _SubjectTile(
                    subject: right,
                    onTap: onTap != null ? () => onTap!(right) : null,
                  ),
                )
              else
                const Expanded(child: SizedBox()),
            ],
          ),
        ),
      );

      if (i + 2 < subjects.length) {
        rows.add(Container(height: 0.75, color: dividerColor));
      }
    }

    return Column(children: rows);
  }
}

class _SubjectTile extends StatelessWidget {
  final SubjectItem subject;
  final VoidCallback? onTap;

  const _SubjectTile({required this.subject, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon + name row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          subject.subjectColor.withValues(alpha: 0.9),
                          subject.subjectColor.withValues(alpha: 0.35),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(subject.icon, size: 20, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subject.name,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          subject.teacher,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight(500),
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.4)
                                    : Colors.black.withValues(alpha: 0.4),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Progress bar
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: subject.progress,
                        minHeight: 3,
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.07),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          subject.subjectColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${(subject.progress * 100).round()}%',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.45)
                          : Colors.black.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Badge + next class
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatusBadge(status: subject.status),
                  Text(
                    subject.nextClass,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 9,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.35)
                          : Colors.black.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final SubjectStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: status.badgeBackground(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: status.badgeForeground(context).withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: status.badgeForeground(context),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Upcoming Class Strip
// ─────────────────────────────────────────────

class _UpcomingStrip extends StatelessWidget {
  final SubjectItem subject;

  const _UpcomingStrip({required this.subject});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(subject.icon, size: 22, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NEXT CLASS',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.8,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.4)
                          : Colors.black.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${subject.name} — Chapter 7',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFFD0CEFF)
                          : AppColors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              subject.nextClass,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Card Footer
// ─────────────────────────────────────────────

class _CardFooter extends StatelessWidget {
  final int onTrackCount;
  final int needsAttentionCount;
  final double averageProgress;

  const _CardFooter({
    required this.onTrackCount,
    required this.needsAttentionCount,
    required this.averageProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.secondary.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _FooterStat(
            color: AppColors.success,
            label: '$onTrackCount on track',
          ),
          _FooterStat(
            color: AppColors.error,
            label: '$needsAttentionCount needs attention',
          ),
          _FooterStat(
            color: AppColors.success,
            label: '${(averageProgress * 100).round()}% avg. progress',
          ),
        ],
      ),
    );
  }
}

class _FooterStat extends StatelessWidget {
  final Color color;
  final String label;

  const _FooterStat({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: isDark
                ? Colors.white.withValues(alpha: 0.45)
                : Colors.black.withValues(alpha: 0.45),
          ),
        ),
      ],
    );
  }
}
