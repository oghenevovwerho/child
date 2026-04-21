import 'package:child/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GenericExpandableBar extends SliverAppBar {
  final bool scrolled;
  final BuildContext context;
  final List<Widget>? collapsedActions;
  final Widget collapsedTitle;
  final Widget expandedContent;

  const GenericExpandableBar({
    required this.context,
    required this.scrolled,
    this.collapsedActions,
    required this.expandedContent,
    required this.collapsedTitle,
    super.expandedHeight = 105,
    super.collapsedHeight = kToolbarHeight,
    super.key,
  });

  bool get dark => Theme.of(context).brightness == Brightness.dark;

  @override
  bool get pinned => true;

  @override
  bool get stretch => true;

  @override
  Color? get backgroundColor => dark ? AppColors.cardDark : Colors.white;

  @override
  double? get elevation => scrolled ? 4 : 0;

  @override
  Color? get surfaceTintColor => AppColors.primary;

  @override
  SystemUiOverlayStyle? get systemOverlayStyle =>
      dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  @override
  Widget? get flexibleSpace => FlexibleSpaceBar(
    stretchModes: const [
      StretchMode.zoomBackground,
      StretchMode.blurBackground,
    ],
    titlePadding: const EdgeInsets.only(left: 16, bottom: 12, right: 16),
    title: AnimatedOpacity(
      opacity: scrolled ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: collapsedTitle,
    ),
    background: _AppBarBackground(isDark: dark, child: expandedContent),
  );

  @override
  List<Widget>? get actions => collapsedActions;
}

class _AppBarBackground extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const _AppBarBackground({required this.isDark, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.cardDark, const Color(0xFF1A1A3E)]
              : [Colors.white, const Color(0xFFF0EEFF)],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            right: 40,
            top: 20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha: 0.10),
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 100, 0),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
