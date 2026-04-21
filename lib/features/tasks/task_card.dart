import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/features/tasks/app_models.dart';
import 'package:child/features/tasks/tasks_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ── Animated entry wrapper ─────────────────────────────────────────────────────

class AnimatedTaskCard extends StatefulWidget {
  final TaskModel task;
  final int index;

  const AnimatedTaskCard({super.key, required this.task, required this.index});

  @override
  State<AnimatedTaskCard> createState() => _AnimatedTaskCardState();
}

class _AnimatedTaskCardState extends State<AnimatedTaskCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _pressed = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350 + widget.index * 55),
    );
    _fade = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.index * 50), () {
      if (mounted) _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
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
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _expanded = !_expanded);
          },
          child: AnimatedScale(
            scale: _pressed ? 0.98 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: _TaskCardBody(task: widget.task, expanded: _expanded),
          ),
        ),
      ),
    );
  }
}

// ── Card body ──────────────────────────────────────────────────────────────────

class _TaskCardBody extends StatelessWidget {
  final TaskModel task;
  final bool expanded;

  const _TaskCardBody({required this.task, required this.expanded});

  Color get _priorityColor {
    switch (task.priority) {
      case TaskPriority.urgent:
        return AppColors.error;
      case TaskPriority.high:
        return AppColors.warning;
      case TaskPriority.medium:
        return AppColors.primary;
      case TaskPriority.low:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;
    final bloc = context.read<TasksBloc>();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: task.isOverdue
              ? AppColors.error.withValues(alpha: 0.4)
              : task.isDone
              ? AppColors.success.withValues(alpha: 0.3)
              : task.subjectColor.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (task.isOverdue ? AppColors.error : task.subjectColor)
                .withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // Stack: lets the stripe be absolutely positioned to fill full height
      // regardless of collapse/expand state, with ClipRRect to respect the
      // card's rounded corners.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            // ── Full-height priority stripe ──────────────────────────────
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              width: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      _priorityColor,
                      _priorityColor.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),
            // ── Main content column ──────────────────────────────────────
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Spacer to clear the stripe
                    const SizedBox(width: 4),
                    // Subject emoji
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 0, 12),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              task.subjectColor,
                              task.subjectSecondaryColor.withValues(
                                alpha: 0.85,
                              ),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: task.subjectColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            task.subjectEmoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                    ),
                    // Text content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 12, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title + status toggle
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: tt.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: task.isDone
                                          ? (isDark
                                                ? AppColors.textSecDark
                                                : AppColors.textSecLight)
                                          : (isDark
                                                ? Colors.white
                                                : AppColors.bgDark),
                                      decoration: task.isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                      decorationColor: AppColors.textSecLight,
                                      height: 1.3,
                                    ),
                                    maxLines: expanded ? 3 : 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (!task.isOverdue)
                                  _StatusToggle(task: task, bloc: bloc),
                              ],
                            ),
                            const SizedBox(height: 5),
                            // Subject · teacher
                            Row(
                              children: [
                                Text(
                                  task.subjectName,
                                  style: tt.labelSmall?.copyWith(
                                    color: task.subjectColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  ' · ${task.teacher}',
                                  style: tt.labelSmall?.copyWith(
                                    color: isDark
                                        ? AppColors.textSecDark
                                        : AppColors.textSecLight,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            // Chips
                            Row(
                              children: [
                                _DueChip(task: task),
                                const SizedBox(width: 5),
                                _TypeChip(type: task.type),
                                const SizedBox(width: 5),
                                _PriorityChip(priority: task.priority),
                                const Spacer(),
                                if (task.attachmentsCount > 0)
                                  _AttachmentBadge(
                                    count: task.attachmentsCount,
                                  ),
                                const SizedBox(width: 4),
                                _PointsBadge(
                                  points: task.points,
                                  done: task.isDone,
                                ),
                              ],
                            ),
                            // Step progress
                            if (task.steps.isNotEmpty && !task.isDone) ...[
                              const SizedBox(height: 8),
                              _StepProgressBar(task: task),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // ── Expandable section ─────────────────────────────────────
                // AnimatedSize handles the height; ClipRect prevents the
                // expanding content from painting outside (no content flash
                // on collapse since content is clipped before it's visible).
                ClipRect(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: expanded
                        ? _ExpandedDetails(task: task, bloc: bloc)
                        : const SizedBox(width: double.infinity, height: 0),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Status toggle ──────────────────────────────────────────────────────────────

class _StatusToggle extends StatelessWidget {
  final TaskModel task;
  final TasksBloc bloc;

  const _StatusToggle({required this.task, required this.bloc});

  @override
  Widget build(BuildContext context) {
    final isDone = task.isDone;
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        bloc.add(
          TaskStatusUpdatedEvent(
            task.id,
            isDone ? TaskStatus.inProgress : TaskStatus.done,
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? AppColors.success : Colors.transparent,
          border: Border.all(
            color: isDone
                ? AppColors.success
                : AppColors.textSecLight.withValues(alpha: 0.5),
            width: 2,
          ),
        ),
        child: isDone
            ? const Icon(AppIcons.checkmark, size: 15, color: Colors.white)
            : null,
      ),
    );
  }
}

// ── Step progress bar ──────────────────────────────────────────────────────────

class _StepProgressBar extends StatelessWidget {
  final TaskModel task;

  const _StepProgressBar({required this.task});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${task.completedSteps}/${task.steps.length} steps',
              style: tt.labelSmall?.copyWith(
                color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
              ),
            ),
            Text(
              '${(task.stepProgress * 100).toInt()}%',
              style: tt.labelSmall?.copyWith(
                color: task.subjectColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: task.stepProgress,
            minHeight: 5,
            backgroundColor: task.subjectColor.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(task.subjectColor),
          ),
        ),
      ],
    );
  }
}

// ── Expanded details ───────────────────────────────────────────────────────────

class _ExpandedDetails extends StatelessWidget {
  final TaskModel task;
  final TasksBloc bloc;

  const _ExpandedDetails({required this.task, required this.bloc});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tt = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: task.subjectColor.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description
          Text(
            task.description,
            style: tt.bodySmall?.copyWith(
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
              height: 1.5,
            ),
          ),
          // Steps
          if (task.steps.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Steps',
              style: tt.labelMedium?.copyWith(
                color: isDark ? Colors.white : AppColors.bgDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            ...task.steps.asMap().entries.map((entry) {
              final i = entry.key;
              final step = entry.value;
              final isComplete = i < task.completedSteps;
              final isNext = i == task.completedSteps && !task.isDone;

              return GestureDetector(
                onTap: (task.isDone || task.isOverdue)
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        bloc.add(TaskStepToggledEvent(task.id, i));
                      },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? task.subjectColor.withValues(alpha: 0.10)
                        : isNext
                        ? task.subjectColor.withValues(alpha: 0.06)
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.03)
                              : Colors.black.withValues(alpha: 0.02)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isNext
                          ? task.subjectColor.withValues(alpha: 0.3)
                          : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isComplete
                            ? AppIcons.checkmark
                            : AppIcons.checkmarkRegular,
                        size: 16,
                        color: isComplete
                            ? task.subjectColor
                            : (isDark
                                  ? AppColors.textSecDark
                                  : AppColors.textSecLight),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          step,
                          style: tt.bodySmall?.copyWith(
                            color: isComplete
                                ? task.subjectColor
                                : isNext
                                ? (isDark ? Colors.white : AppColors.bgDark)
                                : (isDark
                                      ? AppColors.textSecDark
                                      : AppColors.textSecLight),
                            fontWeight: isNext
                                ? FontWeight.w600
                                : FontWeight.w400,
                            decoration: isComplete
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: task.subjectColor.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                      if (isNext)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: task.subjectColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Next',
                            style: tt.labelSmall?.copyWith(
                              color: task.subjectColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
          // Status action strip
          if (!task.isOverdue) ...[
            const SizedBox(height: 12),
            _StatusActionStrip(task: task, bloc: bloc),
          ],
        ],
      ),
    );
  }
}

// ── Status action strip ────────────────────────────────────────────────────────

class _StatusActionStrip extends StatelessWidget {
  final TaskModel task;
  final TasksBloc bloc;

  const _StatusActionStrip({required this.task, required this.bloc});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget btn(String label, TaskStatus target, Color color, IconData icon) {
      final isActive = task.status == target;
      return GestureDetector(
        onTap: isActive
            ? null
            : () {
                HapticFeedback.mediumImpact();
                bloc.add(TaskStatusUpdatedEvent(task.id, target));
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: isActive
                ? color.withValues(alpha: 0.15)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.03)),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? color.withValues(alpha: 0.4)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isActive
                    ? color
                    : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: tt.labelSmall?.copyWith(
                  color: isActive
                      ? color
                      : (isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight),
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        btn(
          'Not Started',
          TaskStatus.notStarted,
          AppColors.textSecLight,
          AppIcons.checkmarkRegular,
        ),
        const SizedBox(width: 6),
        btn(
          'In Progress',
          TaskStatus.inProgress,
          AppColors.primary,
          AppIcons.scheduleFilled,
        ),
        const SizedBox(width: 6),
        btn('Done', TaskStatus.done, AppColors.success, AppIcons.checkmark),
      ],
    );
  }
}

// ── Chip widgets ───────────────────────────────────────────────────────────────

class _DueChip extends StatelessWidget {
  final TaskModel task;

  const _DueChip({required this.task});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diff = task.dueDate.difference(now);
    String label;
    Color color;

    if (task.isDone) {
      label = 'Done';
      color = AppColors.success;
    } else if (task.isOverdue) {
      label = 'Overdue';
      color = AppColors.error;
    } else if (diff.inMinutes < 60) {
      label = 'In ${diff.inMinutes}m';
      color = AppColors.error;
    } else if (diff.inHours < 24) {
      label = 'In ${diff.inHours}h';
      color = AppColors.warning;
    } else {
      label = 'In ${diff.inDays}d';
      color = AppColors.primary;
    }

    return _Chip(
      icon: task.isDone
          ? AppIcons.checkmark
          : task.isOverdue
          ? AppIcons.warning
          : AppIcons.clock,
      label: label,
      color: color,
    );
  }
}

class _TypeChip extends StatelessWidget {
  final TaskType type;

  const _TypeChip({required this.type});

  @override
  Widget build(BuildContext context) =>
      _Chip(icon: _icon, label: _label, color: AppColors.info);

  IconData get _icon {
    switch (type) {
      case TaskType.worksheet:
        return AppIcons.assignment;
      case TaskType.writing:
        return AppIcons.edit;
      case TaskType.project:
        return AppIcons.trophy;
      case TaskType.study:
        return AppIcons.bookOpen;
      case TaskType.labWork:
        return AppIcons.science;
      case TaskType.reading:
        return AppIcons.english;
      case TaskType.quiz:
        return AppIcons.bolt;
    }
  }

  String get _label {
    switch (type) {
      case TaskType.worksheet:
        return 'Worksheet';
      case TaskType.writing:
        return 'Writing';
      case TaskType.project:
        return 'Project';
      case TaskType.study:
        return 'Study';
      case TaskType.labWork:
        return 'Lab';
      case TaskType.reading:
        return 'Reading';
      case TaskType.quiz:
        return 'Quiz';
    }
  }
}

class _PriorityChip extends StatelessWidget {
  final TaskPriority priority;

  const _PriorityChip({required this.priority});

  @override
  Widget build(BuildContext context) =>
      _Chip(icon: _icon, label: _label, color: _color);

  Color get _color {
    switch (priority) {
      case TaskPriority.urgent:
        return AppColors.error;
      case TaskPriority.high:
        return AppColors.warning;
      case TaskPriority.medium:
        return AppColors.primary;
      case TaskPriority.low:
        return AppColors.success;
    }
  }

  IconData get _icon {
    switch (priority) {
      case TaskPriority.urgent:
        return AppIcons.priorityUrgent;
      case TaskPriority.high:
        return AppIcons.priorityHigh;
      case TaskPriority.medium:
        return AppIcons.priorityMedium;
      case TaskPriority.low:
        return AppIcons.priorityLow;
    }
  }

  String get _label {
    switch (priority) {
      case TaskPriority.urgent:
        return 'Urgent';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Chip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentBadge extends StatelessWidget {
  final int count;

  const _AttachmentBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          AppIcons.download,
          size: 11,
          color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
        ),
        const SizedBox(width: 2),
        Text(
          '$count',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _PointsBadge extends StatelessWidget {
  final int points;
  final bool done;

  const _PointsBadge({required this.points, required this.done});

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.success : AppColors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.bolt, size: 10, color: color),
          const SizedBox(width: 2),
          Text(
            '$points',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
