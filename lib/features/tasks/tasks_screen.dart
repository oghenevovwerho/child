import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/generic_bar.dart';
import 'package:child/core/widgets/loading.dart';
import 'package:child/features/tasks/app_models.dart';
import 'package:child/features/tasks/task_card.dart';
import 'package:child/features/tasks/tasks_bloc.dart';
import 'package:child/features/tasks/tasks_stats_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TasksBloc()..add(const TasksLoadEvent()),
      child: const _TasksView(),
    );
  }
}

class _TasksView extends StatefulWidget {
  const _TasksView();

  @override
  State<_TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<_TasksView> with TickerProviderStateMixin {
  late final AnimationController _headerController;
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _scrollController = ScrollController()
      ..addListener(() {
        final scrolled = _scrollController.offset > 60;
        if (scrolled != _isScrolled) setState(() => _isScrolled = scrolled);
      });
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: BlocBuilder<TasksBloc, TasksState>(
        builder: (context, state) {
          if (state is TasksInitial || state is TasksLoading) {
            return const LoadingView(comment: 'onto tasks...');
          }
          if (state is TasksError) {
            return _ErrorView(message: state.message);
          }
          if (state is TasksLoaded) {
            return CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ── App Bar ────────────────────────────────────────────────
                // _TasksSliverAppBar(
                //   isScrolled: _isScrolled,
                //   isDark: isDark,
                //   searchVisible: _searchVisible,
                //   overdueCount: state.overdueCount,
                //   onSearchToggle: () {
                //     setState(() => _searchVisible = !_searchVisible);
                //     if (!_searchVisible) {
                //       _searchController.clear();
                //       context.read<TasksBloc>().add(
                //         const TasksSearchChangedEvent(''),
                //       );
                //     }
                //   },
                // ),
                GenericExpandableBar(
                  context: context,
                  scrolled: _isScrolled,
                  expandedContent: _ExpandedBarContent(
                    isDark: isDark,
                    overdueCount: state.overdueCount,
                  ),
                  collapsedTitle: Text(
                    'My Tasks',
                    style: GoogleFonts.winkySans(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.bgDark,
                    ),
                  ),
                ),

                // ── Stats banner ────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _headerController,
                      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
                    ),
                    child: TasksStatsBanner(state: state),
                  ),
                ),

                // Search bar
                SliverToBoxAdapter(
                  child: _SearchBar(
                    controller: _searchController,
                    isDark: isDark,
                    onChanged: (q) => context.read<TasksBloc>().add(
                      TasksSearchChangedEvent(q),
                    ),
                  ),
                ),

                // ── Filter chips ────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: _FilterChips(
                    activeFilter: state.activeFilter,
                    isDark: isDark,
                    overdueCount: state.overdueCount,
                    todayCount: state.todayCount,
                    onSelected: (f) => context.read<TasksBloc>().add(
                      TasksFilterChangedEvent(f),
                    ),
                  ),
                ),

                // ── Results header ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: _ResultsHeader(
                    count: state.filteredTasks.length,
                    filter: state.activeFilter,
                    isDark: isDark,
                  ),
                ),

                // ── Task list ───────────────────────────────────────────────
                if (state.filteredTasks.isEmpty)
                  SliverFillRemaining(
                    child: _EmptyState(
                      filter: state.activeFilter,
                      isDark: isDark,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        // Section dividers by date group
                        final task = state.filteredTasks[index];
                        final showDivider =
                            index == 0 ||
                            _dayGroup(task.dueDate) !=
                                _dayGroup(
                                  state.filteredTasks[index - 1].dueDate,
                                );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showDivider)
                              _DateGroupHeader(task: task, isDark: isDark),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: AnimatedTaskCard(task: task, index: index),
                            ),
                          ],
                        );
                      }, childCount: state.filteredTasks.length),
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

  String _dayGroup(DateTime dt) {
    final now = DateTime.now();
    if (dt.isBefore(now)) return 'overdue';
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(dt.year, dt.month, dt.day);
    final diff = taskDay.difference(today).inDays;
    if (diff == 0) return 'today';
    if (diff == 1) return 'tomorrow';
    return 'day_${dt.year}_${dt.month}_${dt.day}';
  }
}

class _ExpandedBarContent extends StatelessWidget {
  final bool isDark;
  final int overdueCount;

