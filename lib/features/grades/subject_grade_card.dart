import 'package:child/features/grades/grades_bloc.dart';
import 'package:child/features/grades/grades_controls.dart';
import 'package:child/features/grades/grades_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class SubjectGradeCard extends StatelessWidget {
  final SubjectGrade subject;
  final bool isExpanded;

  const SubjectGradeCard({
    super.key,
    required this.subject,
    required this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = subject.currentGrade / 100.0;
    final gradientColor = subject.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded
              ? gradientColor.withAlpha(100)
              : isDark
              ? Colors.white.withAlpha(18)
              : Colors.black.withAlpha(12),
          width: isExpanded ? 1 : 0.75,
        ),
        boxShadow: isExpanded
            ? [
                BoxShadow(
                  color: gradientColor.withAlpha(40),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 30 : 8),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        children: [
          _CardHeader(subject: subject, isExpanded: isExpanded, pct: pct),
          if (isExpanded) _ExpandedContent(subject: subject),
        ],
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  final SubjectGrade subject;
  final bool isExpanded;
  final double pct;

  const _CardHeader({
    required this.subject,
    required this.isExpanded,
    required this.pct,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () =>
          context.read<GradesBloc>().add(GradesSubjectSelected(subject.id)),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                // Icon container with gradient
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [subject.color, subject.color.withAlpha(178)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: subject.color.withAlpha(76),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(subject.icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),

                // Subject info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              subject.name,
                              style: Theme.of(context).textTheme.titleSmall!
                                  .copyWith(fontWeight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _TrendBadge(trend: subject.trend),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            subject.teacher,
                            style: Theme.of(context).textTheme.bodySmall!
                                .copyWith(
                                  color: isDark
                                      ? Colors.white.withAlpha(120)
                                      : Colors.black.withAlpha(120),
                                  fontSize: 11,
                                ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withAlpha(80)
                                  : Colors.black.withAlpha(80),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            subject.period,
                            style: Theme.of(context).textTheme.bodySmall!
                                .copyWith(
                                  color: isDark
                                      ? Colors.white.withAlpha(100)
                                      : Colors.black.withAlpha(100),
                                  fontSize: 11,
                                ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: subject.color.withAlpha(25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              subject.room,
                              style: TextStyle(
                                color: subject.color,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Grade display
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      subject.letter.display,
                      style: GoogleFonts.winkySans(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: subject.color,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '${subject.currentGrade.toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: isDark
                            ? Colors.white.withAlpha(150)
                            : Colors.black.withAlpha(150),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Progress bar + sparkline row
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 4.5,
                          backgroundColor: subject.color.withAlpha(50),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            subject.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _AssignmentTypeSummary(
                            subject: subject,
                            isExpanded: isExpanded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 72,
                  height: 28,
                  child: CustomPaint(
                    painter: SparklinePainter(
                      data: subject.weeklyProgress,
                      color: subject.color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  final TrendDirection trend;
  const _TrendBadge({required this.trend});

  @override
  Widget build(BuildContext context) {
    final isUp = trend == TrendDirection.up;
    final isFlat = trend == TrendDirection.flat;
    final color = isFlat
        ? const Color(0xFF0EA5E9)
        : isUp
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);
    final icon = isFlat
        ? Icons.trending_flat_rounded
        : isUp
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Icon(icon, color: color, size: 12),
    );
  }
}

class _AssignmentTypeSummary extends StatelessWidget {
  final SubjectGrade subject;
  final bool isExpanded;
  const _AssignmentTypeSummary({
    required this.subject,
    required this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final graded = subject.assignments.where((a) => a.isGraded).length;
    final total = subject.assignments.length;
    final pending = total - graded;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Text(
          '$graded/$total graded',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark
                ? Colors.white.withAlpha(120)
                : Colors.black.withAlpha(120),
          ),
        ),
        if (pending > 0) ...[
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withAlpha(25),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$pending Pending',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF59E0B),
              ),
            ),
          ),
        ],
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF50B51).withAlpha(25),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            isExpanded ? 'Tap to close' : 'Tap to open',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF50B51),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Expanded assignments content
// ─────────────────────────────────────────────

class _ExpandedContent extends StatelessWidget {
  final SubjectGrade subject;
  const _ExpandedContent({required this.subject});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Divider(
          height: 1,
          color: isDark
              ? Colors.white.withAlpha(18)
              : Colors.black.withAlpha(10),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              Text(
                'ASSIGNMENTS',
                style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: isDark
                      ? Colors.white.withAlpha(120)
                      : Colors.black.withAlpha(120),
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              const Spacer(),
              _WeightBreakdown(subject: subject),
            ],
          ),
        ),
        ...subject.assignments.map(
          (a) => _AssignmentRow(assignment: a, subjectColor: subject.color),
        ),
        const SizedBox(height: 10),
        _GradeProjection(subject: subject),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _WeightBreakdown extends StatelessWidget {
  final SubjectGrade subject;
  const _WeightBreakdown({required this.subject});

  @override
  Widget build(BuildContext context) {
    final types = subject.assignments.map((a) => a.type).toSet().toList();
    return Row(
      children: types.take(4).map((t) {
        return Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: t.color.withAlpha(20),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: t.color.withAlpha(50)),
            ),
            child: Text(
              t.label,
              style: TextStyle(
                color: t.color,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AssignmentRow extends StatelessWidget {
  final AssignmentGrade assignment;
  final Color subjectColor;
  const _AssignmentRow({required this.assignment, required this.subjectColor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = assignment.isGraded ? assignment.percentage : 0.0;
    final scoreColor = _scoreColor(pct);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 18,
            decoration: BoxDecoration(
              color: assignment.type.color.withAlpha(25),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: assignment.type.color.withAlpha(60)),
            ),
            child: Center(
              child: Text(
                assignment.type.label,
                style: TextStyle(
                  color: assignment.type.color,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.name,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Due ${_formatDate(assignment.dueDate)} · ${(assignment.weight * 100).toStringAsFixed(0)}% weight',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? Colors.white.withAlpha(100)
                        : Colors.black.withAlpha(100),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (assignment.isGraded) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${assignment.score.toStringAsFixed(0)}/${assignment.maxScore.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: scoreColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: scoreColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${pct.toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: scoreColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 32,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: pct / 100,
                  minHeight: 28,
                  backgroundColor: scoreColor.withAlpha(20),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    scoreColor.withAlpha(80),
                  ),
                ),
              ),
            ),
          ] else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withAlpha(20),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withAlpha(60),
                ),
              ),
              child: const Text(
                'Pending',
                style: TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _scoreColor(double pct) {
    if (pct >= 90) return const Color(0xFF10B981);
    if (pct >= 80) return const Color(0xFF4F46E5);
    if (pct >= 70) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  String _formatDate(DateTime d) => '${_monthAbbr(d.month)} ${d.day}';
  String _monthAbbr(int m) => const [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][m];
}

// ─────────────────────────────────────────────
// Grade projection banner
// ─────────────────────────────────────────────

class _GradeProjection extends StatelessWidget {
  final SubjectGrade subject;
  const _GradeProjection({required this.subject});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pending = subject.assignments.where((a) => !a.isGraded).toList();
    if (pending.isEmpty) return const SizedBox.shrink();
    final totalPendingWeight = pending.fold(0.0, (s, a) => s + a.weight);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: subject.color.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: subject.color.withAlpha(40)),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_graph_rounded, color: subject.color, size: 15),
            const SizedBox(width: 8),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? Colors.white.withAlpha(178)
                        : Colors.black.withAlpha(178),
                  ),
                  children: [
                    TextSpan(
                      text: '${pending.length} pending ',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: subject.color,
                      ),
                    ),
                    TextSpan(
                      text: 'assignment${pending.length > 1 ? 's' : ''} · ',
                    ),
                    TextSpan(
                      text:
                          '${(totalPendingWeight * 100).toStringAsFixed(0)}% ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: 'of final grade remaining'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Grid card variant
// ─────────────────────────────────────────────

class SubjectGradeGridCard extends StatelessWidget {
  final SubjectGrade subject;

  const SubjectGradeGridCard({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () =>
          context.read<GradesBloc>().add(GradesSubjectSelected(subject.id)),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(18)
                : Colors.black.withAlpha(12),
          ),
          boxShadow: [
            BoxShadow(
              color: subject.color.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top gradient band
            Container(
              height: 6,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [subject.color, subject.color.withAlpha(178)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              subject.color,
                              subject.color.withAlpha(178),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          subject.icon,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const Spacer(),
                      _TrendBadge(trend: subject.trend),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subject.name,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subject.teacher,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontSize: 10,
                      color: isDark
                          ? Colors.white.withAlpha(100)
                          : Colors.black.withAlpha(100),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        subject.letter.display,
                        style: GoogleFonts.winkySans(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: subject.color,
                          height: 1.0,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${subject.currentGrade.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: subject.color,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: subject.currentGrade / 100,
                      minHeight: 4,
                      backgroundColor: subject.color.withAlpha(30),
                      valueColor: AlwaysStoppedAnimation<Color>(subject.color),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 24,
                    child: CustomPaint(
                      painter: SparklinePainter(
                        data: subject.weeklyProgress,
                        color: subject.color,
                      ),
                      size: const Size(double.infinity, 24),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
