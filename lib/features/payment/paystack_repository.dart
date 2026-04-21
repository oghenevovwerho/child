import 'package:child/features/payment/payment_models.dart';
import 'package:dio/dio.dart';

class PaystackRepository {
  static const String _baseUrl = 'https://api.paystack.co';

  final Dio _dio;

  PaystackRepository({required String secretKey})
    : _dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          headers: {
            'Authorization': 'Bearer $secretKey',
            'Content-Type': 'application/json',
          },
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      ) {
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true, error: true),
    );
  }

  // ---------------------------------------------------------------------------
  // Transaction: Initialize
  // ---------------------------------------------------------------------------
  // Future<Map<String, dynamic>> initializeTransaction({
  //   required String email,
  //   required int amount,
  //   required String currency,
  //   required String reference,
  //   List<String>? channels,
  //   String? callbackUrl,
  //   Map<String, dynamic>? metadata,
  // }) async {
  //   final response = await _dio.post<Map<String, dynamic>>(
  //     '/transaction/initialize',
  //     data: {
  //       'email': email,
  //       'amount': amount,
  //       'currency': currency,
  //       'reference': reference,
  //       'channels': ?channels,
  //       'callback_url': ?callbackUrl,
  //       'metadata': ?metadata,
  //     },
  //   );
  //   return response.data ?? {};
  // }

  // ---------------------------------------------------------------------------
  // Transaction: Verify
  // ---------------------------------------------------------------------------
  Future<TransactionVerification> verifyTransaction(String reference) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/transaction/verify/$reference',
    );
    return TransactionVerification.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Create (direct charge — all channels)
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> createCharge(ChargeRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/charge',
      data: request.toJson(),
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Submit PIN
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> submitPin(SubmitPinRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/charge/submit_pin',
      data: request.toJson(),
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Submit OTP
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> submitOtp(SubmitOtpRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/charge/submit_otp',
      data: request.toJson(),
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Submit Birthday
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> submitBirthday(SubmitBirthdayRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/charge/submit_birthday',
      data: request.toJson(),
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Submit Phone
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> submitPhone(SubmitPhoneRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/charge/submit_phone',
      data: request.toJson(),
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Submit Address
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> submitAddress(SubmitAddressRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/charge/submit_address',
      data: request.toJson(),
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Charge: Check pending charge
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> checkPendingCharge(String reference) async {
    final response = await _dio.get<Map<String, dynamic>>('/charge/$reference');
    return ChargeResponse.fromJson(response.data ?? {});
  }

  // ---------------------------------------------------------------------------
  // Banks: List
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> listBanks({
    String country = 'nigeria',
    bool useCursor = false,
    int perPage = 100,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/bank',
      queryParameters: {
        'country': country,
        'use_cursor': useCursor,
        'perPage': perPage,
      },
    );
    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  // ---------------------------------------------------------------------------
  // Resolve Account Number
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> resolveAccountNumber({
    required String accountNumber,
    required String bankCode,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/bank/resolve',
      queryParameters: {'account_number': accountNumber, 'bank_code': bankCode},
    );
    return response.data ?? {};
  }

  // ---------------------------------------------------------------------------
  // Charge: Tokenize (Apple Pay / saved card charge)
  // ---------------------------------------------------------------------------
  Future<ChargeResponse> chargeWithAuthorization({
    required String authorizationCode,
    required String email,
    required num amount,
    required String currency,
    required String reference,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/transaction/charge_authorization',
      data: {
        'authorization_code': authorizationCode,
        'email': email,
        'amount': amount,
        'currency': currency,
        'reference': reference,
      },
    );
    return ChargeResponse.fromJson(response.data ?? {});
  }
}
