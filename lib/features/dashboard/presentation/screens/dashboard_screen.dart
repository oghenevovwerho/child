import 'package:child/app_router.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/utils/app_models.dart';
import 'package:child/core/widgets/skeletons.dart';
import 'package:child/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:child/features/dashboard/presentation/widgets/assignment_card.dart';
import 'package:child/features/dashboard/presentation/widgets/greeting_header.dart';
import 'package:child/features/dashboard/presentation/widgets/schedule_tile.dart';
import 'package:child/features/dashboard/presentation/widgets/stat_card.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardBloc()..add(const DashboardLoaded()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        return Scaffold(
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<DashboardBloc>().add(const DashboardRefreshed());
              await Future<void>.delayed(const Duration(milliseconds: 3000));
            },
            child: CustomScrollView(
              slivers: [
                _buildAppBar(context, state),
                if (state is DashboardLoading)
                  const SliverFillRemaining(child: DashboardSkeleton())
                else if (state is DashboardSuccess)
                  _buildBody(context, state)
                else
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, DashboardState state) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SliverAppBar(
      pinned: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      leadingWidth: 150,
      leading: Row(
        children: [
          const Icon(
            FluentIcons.class_24_filled,
            color: AppColors.primary,
            size: 47.5,
          ),
          Column(
            mainAxisAlignment: .center,
            crossAxisAlignment: .start,
            children: [
              Text(
                "Child's",
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.5,
                  height: 1,
                ),
              ),
              Text(
                'School Companion',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.primary.withValues(alpha: 0.6),
                  letterSpacing: 0.5,
                  fontWeight: FontWeight(600),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(AppIcons.notificationsOut),
              onPressed: () => context.push(AppRoutes.notifications),
            ),
            if (state is DashboardSuccess && state.unreadNotifications > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? AppColors.surfaceDark
                          : AppColors.surfaceLight,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${state.unreadNotifications}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildBody(BuildContext context, DashboardSuccess state) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          GreetingHeader(student: state.student),
          const SizedBox(height: 14),
          _buildStatsRow(context, state),
          const SizedBox(height: 18),
          _buildSectionHeader(
            context,
            title: "Today's Classes",
            icon: AppIcons.scheduleOut,
            count: state.todaySchedule.length,
            onTap: () => context.go(AppRoutes.schedule),
          ),
          const SizedBox(height: 8),
          if (state.todaySchedule.isEmpty)
            _buildEmptyCard(
              context,
              icon: AppIcons.sparkle,
              message: 'No classes today — enjoy your day!',
            )
          else
            ...state.todaySchedule.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ScheduleTile(schedule: s),
              ),
            ),
          const SizedBox(height: 18),
          _buildSectionHeader(
            context,
            title: 'Upcoming Tasks',
            icon: AppIcons.assignmentsOut,
            count: state.pendingAssignments.length,
            onTap: () => context.go(AppRoutes.assignments),
          ),
          const SizedBox(height: 8),
          if (state.pendingAssignments.isEmpty)
            _buildEmptyCard(
              context,
              icon: AppIcons.checkCircle,
              message: 'All caught up — no pending tasks!',
            )
          else
            ...state.pendingAssignments.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: AssignmentCard(
                  assignment: a,
                  onTap: () => context.push('${AppRoutes.assignments}/${a.id}'),
                ),
              ),
            ),
          // const SizedBox(height: 18),
          // _buildSubjectStrip(context),
        ]),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, DashboardSuccess state) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            label: 'GPA',
            value: state.student.gpa.toStringAsFixed(1),
            subtitle: 'out of 4.0',
            icon: AppIcons.starFilled,
            color: AppColors.primary,
            progress: state.student.gpa / 4.0,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: StatCard(
            label: 'Attendance',
            value: '${state.student.attendancePercent}%',
            subtitle: 'this semester',
            icon: AppIcons.attendance,
            color: AppColors.success,
            progress: state.student.attendancePercent / 100,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: StatCard(
            label: 'Subjects',
            value: '${DummyData.subjects.length}',
            subtitle: 'all enrolled',
            icon: AppIcons.subjects,
            color: AppColors.secondary,
            progress: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
    required int count,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 7),
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'See all',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                AppIcons.chevronRight,
                size: 13,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCard(
    BuildContext context, {
    required IconData icon,
    required String message,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: AppColors.primary.withValues(alpha: 0.85),
          ),
          const SizedBox(width: 10),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            ),
          ),
        ],
      ),
    );
  }
}
