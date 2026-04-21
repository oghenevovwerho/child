import 'dart:math' as math;
import 'package:child/features/grades/grades_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ─────────────────────────────────────────────
// Sort / Filter / View Bar
// ─────────────────────────────────────────────

class GradesControlBar extends StatelessWidget {
  const GradesControlBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GradesBloc, GradesState>(
      builder: (context, state) {
        return SizedBox(
          height: 35,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              // View toggle
              // Filter chips
              ...GradesFilterMode.values.map(
                (filterMode) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: filterMode.name.toLowerCase() == "all"
                      ? Row(
                          children: [
                            _FilterChip(
                              label: "All grades",
                              isActive: state.filterMode == filterMode,
                              onTap: () => context.read<GradesBloc>().add(
                                GradesFilterChanged(filterMode),
                              ),
                            ),
                            const SizedBox(width: 6),
                            _Divider(),
                          ],
                        )
                      : _FilterChip(
                          label: _filterLabel(filterMode),
                          isActive: state.filterMode == filterMode,
                          onTap: () => context.read<GradesBloc>().add(
                            GradesFilterChanged(filterMode),
                          ),
                        ),
                ),
              ),
              _Divider(),
              const SizedBox(width: 8),
              // Sort chips
              ...GradesSortMode.values.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _SortChip(
                    label: _sortLabel(s),
                    isActive: state.sortMode == s,
                    onTap: () =>
                        context.read<GradesBloc>().add(GradesSortChanged(s)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _filterLabel(GradesFilterMode f) {
    switch (f) {
      case GradesFilterMode.all:
        return 'All';
      case GradesFilterMode.aboveAverage:
        return 'Above Avg';
      case GradesFilterMode.needsAttention:
        return '⚠ Attention';
      case GradesFilterMode.noGrade:
        return 'Pending';
    }
  }

  String _sortLabel(GradesSortMode s) {
    switch (s) {
      case GradesSortMode.grade:
        return '↓ Grade';
      case GradesSortMode.name:
        return 'A–Z';
      case GradesSortMode.trend:
        return 'Trend';
      case GradesSortMode.period:
        return 'Period';
    }
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: 1,
      height: 24,
      child: VerticalDivider(
        color: isDark ? Colors.white.withAlpha(30) : Colors.black.withAlpha(20),
        thickness: 1,
        width: 1,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                )
              : null,
          color: isActive
              ? null
              : isDark
              ? Colors.white.withAlpha(10)
              : Colors.black.withAlpha(5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? Colors.transparent
                : isDark
                ? Colors.white.withAlpha(25)
                : Colors.black.withAlpha(15),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isActive
                  ? Colors.white
                  : isDark
                  ? Colors.white.withAlpha(178)
                  : Colors.black.withAlpha(178),
            ),
          ),
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF7C3AED).withAlpha(25)
              : isDark
              ? Colors.white.withAlpha(10)
              : Colors.black.withAlpha(5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? const Color(0xFF7C3AED).withAlpha(80)
                : isDark
                ? Colors.white.withAlpha(25)
                : Colors.black.withAlpha(15),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isActive
                  ? const Color(0xFF7C3AED)
                  : isDark
                  ? Colors.white.withAlpha(178)
                  : Colors.black.withAlpha(178),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Sparkline
// ─────────────────────────────────────────────

class SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool fill;

  const SparklinePainter({
    required this.data,
    required this.color,
    this.fill = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final minVal = data.reduce(math.min);
    final maxVal = data.reduce(math.max);
    final range = (maxVal - minVal).clamp(1.0, double.infinity);

    List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - ((data[i] - minVal) / range) * size.height;
      points.add(Offset(x, y));
    }

    if (fill) {
      final fillPath = Path();
      fillPath.moveTo(points.first.dx, size.height);
      for (final p in points) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath.lineTo(points.last.dx, size.height);
      fillPath.close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withAlpha(76), color.withAlpha(0)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..style = PaintingStyle.fill,
      );
    }

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final cp1 = Offset(
        (points[i - 1].dx + points[i].dx) / 2,
        points[i - 1].dy,
      );
      final cp2 = Offset((points[i - 1].dx + points[i].dx) / 2, points[i].dy);
      linePath.cubicTo(
        cp1.dx,
        cp1.dy,
        cp2.dx,
        cp2.dy,
        points[i].dx,
        points[i].dy,
      );
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // draw last dot
    canvas.drawCircle(points.last, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(SparklinePainter old) =>
      old.data != data || old.color != color;
}
