import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/features/subjects/app_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AnimatedSubjectListTile extends StatefulWidget {
  final SubjectModel subject;
  final int index;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const AnimatedSubjectListTile({
    super.key,
    required this.subject,
    required this.index,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  State<AnimatedSubjectListTile> createState() =>
      _AnimatedSubjectListTileState();
}

class _AnimatedSubjectListTileState extends State<AnimatedSubjectListTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(-0.08, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.index * 45), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () => HapticFeedback.lightImpact(),
          child: AnimatedScale(
            scale: _pressed ? 0.98 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: _SubjectListTile(
              subject: widget.subject,
              isFavorite: widget.isFavorite,
              onFavoriteTap: widget.onFavoriteTap,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubjectListTile extends StatelessWidget {
  final SubjectModel subject;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const _SubjectListTile({
    required this.subject,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final diff = subject.nextLessonTime.difference(now);
    final timeLabel = _formatTimeDiff(diff);

    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: subject.primaryColor.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: subject.primaryColor.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left gradient stripe
          Container(
            width: 8,
            height: 106,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [subject.primaryColor, subject.secondaryColor],
              ),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(10),
              ),
            ),
          ),

          // Emoji icon box
          Padding(
            padding: const EdgeInsets.all(10),
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    subject.primaryColor,
                    subject.secondaryColor.withValues(alpha: 0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: subject.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  subject.emoji,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
          ),

          // Main content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: .center,
                children: [
                  // Name + badges row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subject.name,
                          style: GoogleFonts.winkySans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.bgDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (subject.assignmentsDue > 0)
                        Container(
                          margin: const EdgeInsets.only(right: 6, top: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${subject.assignmentsDue}',
                            style: GoogleFonts.winkySans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.amber.shade700,
                            ),
                          ),
                        ),
                      GestureDetector(
                        onTap: onFavoriteTap,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Icon(
                            isFavorite
                                ? AppIcons.starFilled
                                : AppIcons.starFilled,
                            size: 18,
                            color: isFavorite
                                ? Colors.amber
                                : isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Teacher + next lesson row
                  Row(
                    children: [
                      Icon(
                        AppIcons.personOut,
                        size: 11,
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        subject.teacher,
                        style: GoogleFonts.winkySans(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        AppIcons.schedule,
                        size: 11,
                        color: subject.primaryColor.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        timeLabel,
                        style: GoogleFonts.winkySans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: subject.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),

                  // Progress bar + lesson name
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  subject.nextLesson,
                                  style: GoogleFonts.winkySans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: isDark
                                        ? AppColors.textSecDark
                                        : AppColors.textSecLight,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${(subject.progressPercent * 100).toInt()}%',
                                  style: GoogleFonts.winkySans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: subject.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: subject.progressPercent,
                                minHeight: 5,
                                backgroundColor: subject.primaryColor
                                    .withValues(alpha: 0.12),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  subject.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),

                  // Tags row
                  Row(
                    children: [
                      _InlineBadge(
                        icon: AppIcons.streak,
                        color: const Color(0xFFFF6B35),
                        label: '${subject.streakDays}d streak',
                      ),
                      const SizedBox(width: 6),
                      _InlineBadge(
                        icon: AppIcons.bolt,
                        color: Colors.amber,
                        label: '${_fmtXP(subject.xp)} XP',
                      ),
                      const SizedBox(width: 6),
                      _InlineBadge(
                        icon: AppIcons.chart,
                        color: subject.primaryColor,
                        label:
                            '${subject.completedLessons}/${subject.totalLessons}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeDiff(Duration diff) {
    if (diff.isNegative) return 'Now';
    if (diff.inMinutes < 60) return 'In ${diff.inMinutes}m';
    if (diff.inHours < 24) return 'In ${diff.inHours}h';
    return 'In ${diff.inDays}d';
  }

  String _fmtXP(int xp) {
    if (xp >= 1000) return '${(xp / 1000).toStringAsFixed(1)}k';
    return xp.toString();
  }
}

class _InlineBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _InlineBadge({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: color),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.winkySans(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
