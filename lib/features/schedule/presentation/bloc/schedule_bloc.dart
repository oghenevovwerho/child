import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:child/core/utils/app_models.dart';

// Events
abstract class ScheduleEvent extends Equatable {
  const ScheduleEvent();

  @override
  List<Object?> get props => [];
}

class ScheduleLoaded extends ScheduleEvent {
  const ScheduleLoaded();
}

class ScheduleDaySelected extends ScheduleEvent {
  final int day; // 1 = Monday ... 5 = Friday
  const ScheduleDaySelected(this.day);

  @override
  List<Object?> get props => [day];
}

// States
abstract class ScheduleState extends Equatable {
  const ScheduleState();

  @override
  List<Object?> get props => [];
}

class ScheduleInitial extends ScheduleState {
  const ScheduleInitial();
}

class ScheduleLoading extends ScheduleState {
  const ScheduleLoading();
}

class ScheduleSuccess extends ScheduleState {
  final List<ClassSchedule> allSchedules;
  final List<ClassSchedule> daySchedules;
  final int selectedDay;

  const ScheduleSuccess({
    required this.allSchedules,
    required this.daySchedules,
    required this.selectedDay,
  });

  @override
  List<Object?> get props => [allSchedules, daySchedules, selectedDay];
}

class ScheduleError extends ScheduleState {
  final String message;
  const ScheduleError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  ScheduleBloc() : super(const ScheduleInitial()) {
    on<ScheduleLoaded>(_onLoaded);
    on<ScheduleDaySelected>(_onDaySelected);
  }

  Future<void> _onLoaded(
    ScheduleLoaded event,
    Emitter<ScheduleState> emit,
  ) async {
    emit(const ScheduleLoading());
    await Future.delayed(const Duration(milliseconds: 400));

    final today = DateTime.now().weekday;
    // clamp to Mon-Fri
    final selectedDay = today > 5 ? 1 : today;
    final all = DummyData.schedule;
    final day = _getDay(all, selectedDay);
    emit(ScheduleSuccess(
      allSchedules: all,
      daySchedules: day,
      selectedDay: selectedDay,
    ));
  }

  void _onDaySelected(
    ScheduleDaySelected event,
    Emitter<ScheduleState> emit,
  ) {
    if (state is ScheduleSuccess) {
      final current = state as ScheduleSuccess;
      emit(ScheduleSuccess(
        allSchedules: current.allSchedules,
        daySchedules: _getDay(current.allSchedules, event.day),
        selectedDay: event.day,
      ));
    }
  }

  List<ClassSchedule> _getDay(List<ClassSchedule> all, int day) {
    return all.where((s) => s.dayOfWeek == day).toList()
      ..sort((a, b) {
        final aM = a.startTime.hour * 60 + a.startTime.minute;
        final bM = b.startTime.hour * 60 + b.startTime.minute;
        return aM.compareTo(bM);
      });
  }
}
