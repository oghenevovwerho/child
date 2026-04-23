part of 'subjects_bloc.dart';

enum SubjectsViewMode { grid, list }

abstract class SubjectsState extends Equatable {
  const SubjectsState();
  @override
  List<Object?> get props => [];
}

class SubjectsInitial extends SubjectsState {
  const SubjectsInitial();
}

class SubjectsLoading extends SubjectsState {
  const SubjectsLoading();
}

class SubjectsLoaded extends SubjectsState {
  final List<SubjectModel> allSubjects;
  final List<SubjectModel> filteredSubjects;
  final String activeFilter;
  final String searchQuery;
  final SubjectsViewMode viewMode;
  final Set<String> favorites;

  const SubjectsLoaded({
    required this.allSubjects,
    required this.filteredSubjects,
    required this.activeFilter,
    required this.searchQuery,
    required this.viewMode,
    required this.favorites,
  });

  SubjectsLoaded copyWith({
    List<SubjectModel>? allSubjects,
    List<SubjectModel>? filteredSubjects,
    String? activeFilter,
    String? searchQuery,
    SubjectsViewMode? viewMode,
    Set<String>? favorites,
  }) {
    return SubjectsLoaded(
      allSubjects: allSubjects ?? this.allSubjects,
      filteredSubjects: filteredSubjects ?? this.filteredSubjects,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      viewMode: viewMode ?? this.viewMode,
      favorites: favorites ?? this.favorites,
    );
  }

  @override
  List<Object?> get props => [
        allSubjects,
        filteredSubjects,
        activeFilter,
        searchQuery,
        viewMode,
        favorites,
      ];
}

class SubjectsError extends SubjectsState {
  final String message;
  const SubjectsError(this.message);
  @override
  List<Object?> get props => [message];
}
