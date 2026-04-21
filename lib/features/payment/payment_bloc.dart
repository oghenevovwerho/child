import 'package:child/core/utils/helpers.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:child/features/payment/paystack_repository.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

// ---------------------------------------------------------------------------
// EVENTS
// ---------------------------------------------------------------------------
abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class PaymentBanksRequested extends PaymentEvent {
  final String country;

  const PaymentBanksRequested({this.country = 'nigeria'});

  @override
  List<Object?> get props => [country];
}

class PaymentInitiated extends PaymentEvent {
  final PaymentChannel channel;
  final CardDetails? card;
  final BankDetails? bank;
  final UssdDetails? ussd;
  final MobileMoneyDetails? mobileMoney;
  final QrDetails? qr;
  final BankTransferDetails? bankTransfer;
  final EftDetails? eft;
  final SavedCard? savedCard;
  final num amount;

  const PaymentInitiated({
    required this.channel,
    required this.amount,
    this.card,
    this.bank,
    this.ussd,
    this.mobileMoney,
    this.qr,
    this.bankTransfer,
    this.eft,
    this.savedCard,
  });

  @override
  List<Object?> get props => [channel, amount];
}

class PaymentPinSubmitted extends PaymentEvent {
  final String pin;

  const PaymentPinSubmitted(this.pin);

  @override
  List<Object?> get props => [pin];
}

class PaymentOtpSubmitted extends PaymentEvent {
  final String otp;

  const PaymentOtpSubmitted(this.otp);

  @override
  List<Object?> get props => [otp];
}

class PaymentBirthdaySubmitted extends PaymentEvent {
  final String birthday;

  const PaymentBirthdaySubmitted(this.birthday);

  @override
  List<Object?> get props => [birthday];
}

class PaymentPhoneSubmitted extends PaymentEvent {
  final String phone;

  const PaymentPhoneSubmitted(this.phone);

  @override
  List<Object?> get props => [phone];
}

class PaymentAddressSubmitted extends PaymentEvent {
  final String address, city, state, zipcode;

  const PaymentAddressSubmitted({
    required this.address,
    required this.city,
    required this.state,
    required this.zipcode,
  });

  @override
  List<Object?> get props => [address, city, state, zipcode];
}

class PaymentVerificationRequested extends PaymentEvent {
  final String reference;

  const PaymentVerificationRequested(this.reference);

  @override
  List<Object?> get props => [reference];
}

class PaymentPolled extends PaymentEvent {
  final String reference;

  const PaymentPolled(this.reference);

  @override
  List<Object?> get props => [reference];
}

class PaymentReset extends PaymentEvent {
  const PaymentReset();
}

// ---------------------------------------------------------------------------
// STATES
// ---------------------------------------------------------------------------
abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  String toString() {
    return props.join("\n");
  }

  @override
  List<Object?> get props => [];
}

class PaymentIdle extends PaymentState {
  final List<PayStackBank> banks;
  final bool banksLoading;
  final String? banksError;

  const PaymentIdle({
    this.banks = const [],
    this.banksLoading = false,
    this.banksError,
  });

  PaymentIdle copyWith({
    List<PayStackBank>? banks,
    bool? banksLoading,
    String? banksError,
  }) => PaymentIdle(
    banks: banks ?? this.banks,
    banksLoading: banksLoading ?? this.banksLoading,
    banksError: banksError ?? this.banksError,
  );

  @override
  List<Object?> get props => [banks, banksLoading, banksError];
}

class PaymentLoading extends PaymentState {
  final String? message;

  const PaymentLoading({this.message});

  @override
  List<Object?> get props => [message];
}

class PaymentRequiresPin extends PaymentState {
  final String reference, message;

  const PaymentRequiresPin({required this.reference, required this.message});

  @override
  List<Object?> get props => [reference, message];
}

class PaymentRequiresOtp extends PaymentState {
  final String reference, message;

  const PaymentRequiresOtp({required this.reference, required this.message});

  @override
  List<Object?> get props => [reference, message];
}

class PaymentRequiresBirthday extends PaymentState {
  final String reference, message;

  const PaymentRequiresBirthday({
    required this.reference,
    required this.message,
  });

  @override
  List<Object?> get props => [reference, message];
}

class PaymentRequiresPhone extends PaymentState {
  final String reference, message;

  const PaymentRequiresPhone({required this.reference, required this.message});

  @override
  List<Object?> get props => [reference, message];
}

class PaymentRequiresAddress extends PaymentState {
  final String reference, message;

  const PaymentRequiresAddress({
    required this.reference,
    required this.message,
  });

  @override
  List<Object?> get props => [reference, message];
}

class PaymentOffline extends PaymentState {
  final ChargeResponse chargeResponse;

