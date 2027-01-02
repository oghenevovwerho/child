import 'package:child/app/tasks/app_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'tasks_event.dart';

part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  TasksBloc() : super(const TasksLoaded(
    allTasks: [],
    filteredTasks: [],
    activeFilter: 'All',
    searchQuery: '',
  ),) {
    on<TasksLoadEvent>(_onLoad);
    on<TasksFilterChangedEvent>(_onFilterChanged);
    on<TasksSearchChangedEvent>(_onSearchChanged);
    on<TaskStatusUpdatedEvent>(_onStatusUpdated);
    on<TaskStepToggledEvent>(_onStepToggled);
  }

  Future<void> _onLoad(TasksLoadEvent event, Emitter<TasksState> emit) async {
    await Future.delayed(Duration(milliseconds: 2000), () {
      emit(const TasksLoading());
      final tasks = List<TaskModel>.from(DummyData.tasks);
      emit(
        TasksLoaded(
          allTasks: tasks,
          filteredTasks: tasks,
          activeFilter: 'All',
          searchQuery: '',
        ),
      );
    });
  }

  void _onFilterChanged(
    TasksFilterChangedEvent event,
    Emitter<TasksState> emit,
  ) {
    final current = state as TasksLoaded;
    final filtered = _applyFilters(
      current.allTasks,
      event.filter,
      current.searchQuery,
    );
    emit(current.copyWith(activeFilter: event.filter, filteredTasks: filtered));
  }

  void _onSearchChanged(
    TasksSearchChangedEvent event,
    Emitter<TasksState> emit,
  ) {
    final current = state as TasksLoaded;
    final filtered = _applyFilters(
      current.allTasks,
      current.activeFilter,
      event.query,
    );
    emit(current.copyWith(searchQuery: event.query, filteredTasks: filtered));
  }

  void _onStatusUpdated(
    TaskStatusUpdatedEvent event,
    Emitter<TasksState> emit,
  ) {
    final current = state as TasksLoaded;
    final updated = current.allTasks.map((t) {
      if (t.id != event.taskId) return t;
      final newSteps = event.newStatus == TaskStatus.done
          ? t.steps.length
          : t.completedSteps;
      return t.copyWith(status: event.newStatus, completedSteps: newSteps);
    }).toList();
    final filtered = _applyFilters(
      updated,
      current.activeFilter,
      current.searchQuery,
    );
    emit(current.copyWith(allTasks: updated, filteredTasks: filtered));
  }

  void _onStepToggled(TaskStepToggledEvent event, Emitter<TasksState> emit) {
    final current = state as TasksLoaded;
    final updated = current.allTasks.map((t) {
      if (t.id != event.taskId) return t;
      final newCompleted = event.stepIndex < t.completedSteps
          ? event.stepIndex
          : event.stepIndex + 1;
      final clampedCompleted = newCompleted.clamp(0, t.steps.length);
      TaskStatus newStatus = t.status;
      if (clampedCompleted == t.steps.length) {
        newStatus = TaskStatus.done;
      } else if (clampedCompleted > 0 && t.status == TaskStatus.notStarted) {
        newStatus = TaskStatus.inProgress;
      } else if (clampedCompleted == 0 && t.status == TaskStatus.done) {
        newStatus = TaskStatus.inProgress;
      }
      return t.copyWith(status: newStatus, completedSteps: clampedCompleted);
    }).toList();
    final filtered = _applyFilters(
      updated,
      current.activeFilter,
      current.searchQuery,
    );
    emit(current.copyWith(allTasks: updated, filteredTasks: filtered));
  }

  List<TaskModel> _applyFilters(
    List<TaskModel> tasks,
    String filter,
    String query,
  ) {
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    var result = tasks;

    switch (filter) {
      case 'Today':
        result = result.where((t) {
          return !t.isDone &&
              !t.isOverdue &&
              t.dueDate.isBefore(todayEnd.add(const Duration(days: 1)));
        }).toList();
        break;
      case 'Upcoming':
        result = result.where((t) {
          return !t.isDone && !t.isOverdue && t.dueDate.isAfter(todayEnd);
        }).toList();
        break;
      case 'Overdue':
        result = result.where((t) => t.isOverdue).toList();
        break;
      case 'Done':
        result = result.where((t) => t.isDone).toList();
        break;
      default:
        break;
    }

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                t.subjectName.toLowerCase().contains(q) ||
                t.teacher.toLowerCase().contains(q),
          )
          .toList();
    }

    // Sort: overdue first, then by due date, done last
    result.sort((a, b) {
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;
      if (a.isDone && !b.isDone) return 1;
      if (!a.isDone && b.isDone) return -1;
      return a.dueDate.compareTo(b.dueDate);
    });

    return result;
  }
}
