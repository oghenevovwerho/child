import 'package:child/core/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/app_router.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/utils/app_models.dart';
import 'package:child/features/assignments/presentation/bloc/assignments_bloc.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AssignmentsBloc()..add(const AssignmentsLoaded()),
      child: const _AssignmentsView(),
    );
  }
}

class _AssignmentsView extends StatelessWidget {
  const _AssignmentsView();

  static const _filters = ['all', 'pending', 'submitted', 'graded', 'upcoming'];
  static const _filterLabels = [
    'All',
    'Pending',
    'Submitted',
    'Graded',
    'Upcoming',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      body: BlocBuilder<AssignmentsBloc, AssignmentsState>(
        builder: (context, state) {
          if (state is AssignmentsLoading) {
            return const LoadingView(comment: "loading assignments");
          }
          if (state is AssignmentsSuccess) {
            return Column(
              children: [
                // Filter tabs
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: _filters.length,
                    separatorBuilder: (context, _) => const SizedBox(width: 4),
                    itemBuilder: (context, i) {
                      final isActive = state.activeFilter == _filters[i];
                      return GestureDetector(
                        onTap: () => context.read<AssignmentsBloc>().add(
                          AssignmentFilterChanged(_filters[i]),
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            gradient: isActive
                                ? const LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.secondary,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isActive
                                ? null
                                : isDark
                                ? AppColors.cardDark
                                : AppColors.cardLight,
                            borderRadius: BorderRadius.circular(14),
                            border: isActive
                                ? null
                                : Border.all(
                                    color: isDark
                                        ? AppColors.borderDark
                                        : AppColors.borderLight,
                                  ),
                          ),
                          child: Center(
                            child: Text(
                              _filterLabels[i],
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: isActive
                                    ? Colors.white
                                    : (isDark
                                          ? AppColors.textSecDark
                                          : AppColors.textSecLight),
                                fontWeight: isActive
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Count badge
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Row(
                    children: [
                      Text(
                        '${state.filtered.length} assignments',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // List
                Expanded(
                  child: state.filtered.isEmpty
                      ? _buildEmpty(context)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          itemCount: state.filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final a = state.filtered[i];
                            return _AssignmentTile(
                              assignment: a,
                              isDark: isDark,
                              onTap: () => context.push(
                                '${AppRoutes.assignments}/${a.id}',
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            AppIcons.checkCircle,
            size: 52,
            color: AppColors.primaryLight,
          ),
          const SizedBox(height: 12),
          Text('Nothing here', style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _AssignmentTile extends StatelessWidget {
  final Assignment assignment;
  final bool isDark;
  final VoidCallback onTap;

  const _AssignmentTile({
    required this.assignment,
    required this.isDark,
    required this.onTap,
  });

  Color get _statusColor {
    switch (assignment.status) {
      case AssignmentStatus.graded:
        return AppColors.success;
      case AssignmentStatus.submitted:
        return AppColors.info;
      case AssignmentStatus.overdue:
        return AppColors.error;
      case AssignmentStatus.upcoming:
        return AppColors.secondary;
      default:
        return AppColors.amber;
    }
  }

  String get _statusLabel {
    final s = assignment.status.name;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = assignment.subjectColor;
    final due = DateFormat('MMM d').format(assignment.dueDate);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.withValues(alpha: 0.7), c],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                AppIcons.assignments,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          assignment.title,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _statusLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _statusColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    assignment.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          assignment.subjectName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        AppIcons.clockOut,
                        size: 11,
                        color: isDark
                            ? AppColors.textHintDark
                            : AppColors.textHintLight,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        due,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight,
                          fontSize: 11,
                        ),
                      ),
                      if (assignment.maxScore != null) ...[
                        const SizedBox(width: 8),
                        Icon(AppIcons.star, size: 11, color: AppColors.amber),
                        const SizedBox(width: 3),
                        Text(
                          '${assignment.maxScore!.toInt()} pts',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.amber,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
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
