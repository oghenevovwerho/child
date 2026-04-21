import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:child/core/utils/app_models.dart';

// Events
abstract class SubjectsEvent extends Equatable {
  const SubjectsEvent();

  @override
  List<Object?> get props => [];
}

class SubjectsLoaded extends SubjectsEvent {
  const SubjectsLoaded();
}

// States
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

class SubjectsSuccess extends SubjectsState {
  final List<Subject> subjects;
  const SubjectsSuccess({required this.subjects});

  @override
  List<Object?> get props => [subjects];
}

class SubjectsError extends SubjectsState {
  final String message;
  const SubjectsError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class SubjectsBloc extends Bloc<SubjectsEvent, SubjectsState> {
  SubjectsBloc() : super(const SubjectsInitial()) {
    on<SubjectsLoaded>(_onLoaded);
  }

  Future<void> _onLoaded(
    SubjectsLoaded event,
    Emitter<SubjectsState> emit,
  ) async {
    emit(const SubjectsLoading());
    await Future.delayed(const Duration(milliseconds: 1000));
    emit(SubjectsSuccess(subjects: DummyData.subjects));
  }
}
