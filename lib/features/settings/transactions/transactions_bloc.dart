import 'package:child/features/settings/bloc/data.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Events
sealed class TransactionsEvent extends Equatable {
  const TransactionsEvent();
  @override
  List<Object?> get props => [];
}

final class TransactionsLoaded extends TransactionsEvent {
  const TransactionsLoaded();
}

final class TransactionFilterChanged extends TransactionsEvent {
  const TransactionFilterChanged(this.childId);
  final String? childId;
  @override
  List<Object?> get props => [childId];
}

final class TransactionCategoryFilterChanged extends TransactionsEvent {
  const TransactionCategoryFilterChanged(this.category);
  final TransactionCategory? category;
  @override
  List<Object?> get props => [category];
}

final class TransactionTypeFilterChanged extends TransactionsEvent {
  const TransactionTypeFilterChanged(this.type);
  final TransactionType? type;
  @override
  List<Object?> get props => [type];
}

final class TransactionSearchChanged extends TransactionsEvent {
  const TransactionSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

// State
final class TransactionsState extends Equatable {
  TransactionsState({
    List<TransactionModel>? all,
    List<TransactionModel>? filtered,
    this.selectedChildId,
    this.selectedCategory,
    this.selectedType,
    this.searchQuery = '',
    this.isLoading = false,
  }) : filtered = filtered ?? DummyData.transactions,
       all = all ?? DummyData.transactions;

  final List<TransactionModel> all;
  final List<TransactionModel> filtered;
  final String? selectedChildId;
  final TransactionCategory? selectedCategory;
  final TransactionType? selectedType;
  final String searchQuery;
  final bool isLoading;

  double get totalDebit => all
      .where((t) => t.type == TransactionType.debit)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalCredit => all
      .where((t) => t.type == TransactionType.credit)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalCredit - totalDebit;

  TransactionsState copyWith({
    List<TransactionModel>? all,
    List<TransactionModel>? filtered,
    String? selectedChildId,
    TransactionCategory? selectedCategory,
    TransactionType? selectedType,
    String? searchQuery,
    bool? isLoading,
    bool clearChildFilter = false,
    bool clearCategoryFilter = false,
    bool clearTypeFilter = false,
  }) {
    return TransactionsState(
      all: all ?? this.all,
      filtered: filtered ?? this.filtered,
      selectedChildId: clearChildFilter
          ? null
          : (selectedChildId ?? this.selectedChildId),
      selectedCategory: clearCategoryFilter
          ? null
          : (selectedCategory ?? this.selectedCategory),
      selectedType: clearTypeFilter
          ? null
          : (selectedType ?? this.selectedType),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
    filtered,
    selectedChildId,
    selectedCategory,
    selectedType,
    searchQuery,
    isLoading,
  ];
}

// Bloc
class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc() : super(TransactionsState()) {
    on<TransactionsLoaded>(_onLoad);
    on<TransactionFilterChanged>(_onChildFilter);
    on<TransactionCategoryFilterChanged>(_onCategoryFilter);
    on<TransactionTypeFilterChanged>(_onTypeFilter);
    on<TransactionSearchChanged>(_onSearch);
    add(const TransactionsLoaded());
  }

  Future<void> _onLoad(
    TransactionsLoaded _,
    Emitter<TransactionsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    await Future.delayed(const Duration(milliseconds: 400));
    emit(state.copyWith(isLoading: false));
  }

  void _onChildFilter(
    TransactionFilterChanged e,
    Emitter<TransactionsState> emit,
  ) {
    final next = state.copyWith(
      selectedChildId: e.childId,
      clearChildFilter: e.childId == null,
    );
    emit(next.copyWith(filtered: _applyFilters(next)));
  }

  void _onCategoryFilter(
    TransactionCategoryFilterChanged e,
    Emitter<TransactionsState> emit,
  ) {
    final next = state.copyWith(
      selectedCategory: e.category,
      clearCategoryFilter: e.category == null,
    );
    emit(next.copyWith(filtered: _applyFilters(next)));
  }

  void _onTypeFilter(
    TransactionTypeFilterChanged e,
    Emitter<TransactionsState> emit,
  ) {
    final next = state.copyWith(
      selectedType: e.type,
      clearTypeFilter: e.type == null,
    );
    emit(next.copyWith(filtered: _applyFilters(next)));
  }

  void _onSearch(TransactionSearchChanged e, Emitter<TransactionsState> emit) {
    final next = state.copyWith(searchQuery: e.query);
    emit(next.copyWith(filtered: _applyFilters(next)));
  }

  List<TransactionModel> _applyFilters(TransactionsState s) {
    return s.all.where((t) {
      if (s.selectedChildId != null && t.childId != s.selectedChildId) {
        return false;
      }
      if (s.selectedCategory != null && t.category != s.selectedCategory) {
        return false;
      }
      if (s.selectedType != null && t.type != s.selectedType) {
        return false;
      }
      if (s.searchQuery.isNotEmpty &&
          !t.title.toLowerCase().contains(s.searchQuery.toLowerCase()) &&
          !t.description.toLowerCase().contains(s.searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }
}
