part of 'tasks_bloc.dart';

abstract class TasksEvent extends Equatable {
  const TasksEvent();
  @override
  List<Object?> get props => [];
}

class TasksLoadEvent extends TasksEvent {
  const TasksLoadEvent();
}

class TasksFilterChangedEvent extends TasksEvent {
  final String filter;
  const TasksFilterChangedEvent(this.filter);
  @override
  List<Object?> get props => [filter];
}

class TasksSearchChangedEvent extends TasksEvent {
  final String query;
  const TasksSearchChangedEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class TaskStatusUpdatedEvent extends TasksEvent {
  final String taskId;
  final TaskStatus newStatus;
  const TaskStatusUpdatedEvent(this.taskId, this.newStatus);
  @override
  List<Object?> get props => [taskId, newStatus];
}

class TaskStepToggledEvent extends TasksEvent {
  final String taskId;
  final int stepIndex;
  const TaskStepToggledEvent(this.taskId, this.stepIndex);
  @override
  List<Object?> get props => [taskId, stepIndex];
}