  const PaymentOffline({required this.chargeResponse});

  @override
  List<Object?> get props => [
    chargeResponse.reference,
    chargeResponse.displayText,
    chargeResponse.ussdCode,
    chargeResponse.accountNumber,
  ];
}

class PaymentSuccess extends PaymentState {
  final String reference, message;
  final TransactionVerification? verification;

  const PaymentSuccess({
    required this.reference,
    required this.message,
    this.verification,
  });

  @override
  List<Object?> get props => [reference, message];
}

class PaymentFailure extends PaymentState {
  final String message;
  final String? reference;

  const PaymentFailure({required this.message, this.reference});

  @override
  List<Object?> get props => [message, reference];
}

// ---------------------------------------------------------------------------
// BLOC
// ---------------------------------------------------------------------------
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaystackRepository repository;
  String? _currentReference;

  PaymentBloc({required this.repository}) : super(const PaymentIdle()) {
    on<PaymentBanksRequested>(_onBanksRequested);
    on<PaymentInitiated>(_onInitiated);
    on<PaymentPinSubmitted>(_onPinSubmitted);
    on<PaymentOtpSubmitted>(_onOtpSubmitted);
    on<PaymentBirthdaySubmitted>(_onBirthdaySubmitted);
    on<PaymentPhoneSubmitted>(_onPhoneSubmitted);
    on<PaymentAddressSubmitted>(_onAddressSubmitted);
    on<PaymentVerificationRequested>(_onVerification);
    on<PaymentPolled>(_onPolled);
    on<PaymentReset>(_onReset);
  }

  Future<void> _onBanksRequested(
    PaymentBanksRequested event,
    Emitter<PaymentState> emit,
  ) async {
    final current = state is PaymentIdle
        ? state as PaymentIdle
        : const PaymentIdle();
    try {
      //For now i don't think there's need to actually fetch banks
      //emit(current.copyWith(banksLoading: true));
      // final raw = await repository.listBanks(country: event.country);
      // final banks = raw
      //     .map((b) => PayStackBank.fromJson(b))
      //     .where((b) => b.code.isNotEmpty)
      //     .toList();
      emit(current.copyWith(banks: [], banksLoading: false));
    } catch (e) {
      emit(
        current.copyWith(
          banksLoading: false,
          banksError: 'Could not load banks. Using defaults.',
        ),
      );
    }
  }

  Future<void> _onInitiated(
    PaymentInitiated event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoading(message: 'Initiating payment...'));
    try {
      final ref = const Uuid().v7();
      _currentReference = ref;
      final customerEmail = generateRandomEmail();

      ChargeResponse response;
      if (event.savedCard != null) {
        response = await repository.chargeWithAuthorization(
          authorizationCode: event.savedCard!.authorizationCode,
          email: customerEmail,
          amount: event.amount,
          currency: "NGN",
          reference: ref,
        );
      } else {
        response = await repository.createCharge(
          ChargeRequest(
            email: customerEmail,
            amount: event.amount,
            currency: "NGN",
            reference: ref,
            channel: event.channel,
            card: event.card,
            bank: event.bank,
            ussd: event.ussd,
            mobileMoney: event.mobileMoney,
            qr: event.qr,
            bankTransfer: event.bankTransfer,
            eft: event.eft,
          ),
        );
      }
      _handleChargeResponse(response, emit);
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onPinSubmitted(
    PaymentPinSubmitted event,
    Emitter<PaymentState> emit,
  ) async {
    if (_currentReference == null) return;
    emit(const PaymentLoading(message: 'Verifying PIN...'));
    try {
      final r = await repository.submitPin(
        SubmitPinRequest(reference: _currentReference!, pin: event.pin),
      );
      _handleChargeResponse(r, emit);
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onOtpSubmitted(
    PaymentOtpSubmitted event,
    Emitter<PaymentState> emit,
  ) async {
    if (_currentReference == null) return;
    emit(const PaymentLoading(message: 'Verifying OTP...'));
    try {
      final r = await repository.submitOtp(
        SubmitOtpRequest(reference: _currentReference!, otp: event.otp),
      );
      _handleChargeResponse(r, emit);
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onBirthdaySubmitted(
    PaymentBirthdaySubmitted event,
    Emitter<PaymentState> emit,
  ) async {
    if (_currentReference == null) return;
    emit(const PaymentLoading(message: 'Verifying...'));
    try {
      final r = await repository.submitBirthday(
        SubmitBirthdayRequest(
          reference: _currentReference!,
          birthday: event.birthday,
        ),
      );
      _handleChargeResponse(r, emit);
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onPhoneSubmitted(
    PaymentPhoneSubmitted event,
    Emitter<PaymentState> emit,
  ) async {
    if (_currentReference == null) return;
    emit(const PaymentLoading(message: 'Sending...'));
    try {
      final r = await repository.submitPhone(
        SubmitPhoneRequest(reference: _currentReference!, phone: event.phone),
      );
      _handleChargeResponse(r, emit);
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onAddressSubmitted(
    PaymentAddressSubmitted event,
    Emitter<PaymentState> emit,
  ) async {
    if (_currentReference == null) return;
    emit(const PaymentLoading(message: 'Submitting address...'));
    try {
      final r = await repository.submitAddress(
        SubmitAddressRequest(
          reference: _currentReference!,
          address: event.address,
          city: event.city,
          state: event.state,
          zipcode: event.zipcode,
        ),
      );
      _handleChargeResponse(r, emit);
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onVerification(
    PaymentVerificationRequested event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoading(message: 'Verifying payment...'));
    try {
      final v = await repository.verifyTransaction(event.reference);
      if (v.isSuccess) {
        emit(
          PaymentSuccess(
            reference: v.reference,
            message: 'Payment verified!',
            verification: v,
          ),
        );
      } else {
        emit(
          PaymentFailure(
            message: 'Status: ${v.txStatus}',
            reference: v.reference,
          ),
        );
      }
    } catch (e) {
      emit(PaymentFailure(message: _friendlyError(e)));
    }
  }

  Future<void> _onPolled(
    PaymentPolled event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      final r = await repository.checkPendingCharge(event.reference);
      _handleChargeResponse(r, emit);
    } catch (_) {}
  }

  void _onReset(PaymentReset event, Emitter<PaymentState> emit) {
    _currentReference = null;
    emit(const PaymentIdle());
  }

  void _handleChargeResponse(
    ChargeResponse chargeResponse,
    Emitter<PaymentState> emit,
  ) {
    if (!chargeResponse.status &&
        chargeResponse.chargeStatus != ChargeStatus.success) {
      emit(
        PaymentFailure(
          message: chargeResponse.message.isNotEmpty
              ? chargeResponse.message
              : 'Payment failed',
        ),
      );
      return;
    }
    switch (chargeResponse.chargeStatus) {
      case ChargeStatus.success:
        emit(
          PaymentSuccess(
            reference: chargeResponse.reference,
            message: chargeResponse.message,
          ),
        );
      case ChargeStatus.sendPin:
        emit(
          PaymentRequiresPin(
            reference: chargeResponse.reference,
            message: chargeResponse.displayText ?? 'Enter your card PIN',
          ),
        );
      case ChargeStatus.sendOtp:
        emit(
          PaymentRequiresOtp(
            reference: chargeResponse.reference,
            message:
                chargeResponse.displayText ??
                'Enter the OTP sent to your phone',
          ),
        );
      case ChargeStatus.sendBirthday:
        emit(
          PaymentRequiresBirthday(
            reference: chargeResponse.reference,
            message: chargeResponse.displayText ?? 'Enter your date of birth',
          ),
        );
      case ChargeStatus.sendPhone:
        emit(
          PaymentRequiresPhone(
            reference: chargeResponse.reference,
            message: chargeResponse.displayText ?? 'Enter your phone number',
          ),
        );
      case ChargeStatus.sendAddress:
        emit(
          PaymentRequiresAddress(
            reference: chargeResponse.reference,
            message: chargeResponse.displayText ?? 'Enter your billing address',
          ),
        );
      case ChargeStatus.payOffline:
        emit(PaymentOffline(chargeResponse: chargeResponse));
      case ChargeStatus.failed:
        emit(
          PaymentFailure(
            message: chargeResponse.displayText ?? chargeResponse.message,
            reference: chargeResponse.reference,
          ),
        );
      case ChargeStatus.pending:
      case ChargeStatus.abandoned:
        emit(PaymentOffline(chargeResponse: chargeResponse));
    }
  }

  String _friendlyError(Object e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return "Internet connection "
            "could not be established. This is usually "
            "due to a local "
            "network issue. Check your data or Wi-Fi "
            "settings and try again. If on a public "
            "network, you might need to sign in first.";
      }
      final json = e.response?.data;
      if (json is Map<String, dynamic>) {
        if (json['data'] != null && json['data']['message'] != null) {
          return json['data']['message'];
        }
        return json['message'] as String? ?? 'Network error. Please try again.';
      }
      return e.message != null
          ? 'Network error: ${e.message}'
          : "Internet connection "
                "could not be established. This is usually "
                "due to a local "
                "network issue. Check your data or Wi-Fi "
                "settings and try again. If on a public "
                "network, you might need to sign in first.";
    }
    return e.toString();
  }
}
