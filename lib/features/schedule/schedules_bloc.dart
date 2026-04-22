import 'package:child/features/schedule/app_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ─── Events ────────────────────────────────────────────────────────────────

abstract class SchedulesEvent extends Equatable {
  const SchedulesEvent();

  @override
  List<Object?> get props => [];
}

class SchedulesInitialized extends SchedulesEvent {
  const SchedulesInitialized();
}

class SchedulesTabChanged extends SchedulesEvent {
  final int tabIndex;
  const SchedulesTabChanged(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}

class SchedulesDateSelected extends SchedulesEvent {
  final DateTime date;
  const SchedulesDateSelected(this.date);

  @override
  List<Object?> get props => [date];
}

class SchedulesWeekChanged extends SchedulesEvent {
  final DateTime weekStart;
  const SchedulesWeekChanged(this.weekStart);

  @override
  List<Object?> get props => [weekStart];
}

class SchedulesMonthChanged extends SchedulesEvent {
  final DateTime month;
  const SchedulesMonthChanged(this.month);

  @override
  List<Object?> get props => [month];
}

class SchedulesReminderToggled extends SchedulesEvent {
  final String eventId;
  const SchedulesReminderToggled(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

// ─── State ─────────────────────────────────────────────────────────────────

class SchedulesState extends Equatable {
  final int activeTab;
  final DateTime selectedDate;
  final DateTime currentWeekStart;
  final DateTime currentMonth;
  final List<SchoolEvent> events;
  final List<TimetableEntry> timetable;
  final List<SchoolTerm> terms;
  final List<Assignment> upcomingAssignments;
  final List<ExamSchedule> exams;
  final Set<String> remindedEventIds;
  final bool isLoading;

  const SchedulesState({
    this.activeTab = 0,
    required this.selectedDate,
    required this.currentWeekStart,
    required this.currentMonth,
    this.events = const [],
    this.timetable = const [],
    this.terms = const [],
    this.upcomingAssignments = const [],
    this.exams = const [],
    this.remindedEventIds = const {},
    this.isLoading = false,
  });

  SchedulesState copyWith({
    int? activeTab,
    DateTime? selectedDate,
    DateTime? currentWeekStart,
    DateTime? currentMonth,
    List<SchoolEvent>? events,
    List<TimetableEntry>? timetable,
    List<SchoolTerm>? terms,
    List<Assignment>? upcomingAssignments,
    List<ExamSchedule>? exams,
    Set<String>? remindedEventIds,
    bool? isLoading,
  }) {
    return SchedulesState(
      activeTab: activeTab ?? this.activeTab,
      selectedDate: selectedDate ?? this.selectedDate,
      currentWeekStart: currentWeekStart ?? this.currentWeekStart,
      currentMonth: currentMonth ?? this.currentMonth,
      events: events ?? this.events,
      timetable: timetable ?? this.timetable,
      terms: terms ?? this.terms,
      upcomingAssignments: upcomingAssignments ?? this.upcomingAssignments,
      exams: exams ?? this.exams,
      remindedEventIds: remindedEventIds ?? this.remindedEventIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<SchoolEvent> get eventsForSelectedDate => events
      .where(
        (e) =>
            e.date.year == selectedDate.year &&
            e.date.month == selectedDate.month &&
            e.date.day == selectedDate.day,
      )
      .toList();

  List<TimetableEntry> get timetableForSelectedDay =>
      timetable.where((t) => t.dayOfWeek == selectedDate.weekday).toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  @override
  List<Object?> get props => [
    activeTab,
    selectedDate,
    currentWeekStart,
    currentMonth,
    events,
    timetable,
    terms,
    upcomingAssignments,
    exams,
    remindedEventIds,
    isLoading,
  ];
}

// ─── BLoC ──────────────────────────────────────────────────────────────────

class SchedulesBloc extends Bloc<SchedulesEvent, SchedulesState> {
  SchedulesBloc()
    : super(
        SchedulesState(
          selectedDate: DateTime.now(),
          currentWeekStart: _getWeekStart(DateTime.now()),
          currentMonth: DateTime(DateTime.now().year, DateTime.now().month),
        ),
      ) {
    on<SchedulesInitialized>(_onInitialized);
    on<SchedulesTabChanged>(_onTabChanged);
    on<SchedulesDateSelected>(_onDateSelected);
    on<SchedulesWeekChanged>(_onWeekChanged);
    on<SchedulesMonthChanged>(_onMonthChanged);
    on<SchedulesReminderToggled>(_onReminderToggled);
  }

  static DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  void _onInitialized(
    SchedulesInitialized event,
    Emitter<SchedulesState> emit,
  ) {
    emit(state.copyWith(isLoading: true));
    emit(
      state.copyWith(
        events: SchedulesDummyData.events,
        timetable: SchedulesDummyData.timetable,
        terms: SchedulesDummyData.terms,
        upcomingAssignments: SchedulesDummyData.assignments,
        exams: SchedulesDummyData.exams,
        isLoading: false,
      ),
    );
  }

  void _onTabChanged(SchedulesTabChanged event, Emitter<SchedulesState> emit) {
    emit(state.copyWith(activeTab: event.tabIndex));
  }

  void _onDateSelected(
    SchedulesDateSelected event,
    Emitter<SchedulesState> emit,
  ) {
    emit(
      state.copyWith(
        selectedDate: event.date,
        currentWeekStart: _getWeekStart(event.date),
        currentMonth: DateTime(event.date.year, event.date.month),
      ),
    );
  }

  void _onWeekChanged(
    SchedulesWeekChanged event,
    Emitter<SchedulesState> emit,
  ) {
    emit(state.copyWith(currentWeekStart: event.weekStart));
  }

  void _onMonthChanged(
    SchedulesMonthChanged event,
    Emitter<SchedulesState> emit,
  ) {
    emit(state.copyWith(currentMonth: event.month));
  }

  void _onReminderToggled(
    SchedulesReminderToggled event,
    Emitter<SchedulesState> emit,
  ) {
    final updated = Set<String>.from(state.remindedEventIds);
    if (updated.contains(event.eventId)) {
      updated.remove(event.eventId);
    } else {
      updated.add(event.eventId);
    }
    emit(state.copyWith(remindedEventIds: updated));
  }
}
