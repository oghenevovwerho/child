import 'dart:math' as math;

import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/widgets/loading.dart';
import 'package:child/features/grades/grades_bloc.dart';
import 'package:child/features/grades/grades_controls.dart';
import 'package:child/features/grades/grades_models.dart';
import 'package:child/features/grades/grades_stats_strip.dart';
import 'package:child/features/grades/subject_grade_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/widgets/generic_bar.dart';

// ─────────────────────────────────────────────
// Screen root
// ─────────────────────────────────────────────

class StudentGradesScreen extends StatelessWidget {
  const StudentGradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GradesBloc()..add(const GradesLoadRequested()),
      child: const _GradesScreenBody(),
    );
  }
}

class _GradesScreenBody extends StatefulWidget {
  const _GradesScreenBody();

  @override
  State<_GradesScreenBody> createState() => _GradesScreenBodyState();
}

class _GradesScreenBodyState extends State<_GradesScreenBody> {
  late final ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()
      ..addListener(() {
        final scrolled = _scrollController.offset > 20;
        if (scrolled != _isScrolled) {
          setState(() => _isScrolled = scrolled);
        }
      });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0C0C1A)
          : const Color(0xFFF5F5FF),
      body: BlocBuilder<GradesBloc, GradesState>(
        builder: (context, state) {
          if (state.status == GradesStatus.loading ||
              state.status == GradesStatus.initial) {
            return LoadingView(comment: 'loading grades...');
          }
          return CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Flexible sliver app bar ──
              GenericExpandableBar(
                scrolled: _isScrolled,
                context: context,
                expandedContent: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        'Grade 5 • Term 2',
                        style: GoogleFonts.winkySans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'My Grades',
                      style: GoogleFonts.winkySans(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.bgDark,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Keep up the great work! 🌟',
                      style: GoogleFonts.winkySans(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                      ),
                    ),
                  ],
                ),
                collapsedTitle: Text(
                  'My Grades',
                  style: GoogleFonts.winkySans(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.bgDark,
                  ),
                ),
              ),

              // _GradesFlexibleAppBar(summary: state.summary),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(
                    height: 165,
                    child: _GradesFlexibleSpace(
                      summary: state.summary,
                      isDark: isDark,
                    ),
                  ),
                ),
              ),

              if (state.status == GradesStatus.success) ...[
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                const SliverToBoxAdapter(child: GradesStatsStrip()),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                const SliverToBoxAdapter(child: GradesControlBar()),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                _SubjectListSliver(state: state),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GradesFlexibleSpace extends StatelessWidget {
  final GradeSummary? summary;
  final bool isDark;

  const _GradesFlexibleSpace({required this.summary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Gradient background (visible when expanded) ──
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF0C0C1A), Color(0xFFF5F5FF)]
                  : const [
                      Color(0xFF2D1B8E),
                      Color(0xFF4F46E5),
                      Color(0xFF7C3AED),
                    ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),

        // ── Decorative circles (only visible when expanded) ──
        ...[
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(20),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: 10,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(30),
              ),
            ),
          ),
        ],

        // ── Expanded hero content ──
        if (summary != null)
          Positioned(
            left: 16,
            right: 16,
            // Anchor to bottom of flexible space so it scrolls away naturally
            bottom: 18,
            child: _ExpandedHeroContent(summary: summary!),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Expanded hero: GPA + mini stats
// ─────────────────────────────────────────────

class _ExpandedHeroContent extends StatelessWidget {
  final GradeSummary summary;

  //final double t; // 1 = fully expanded, 0 = collapsed

  const _ExpandedHeroContent({required this.summary});

  @override
  Widget build(BuildContext context) {
    final delta = summary.gpa - summary.previousGpa;
    final isUp = delta >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── GPA number row ──
        Row(
          crossAxisAlignment: .center,
          children: [
            Text(
              summary.gpa.toStringAsFixed(2),
              style: GoogleFonts.winkySans(
                fontSize: 72,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: .center,
              children: [
                // Delta chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (isUp
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444))
                            .withAlpha(45),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color:
                          (isUp
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444))
                              .withAlpha(90),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isUp
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        color: isUp
                            ? const Color(0xFF34D399)
                            : const Color(0xFFF87171),
                        size: 12,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${isUp ? '+' : ''}${delta.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: isUp
                              ? const Color(0xFF34D399)
                              : const Color(0xFFF87171),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'out of 4.00',
                  style: TextStyle(
                    color: Colors.white.withAlpha(140),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Radial gauge
            _GpaRadialGauge(gpa: summary.gpa),
          ],
        ),
        const SizedBox(height: 12),

        // ── Bottom chips row ──
        Row(
          children: [
            _HeroChip(
              icon: Icons.school_rounded,
              label: '${summary.totalCredits} Credits',
            ),
            const SizedBox(width: 8),
            _HeroChip(
              icon: Icons.emoji_events_rounded,
              label: 'Rank #${summary.rank}/${summary.totalStudents}',
            ),
            const Spacer(),
            // Grade distribution mini bubbles
            Row(
              children: summary.gradeDistribution.entries
                  .where((e) => e.value > 0)
                  .map((e) => _GradeBubble(letter: e.key))
                  .toList(),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Small reusable widgets inside the hero
// ─────────────────────────────────────────────

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white.withAlpha(190), size: 16),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withAlpha(220),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeBubble extends StatelessWidget {
  final GradeLetter letter;

  const _GradeBubble({required this.letter});

  static const _colors = {
    GradeLetter.aPlusPlus: Color(0xFF10B981),
    GradeLetter.aPlus: Color(0xFF34D399),
    GradeLetter.a: Color(0xFF34D399),
    GradeLetter.aMinus: Color(0xFF6EE7B7),
    GradeLetter.bPlus: Color(0xFFA78BFA),
    GradeLetter.b: Color(0xFFC4B5FD),
    GradeLetter.bMinus: Color(0xFFDDD6FE),
    GradeLetter.cPlus: Color(0xFFFBBF24),
    GradeLetter.c: Color(0xFFFCD34D),
    GradeLetter.d: Color(0xFFF97316),
    GradeLetter.f: Color(0xFFEF4444),
  };

  @override
  Widget build(BuildContext context) {
    final c = _colors[letter] ?? Colors.white;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.withAlpha(45),
          border: Border.all(color: c, width: 1.5),
        ),
        child: Center(
          child: Text(
            letter.display,
            style: TextStyle(
              color: c,
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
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
      width: 80,
      height: 80,
      child: CustomPaint(
        painter: _RadialGaugePainter(value: gpa / 4.0),
        child: Center(
          child: Text(
            '${((gpa / 4.0) * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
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
    final radius = size.width / 2 - 5;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2,
      false,
      Paint()
        ..color = Colors.white.withAlpha(35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..shader = SweepGradient(
          colors: const [Color(0xFF34D399), Color(0xFFA78BFA)],
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RadialGaugePainter old) => old.value != value;
}

// ─────────────────────────────────────────────
// List / Grid slivers
// ─────────────────────────────────────────────

class _SubjectListSliver extends StatelessWidget {
  final GradesState state;

  const _SubjectListSliver({required this.state});

  @override
  Widget build(BuildContext context) {
    final subjects = state.filteredSubjects;
    if (subjects.isEmpty) {
      return SliverToBoxAdapter(child: _EmptyState());
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, i) {
        final subject = subjects[i];
        return SubjectGradeCard(
          key: ValueKey(subject.id),
          subject: subject,
          isExpanded: state.selectedSubjectId == subject.id,
        );
      }, childCount: subjects.length),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.all(32),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(18)
              : Colors.black.withAlpha(12),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5).withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.filter_list_rounded,
              color: Color(0xFF4F46E5),
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No subjects match',
            style: Theme.of(
              context,
            ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting your filters',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: isDark
                  ? Colors.white.withAlpha(120)
                  : Colors.black.withAlpha(120),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Loading shimmer
// ─────────────────────────────────────────────

class _LoadingShimmer extends StatefulWidget {
  const _LoadingShimmer();

  @override
  State<_LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<_LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _shimmer = Tween<double>(
      begin: -1.5,
      end: 1.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, _) {
        final baseColor = isDark
            ? const Color(0xFF1A1A2E)
            : const Color(0xFFE8E8F0);
        final highlightColor = isDark
            ? const Color(0xFF252540)
            : const Color(0xFFF0F0FF);
        return ListView(
          padding: const EdgeInsets.all(16),
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Hero card placeholder
            _ShimmerBox(
              height: 160,
              radius: 20,
              shimmer: _shimmer.value,
              base: baseColor,
              highlight: highlightColor,
            ),
            const SizedBox(height: 16),
            // Stats strip placeholders
            Row(
              children: List.generate(
                3,
                (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
                    child: _ShimmerBox(
                      height: 60,
                      radius: 14,
                      shimmer: _shimmer.value,
                      base: baseColor,
                      highlight: highlightColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Subject card placeholders
            ...List.generate(
              4,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ShimmerBox(
                  height: 88,
                  radius: 16,
                  shimmer: _shimmer.value,
                  base: baseColor,
                  highlight: highlightColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double height;
  final double radius;
  final double shimmer;
  final Color base;
  final Color highlight;

  const _ShimmerBox({
    required this.height,
    required this.radius,
    required this.shimmer,
    required this.base,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(shimmer - 1, 0),
          end: Alignment(shimmer + 1, 0),
          colors: [base, highlight, base],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}
