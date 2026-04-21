import 'package:child/features/settings/bloc/data.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Events
sealed class SchoolEvent extends Equatable {
  const SchoolEvent();

  @override
  List<Object?> get props => [];
}

final class SchoolLoaded extends SchoolEvent {
  const SchoolLoaded();
}

// State
final class SchoolState extends Equatable {
  const SchoolState({
    this.school = DummyData.school,
    this.children = DummyData.children,
    this.isLoading = false,
  });

  final SchoolModel school;
  final List<ChildModel> children;
  final bool isLoading;

  @override
  List<Object?> get props => [school, children, isLoading];
}

// Bloc
class SchoolBloc extends Bloc<SchoolEvent, SchoolState> {
  SchoolBloc() : super(const SchoolState()) {
    on<SchoolLoaded>(_onLoad);
    add(const SchoolLoaded());
  }

  Future<void> _onLoad(SchoolLoaded _, Emitter<SchoolState> emit) async {
    emit(const SchoolState(isLoading: true));
    await Future.delayed(const Duration(milliseconds: 500));
    emit(const SchoolState(isLoading: false));
  }
}
