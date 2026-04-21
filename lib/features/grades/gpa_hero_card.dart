import 'dart:math' as math;
import 'package:child/features/grades/grades_bloc.dart';
import 'package:child/features/grades/grades_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class GpaHeroCard extends StatelessWidget {
  const GpaHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GradesBloc, GradesState>(
      builder: (context, state) {
        final summary = state.summary;
        if (summary == null) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFAB47BC)],
              stops: [0.0, 0.55, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4F46E5).withAlpha(76),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // decorative circles
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(15),
                    ),
                  ),
                ),
                Positioned(
                  right: 30,
                  bottom: -20,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(10),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SPRING 2025 GPA',
                                  style: Theme.of(context).textTheme.labelSmall!
                                      .copyWith(
                                        color: Colors.white.withAlpha(178),
                                        letterSpacing: 1.4,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      summary.gpa.toStringAsFixed(2),
                                      style: GoogleFonts.winkySans(
                                        fontSize: 48,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        height: 1.0,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: _GpaDelta(
                                        current: summary.gpa,
                                        previous: summary.previousGpa,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'out of 4.00',
                                  style: Theme.of(context).textTheme.bodySmall!
                                      .copyWith(
                                        color: Colors.white.withAlpha(153),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          _GpaRadialGauge(gpa: summary.gpa),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(height: 1, color: Colors.white.withAlpha(38)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _StatChip(
                            icon: Icons.school_rounded,
                            label: '${summary.totalCredits} Credits',
                          ),
                          const SizedBox(width: 8),
                          _StatChip(
                            icon: Icons.emoji_events_rounded,
                            label:
                                'Rank #${summary.rank}/${summary.totalStudents}',
                          ),
                          const Spacer(),
                          _GradeDistributionMini(
                            distribution: summary.gradeDistribution,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GpaDelta extends StatelessWidget {
  final double current;
  final double previous;
  const _GpaDelta({required this.current, required this.previous});

  @override
  Widget build(BuildContext context) {
    final delta = current - previous;
    final isUp = delta >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isUp
            ? const Color(0xFF10B981).withAlpha(51)
            : const Color(0xFFEF4444).withAlpha(51),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUp
              ? const Color(0xFF10B981).withAlpha(100)
              : const Color(0xFFEF4444).withAlpha(100),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            color: isUp ? const Color(0xFF34D399) : const Color(0xFFF87171),
            size: 12,
          ),
          const SizedBox(width: 2),
          Text(
            '${isUp ? '+' : ''}${delta.toStringAsFixed(2)}',
            style: TextStyle(
              color: isUp ? const Color(0xFF34D399) : const Color(0xFFF87171),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GpaRadialGauge extends StatelessWidget {
  final double gpa;
  const _GpaRadialGauge({required this.gpa});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: CustomPaint(
        painter: _RadialGaugePainter(value: gpa / 4.0),
        child: Center(
          child: Text(
            '${((gpa / 4.0) * 100).toStringAsFixed(0)}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  final double value;
  const _RadialGaugePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final bgPaint = Paint()
      ..color = Colors.white.withAlpha(38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final fgPaint = Paint()
      ..shader = const SweepGradient(
        colors: [Color(0xFF34D399), Color(0xFFA78BFA)],
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi,
      false,
      bgPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(_RadialGaugePainter old) => old.value != value;
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white.withAlpha(204), size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withAlpha(230),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeDistributionMini extends StatelessWidget {
  final Map<GradeLetter, int> distribution;
  const _GradeDistributionMini({required this.distribution});

  @override
  Widget build(BuildContext context) {
    final colors = {
      GradeLetter.aPlus: const Color(0xFF34D399),
      GradeLetter.a: const Color(0xFF34D399),
      GradeLetter.aMinus: const Color(0xFF6EE7B7),
      GradeLetter.bPlus: const Color(0xFFA78BFA),
      GradeLetter.b: const Color(0xFFC4B5FD),
      GradeLetter.bMinus: const Color(0xFFDDD6FE),
      GradeLetter.cPlus: const Color(0xFFFBBF24),
      GradeLetter.c: const Color(0xFFFCD34D),
      GradeLetter.d: const Color(0xFFF97316),
      GradeLetter.f: const Color(0xFFEF4444),
      GradeLetter.aPlusPlus: const Color(0xFF10B981),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: distribution.entries.where((e) => e.value > 0).map((e) {
        return Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: (colors[e.key] ?? Colors.white).withAlpha(51),
              shape: BoxShape.circle,
              border: Border.all(
                color: colors[e.key] ?? Colors.white,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Text(
                e.key.display,
                style: TextStyle(
                  color: colors[e.key] ?? Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
