import 'package:child/features/payment/payment_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeeItemEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SelectFeeItem extends FeeItemEvent {
  final FeeLineItem feeItem;

  SelectFeeItem({required this.feeItem});
}

class FeeItemState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FeeItemBloc extends Bloc<FeeItemEvent, FeeLineItem> {
  FeeItemBloc(super.initialState) {
    on<SelectFeeItem>((event, state) {
      state(event.feeItem);
    });
  }
}
