import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SubjectsSearchBar extends StatefulWidget {
  final String query;
  final bool isDark;
  final ValueChanged<String> onChanged;

  const SubjectsSearchBar({
    super.key,
    required this.query,
    required this.isDark,
    required this.onChanged,
  });

  @override
  State<SubjectsSearchBar> createState() => _SubjectsSearchBarState();
}

class _SubjectsSearchBarState extends State<SubjectsSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: GoogleFonts.winkySans(
          fontSize: 16,
          color: widget.isDark ? Colors.white : AppColors.bgDark,
        ),
        decoration: InputDecoration(
          hintText: 'Search subjects, topics...',
          hintStyle: GoogleFonts.winkySans(
            fontSize: 16,
            color: widget.isDark
                ? AppColors.textSecDark
                : AppColors.textSecLight,
          ),
          prefixIcon: Icon(AppIcons.search, size: 22, color: AppColors.primary),
          suffixIcon: _controller.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                  child: Icon(
                    AppIcons.close,
                    size: 20,
                    color: widget.isDark
                        ? AppColors.textSecDark
                        : AppColors.textSecLight,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}
