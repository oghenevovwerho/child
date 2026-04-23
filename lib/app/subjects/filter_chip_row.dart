import 'package:child/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FilterChipRow extends StatelessWidget {
  final List<String> filters;
  final String activeFilter;
  final bool isDark;
  final ValueChanged<String> onFilterSelected;

  const FilterChipRow({
    super.key,
    required this.filters,
    required this.activeFilter,
    required this.isDark,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: filters
            .map((filter) {
              final isActive = filter == activeFilter;
              return GestureDetector(
                onTap: () => onFilterSelected(filter),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.5,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: isActive
                        ? LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                          )
                        : null,
                    color: isActive
                        ? null
                        : isDark
                        ? AppColors.cardDark
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isActive
                          ? Colors.transparent
                          : isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.black.withValues(alpha: 0.10),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      filter,
                      style: GoogleFonts.winkySans(
                        fontSize: 12,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isActive
                            ? Colors.white
                            : isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                      ),
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
    // return SizedBox(
    //   height: 34,
    //   child: Row(
    //     scrollDirection: Axis.horizontal,
    //     padding: const EdgeInsets.symmetric(horizontal: 12),
    //     itemCount: filters.length,
    //     separatorBuilder: (context, _) => const SizedBox(width: 4),
    //     itemBuilder: (context, index) {
    //       final filter = filters[index];
    //       final isActive = filter == activeFilter;
    //       return GestureDetector(
    //         onTap: () => onFilterSelected(filter),
    //         child: Container(
    //           padding: const EdgeInsets.symmetric(horizontal: 8),
    //           decoration: BoxDecoration(
    //             gradient: isActive
    //                 ? LinearGradient(
    //                     colors: [AppColors.primary, AppColors.secondary],
    //                   )
    //                 : null,
    //             color: isActive
    //                 ? null
    //                 : isDark
    //                 ? AppColors.cardDark
    //                 : Colors.white,
    //             borderRadius: BorderRadius.circular(14),
    //             border: Border.all(
    //               color: isActive
    //                   ? Colors.transparent
    //                   : isDark
    //                   ? Colors.white.withValues(alpha: 0.12)
    //                   : Colors.black.withValues(alpha: 0.10),
    //               width: 1,
    //             ),
    //           ),
    //           child: Center(
    //             child: Text(
    //               filter,
    //               style: GoogleFonts.winkySans(
    //                 fontSize: 12,
    //                 fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
    //                 color: isActive
    //                     ? Colors.white
    //                     : isDark
    //                     ? AppColors.textSecDark
    //                     : AppColors.textSecLight,
    //               ),
    //             ),
    //           ),
    //         ),
    //       );
    //     },
    //   ),
    // );
  }
}
