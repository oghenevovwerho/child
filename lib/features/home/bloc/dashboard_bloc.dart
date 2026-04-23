import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:child/core/state/app_models.dart';

// Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class DashboardLoaded extends DashboardEvent {
  const DashboardLoaded();
}

class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed();
}

// States
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardSuccess extends DashboardState {
  final Student student;
  final List<Assignment> pendingAssignments;
  final List<ClassSchedule> todaySchedule;
  final List<AppNotification> notifications;
  final int unreadNotifications;

  const DashboardSuccess({
    required this.student,
    required this.pendingAssignments,
    required this.todaySchedule,
    required this.notifications,
    required this.unreadNotifications,
  });

  @override
  List<Object?> get props => [
    student,
    pendingAssignments,
    todaySchedule,
    notifications,
    unreadNotifications,
  ];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardInitial()) {
    on<DashboardLoaded>(_onLoaded);
    on<DashboardRefreshed>(_onRefreshed);
  }

  Future<void> _onLoaded(
    DashboardLoaded event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    _emitSuccess(emit);
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _emitSuccess(emit);
  }

  void _emitSuccess(Emitter<DashboardState> emit) {
    final today = DateTime.now().weekday;
    final todaySchedule =
        DummyData.schedule.where((s) => s.dayOfWeek == today).toList()
          ..sort((a, b) {
            final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
            final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
            return aMinutes.compareTo(bMinutes);
          });

    final pending =
        DummyData.assignments
            .where(
              (a) =>
                  a.status == AssignmentStatus.pending ||
                  a.status == AssignmentStatus.upcoming,
            )
            .toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final unread = DummyData.notifications.where((n) => !n.isRead).length;

    emit(
      DashboardSuccess(
        student: DummyData.student,
        pendingAssignments: pending.take(3).toList(),
        todaySchedule: todaySchedule,
        notifications: DummyData.notifications,
        unreadNotifications: unread,
      ),
    );
  }
}
