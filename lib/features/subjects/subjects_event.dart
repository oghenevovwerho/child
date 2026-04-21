part of 'subjects_bloc.dart';

abstract class SubjectsEvent extends Equatable {
  const SubjectsEvent();
  @override
  List<Object?> get props => [];
}

class SubjectsLoadEvent extends SubjectsEvent {
  const SubjectsLoadEvent();
}

class SubjectsFilterChangedEvent extends SubjectsEvent {
  final String filter;
  const SubjectsFilterChangedEvent(this.filter);
  @override
  List<Object?> get props => [filter];
}

class SubjectsSearchChangedEvent extends SubjectsEvent {
  final String query;
  const SubjectsSearchChangedEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class SubjectsViewToggledEvent extends SubjectsEvent {
  const SubjectsViewToggledEvent();
}

class SubjectsFavoriteToggledEvent extends SubjectsEvent {
  final String subjectId;
  const SubjectsFavoriteToggledEvent(this.subjectId);
  @override
  List<Object?> get props => [subjectId];
}
