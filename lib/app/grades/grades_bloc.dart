import 'package:child/app/grades/grades_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ─────────────────────────────────────────────
// Events
// ─────────────────────────────────────────────

abstract class GradesEvent extends Equatable {
  const GradesEvent();

  @override
  List<Object?> get props => [];
}

class GradesLoadRequested extends GradesEvent {
  const GradesLoadRequested();
}

class GradesSubjectSelected extends GradesEvent {
  final String? subjectId;

  const GradesSubjectSelected(this.subjectId);

  @override
  List<Object?> get props => [subjectId];
}

class GradesSortChanged extends GradesEvent {
  final GradesSortMode sortMode;

  const GradesSortChanged(this.sortMode);

  @override
  List<Object?> get props => [sortMode];
}

class GradesFilterChanged extends GradesEvent {
  final GradesFilterMode filterMode;

  const GradesFilterChanged(this.filterMode);

  @override
  List<Object?> get props => [filterMode];
}

class GradesViewToggled extends GradesEvent {
  const GradesViewToggled();
}

// ─────────────────────────────────────────────
// Sort / Filter enums
// ─────────────────────────────────────────────

enum GradesSortMode { grade, name, trend, period }

enum GradesFilterMode { all, aboveAverage, needsAttention, noGrade }

// ─────────────────────────────────────────────
// States
// ─────────────────────────────────────────────

enum GradesStatus { initial, loading, success, failure }

enum GradesViewMode { list, grid }

class GradesState extends Equatable {
  final GradesStatus status;
  final GradeSummary? summary;
  final List<SubjectGrade> subjects;
  final List<SubjectGrade> filteredSubjects;
  final String? selectedSubjectId;
  final GradesSortMode sortMode;
  final GradesFilterMode filterMode;
  final GradesViewMode viewMode;

  const GradesState({
    this.status = GradesStatus.initial,
    this.summary,
    this.subjects = const [],
    this.filteredSubjects = const [],
    this.selectedSubjectId,
    this.sortMode = GradesSortMode.period,
    this.filterMode = GradesFilterMode.all,
    this.viewMode = GradesViewMode.list,
  });

  GradesState copyWith({
    GradesStatus? status,
    GradeSummary? summary,
    List<SubjectGrade>? subjects,
    List<SubjectGrade>? filteredSubjects,
    String? selectedSubjectId,
    bool clearSelectedSubject = false,
    GradesSortMode? sortMode,
    GradesFilterMode? filterMode,
    GradesViewMode? viewMode,
  }) {
    return GradesState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      subjects: subjects ?? this.subjects,
      filteredSubjects: filteredSubjects ?? this.filteredSubjects,
      selectedSubjectId: clearSelectedSubject
          ? null
          : selectedSubjectId ?? this.selectedSubjectId,
      sortMode: sortMode ?? this.sortMode,
      filterMode: filterMode ?? this.filterMode,
      viewMode: viewMode ?? this.viewMode,
    );
  }

  SubjectGrade? get selectedSubject => selectedSubjectId == null
      ? null
      : subjects.where((s) => s.id == selectedSubjectId).firstOrNull;

  @override
  List<Object?> get props => [
    status,
    summary,
    subjects,
    filteredSubjects,
    selectedSubjectId,
    sortMode,
    filterMode,
    viewMode,
  ];
}

// ─────────────────────────────────────────────
// BLoC
// ─────────────────────────────────────────────

class GradesBloc extends Bloc<GradesEvent, GradesState> {
  GradesBloc()
    : super(
        GradesState(
          status: GradesStatus.success,
          summary: GradesDummyData.summary,
          subjects: GradesDummyData.subjects,
        ),
      ) {
    on<GradesLoadRequested>(_onLoad);
    on<GradesSubjectSelected>(_onSubjectSelected);
    on<GradesSortChanged>(_onSortChanged);
    on<GradesFilterChanged>(_onFilterChanged);
    on<GradesViewToggled>(_onViewToggled);
  }

  void _onLoad(GradesLoadRequested event, Emitter<GradesState> emit) async {
    emit(state.copyWith(status: GradesStatus.loading));
    final subjects = GradesDummyData.subjects;
    emit(
      state.copyWith(
        status: GradesStatus.success,
        summary: GradesDummyData.summary,
        subjects: subjects,
        filteredSubjects: _applyFilterAndSort(
          subjects,
          state.filterMode,
          state.sortMode,
        ),
      ),
    );
  }

  void _onSubjectSelected(
    GradesSubjectSelected event,
    Emitter<GradesState> emit,
  ) {
    if (state.selectedSubjectId == event.subjectId) {
      emit(state.copyWith(clearSelectedSubject: true));
    } else {
      emit(state.copyWith(selectedSubjectId: event.subjectId));
    }
  }

  void _onSortChanged(GradesSortChanged event, Emitter<GradesState> emit) {
    final sorted = _applyFilterAndSort(
      state.subjects,
      state.filterMode,
      event.sortMode,
    );
    emit(state.copyWith(sortMode: event.sortMode, filteredSubjects: sorted));
  }

  void _onFilterChanged(GradesFilterChanged event, Emitter<GradesState> emit) {
    final filtered = _applyFilterAndSort(
      state.subjects,
      event.filterMode,
      state.sortMode,
    );
    emit(
      state.copyWith(
        filterMode: event.filterMode,
        filteredSubjects: filtered,
        clearSelectedSubject: true,
      ),
    );
  }

  void _onViewToggled(GradesViewToggled event, Emitter<GradesState> emit) {
    emit(
      state.copyWith(
        viewMode: state.viewMode == GradesViewMode.list
            ? GradesViewMode.grid
            : GradesViewMode.list,
      ),
    );
  }

  List<SubjectGrade> _applyFilterAndSort(
    List<SubjectGrade> subjects,
    GradesFilterMode filter,
    GradesSortMode sort,
  ) {
    final avg = subjects.isEmpty
        ? 0.0
        : subjects.map((s) => s.currentGrade).reduce((a, b) => a + b) /
              subjects.length;

    var result = subjects.where((s) {
      switch (filter) {
        case GradesFilterMode.all:
          return true;
        case GradesFilterMode.aboveAverage:
          return s.currentGrade >= avg;
        case GradesFilterMode.needsAttention:
          return s.currentGrade < 85 || s.trend == TrendDirection.down;
        case GradesFilterMode.noGrade:
          return s.assignments.any((a) => !a.isGraded);
      }
    }).toList();

    result.sort((a, b) {
      switch (sort) {
        case GradesSortMode.grade:
          return b.currentGrade.compareTo(a.currentGrade);
        case GradesSortMode.name:
          return a.name.compareTo(b.name);
        case GradesSortMode.trend:
          return a.trend.index.compareTo(b.trend.index);
        case GradesSortMode.period:
          return a.period.compareTo(b.period);
      }
    });

    return result;
  }
}