  const _ExpandedBarContent({required this.isDark, required this.overdueCount});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                'Grade 5 · Term 2',
                style: tt.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (overdueCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(AppIcons.warning, size: 12, color: AppColors.error),
                    const SizedBox(width: 4),
                    Text(
                      '$overdueCount overdue',
                      style: tt.labelLarge?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'My Tasks',
          style: GoogleFonts.winkySans(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.bgDark,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "Stay on top of your work 💪",
          style: tt.bodySmall?.copyWith(
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
      ],
    );
  }
}

// ── Search bar ────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isDark;
  final ValueChanged<String> onChanged;

  const _SearchBar({
    required this.controller,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.08),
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
          controller: controller,
          onChanged: onChanged,
          autofocus: true,
          style: tt.bodyLarge?.copyWith(
            color: isDark ? Colors.white : AppColors.bgDark,
          ),
          cursorRadius: Radius.circular(2),
          decoration: InputDecoration(
            hintText: 'Search tasks, subjects, teachers...',
            hintStyle: tt.bodyLarge?.copyWith(
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            ),
            prefixIcon: const Icon(
              AppIcons.search,
              size: 22,
              color: AppColors.primary,
            ),
            isDense: true,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 13,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Filter chips ──────────────────────────────────────────────────────────

class _FilterChips extends StatelessWidget {
  final String activeFilter;
  final bool isDark;
  final int overdueCount;
  final int todayCount;
  final ValueChanged<String> onSelected;

  const _FilterChips({
    required this.activeFilter,
    required this.isDark,
    required this.overdueCount,
    required this.todayCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: DummyData.taskStatusFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 3),
        itemBuilder: (context, index) {
          final filter = DummyData.taskStatusFilters[index];
          final isActive = filter == activeFilter;
          int? badge;
          if (filter == 'Overdue' && overdueCount > 0) {
            badge = overdueCount;
          } else if (filter == 'Today' && todayCount > 0) {
            badge = todayCount;
          }

          return GestureDetector(
            onTap: () => onSelected(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 8),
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
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isActive
                      ? Colors.transparent
                      : isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.10),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter == "All" ? "No filters" : filter,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive
                          ? Colors.white
                          : isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 5),
                    Container(
                      height: 18,
                      width: 18,
                      padding: EdgeInsets.only(bottom: 2),
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.white.withValues(alpha: 0.25)
                            : (filter == 'Overdue'
                                  ? AppColors.error
                                  : AppColors.warning),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          '$badge',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Date group header ─────────────────────────────────────────────────────

class _DateGroupHeader extends StatelessWidget {
  final TaskModel task;
  final bool isDark;

  const _DateGroupHeader({required this.task, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
    );
    final diff = taskDay.difference(today).inDays;

    String label;
    Color color;
    IconData icon;

    if (task.isOverdue) {
      label = 'Overdue';
      color = AppColors.error;
      icon = AppIcons.warning;
    } else if (diff == 0) {
      label = 'Today';
      color = AppColors.warning;
      icon = AppIcons.today;
    } else if (diff == 1) {
      label = 'Tomorrow';
      color = AppColors.primary;
      icon = AppIcons.calendarFilled;
    } else {
      label =
          '${task.dueDate.day} ${_month(task.dueDate.month)} ${task.dueDate.year}';
      color = isDark ? AppColors.textSecDark : AppColors.textSecLight;
      icon = AppIcons.calendar;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 0, 6),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: tt.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(height: 1, color: color.withValues(alpha: 0.2)),
          ),
        ],
      ),
    );
  }

  String _month(int m) {
    const months = [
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
    ];
    return months[m - 1];
  }
}

// ── Results header ────────────────────────────────────────────────────────

class _ResultsHeader extends StatelessWidget {
  final int count;
  final String filter;
  final bool isDark;

  const _ResultsHeader({
    required this.count,
    required this.filter,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Text(
            '$count task${count != 1 ? 's' : ''} selected',
            style: tt.headlineSmall?.copyWith(
              color: isDark
                  ? AppColors.textSecDark
                  : Colors.black.withAlpha(180),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  final String filter;
  final bool isDark;

  const _EmptyState({required this.filter, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    final emoji = filter == 'Done'
        ? '🎉'
        : filter == 'Overdue'
        ? '✅'
        : '📭';
    final title = filter == 'Done'
        ? 'Nothing done yet'
        : filter == 'Overdue'
        ? 'No overdue tasks!'
        : 'No tasks found';
    final subtitle = filter == 'Overdue'
        ? 'Great job staying on top of everything!'
        : 'Try a different filter or search';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            title,
            style: tt.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.bgDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: tt.bodySmall?.copyWith(
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            ),
          ),
        ],
      ),
    );
  }
}
