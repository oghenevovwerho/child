import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:child/core/utils/app_models.dart';

// Events
abstract class AssignmentsEvent extends Equatable {
  const AssignmentsEvent();

  @override
  List<Object?> get props => [];
}

class AssignmentsLoaded extends AssignmentsEvent {
  const AssignmentsLoaded();
}

class AssignmentFilterChanged extends AssignmentsEvent {
  final String filter; // 'all', 'pending', 'submitted', 'graded'
  const AssignmentFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

// States
abstract class AssignmentsState extends Equatable {
  const AssignmentsState();

  @override
  List<Object?> get props => [];
}

class AssignmentsInitial extends AssignmentsState {
  const AssignmentsInitial();
}

class AssignmentsLoading extends AssignmentsState {
  const AssignmentsLoading();
}

class AssignmentsSuccess extends AssignmentsState {
  final List<Assignment> assignments;
  final List<Assignment> filtered;
  final String activeFilter;

  const AssignmentsSuccess({
    required this.assignments,
    required this.filtered,
    required this.activeFilter,
  });

  @override
  List<Object?> get props => [assignments, filtered, activeFilter];
}

class AssignmentsError extends AssignmentsState {
  final String message;
  const AssignmentsError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class AssignmentsBloc extends Bloc<AssignmentsEvent, AssignmentsState> {
  AssignmentsBloc() : super(const AssignmentsInitial()) {
    on<AssignmentsLoaded>(_onLoaded);
    on<AssignmentFilterChanged>(_onFilterChanged);
  }

  Future<void> _onLoaded(
    AssignmentsLoaded event,
    Emitter<AssignmentsState> emit,
  ) async {
    emit(const AssignmentsLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    final all = List<Assignment>.from(DummyData.assignments)
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    emit(
      AssignmentsSuccess(assignments: all, filtered: all, activeFilter: 'all'),
    );
  }

  void _onFilterChanged(
    AssignmentFilterChanged event,
    Emitter<AssignmentsState> emit,
  ) {
    if (state is AssignmentsSuccess) {
      final current = state as AssignmentsSuccess;
      final filtered = event.filter == 'all'
          ? current.assignments
          : current.assignments
                .where((a) => a.status.name == event.filter)
                .toList();
      emit(
        AssignmentsSuccess(
          assignments: current.assignments,
          filtered: filtered,
          activeFilter: event.filter,
        ),
      );
    }
  }
}
