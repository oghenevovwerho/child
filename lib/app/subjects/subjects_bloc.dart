import 'package:child/app/subjects/app_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'subjects_event.dart';

part 'subjects_state.dart';

class SubjectsBloc extends Bloc<SubjectsEvent, SubjectsState> {
  SubjectsBloc()
    : super(
        const SubjectsLoaded(
          allSubjects: [],
          filteredSubjects: [],
          activeFilter: 'All',
          searchQuery: '',
          viewMode: SubjectsViewMode.grid,
          favorites: {},
        ),
      ) {
    on<SubjectsLoadEvent>(_onLoad);
    on<SubjectsFilterChangedEvent>(_onFilterChanged);
    on<SubjectsSearchChangedEvent>(_onSearchChanged);
    on<SubjectsViewToggledEvent>(_onViewToggled);
    on<SubjectsFavoriteToggledEvent>(_onFavoriteToggled);
  }

  Future<void> _onLoad(
    SubjectsLoadEvent event,
    Emitter<SubjectsState> emit,
  ) async {
    final subjects = DummyData.subjects;
    emit(
      SubjectsLoaded(
        allSubjects: subjects,
        filteredSubjects: subjects,
        activeFilter: 'All',
        searchQuery: '',
        viewMode: SubjectsViewMode.grid,
        favorites: {},
      ),
    );
  }

  void _onFilterChanged(
    SubjectsFilterChangedEvent event,
    Emitter<SubjectsState> emit,
  ) {
    final current = state as SubjectsLoaded;
    final filtered = _applyFilters(
      current.allSubjects,
      event.filter,
      current.searchQuery,
    );
    emit(
      current.copyWith(activeFilter: event.filter, filteredSubjects: filtered),
    );
  }

  void _onSearchChanged(
    SubjectsSearchChangedEvent event,
    Emitter<SubjectsState> emit,
  ) {
    final current = state as SubjectsLoaded;
    final filtered = _applyFilters(
      current.allSubjects,
      current.activeFilter,
      event.query,
    );
    emit(
      current.copyWith(searchQuery: event.query, filteredSubjects: filtered),
    );
  }

  void _onViewToggled(
    SubjectsViewToggledEvent event,
    Emitter<SubjectsState> emit,
  ) {
    final current = state as SubjectsLoaded;
    emit(
      current.copyWith(
        viewMode: current.viewMode == SubjectsViewMode.grid
            ? SubjectsViewMode.list
            : SubjectsViewMode.grid,
      ),
    );
  }

  void _onFavoriteToggled(
    SubjectsFavoriteToggledEvent event,
    Emitter<SubjectsState> emit,
  ) {
    final current = state as SubjectsLoaded;
    final newFavorites = Set<String>.from(current.favorites);
    if (newFavorites.contains(event.subjectId)) {
      newFavorites.remove(event.subjectId);
    } else {
      newFavorites.add(event.subjectId);
    }
    emit(current.copyWith(favorites: newFavorites));
  }

  List<SubjectModel> _applyFilters(
    List<SubjectModel> subjects,
    String filter,
    String query,
  ) {
    var result = subjects;
    if (filter != 'All') {
      result = result.where((s) => s.category == filter).toList();
    }
    if (query.isNotEmpty) {
      result = result
          .where((s) => s.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    return result;
  }
}
