part of 'tasks_bloc.dart';

abstract class TasksState extends Equatable {
  const TasksState();
  @override
  List<Object?> get props => [];
}

class TasksInitial extends TasksState {
  const TasksInitial();
}

class TasksLoading extends TasksState {
  const TasksLoading();
}

class TasksLoaded extends TasksState {
  final List<TaskModel> allTasks;
  final List<TaskModel> filteredTasks;
  final String activeFilter;
  final String searchQuery;

  const TasksLoaded({
    required this.allTasks,
    required this.filteredTasks,
    required this.activeFilter,
    required this.searchQuery,
  });

  // Computed summary stats
  int get overdueCount =>
      allTasks.where((t) => t.isOverdue).length;
  int get doneCount =>
      allTasks.where((t) => t.isDone).length;
  int get todayCount {
    final now = DateTime.now();
    final todayEnd =
        DateTime(now.year, now.month, now.day, 23, 59, 59);
    return allTasks
        .where((t) =>
            !t.isDone &&
            !t.isOverdue &&
            t.dueDate.isBefore(todayEnd.add(const Duration(days: 1))))
        .length;
  }
  int get totalPoints =>
      allTasks.where((t) => t.isDone).fold(0, (s, t) => s + t.points);

  double get completionRate =>
      allTasks.isEmpty ? 0 : doneCount / allTasks.length;

  TasksLoaded copyWith({
    List<TaskModel>? allTasks,
    List<TaskModel>? filteredTasks,
    String? activeFilter,
    String? searchQuery,
  }) {
    return TasksLoaded(
      allTasks: allTasks ?? this.allTasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props =>
      [allTasks, filteredTasks, activeFilter, searchQuery];
}

class TasksError extends TasksState {
  final String message;
  const TasksError(this.message);
  @override
  List<Object?> get props => [message];
}
