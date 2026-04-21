import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

// ── Response wrapper ──────────────────────────────────────────────────────────

class ApiResult<T> {
  const ApiResult.success(this.data)
      : error = null,
        statusCode = 200;
  const ApiResult.failure(this.error, {this.statusCode = 0}) : data = null;

  final T? data;
  final String? error;
  final int statusCode;

  bool get isSuccess => error == null;
}

// ── API Service ───────────────────────────────────────────────────────────────

class ApiService {
  ApiService._internal();
  static final ApiService instance = ApiService._internal();
  factory ApiService() => instance;

  static const _baseUrl = 'https://api.child.app/v1';
  static const _connectTimeoutMs = 10000;
  static const _receiveTimeoutMs = 15000;

  late final Dio _dio = _buildDio();

  // ── Auth token (set after login) ────────────────────────────────────────

  String? _accessToken;

  void setToken(String token) {
    _accessToken = token;
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    _accessToken = null;
    _dio.options.headers.remove('Authorization');
  }

  // ── Build Dio instance ──────────────────────────────────────────────────

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout:
            const Duration(milliseconds: _connectTimeoutMs),
        receiveTimeout:
            const Duration(milliseconds: _receiveTimeoutMs),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-App-Version': '1.0.0',
          'X-Platform': defaultTargetPlatform.name,
        },
        validateStatus: (status) =>
            status != null && status >= 200 && status < 500,
      ),
    );

    dio.interceptors.addAll([
      _LoggingInterceptor(),
      _AuthInterceptor(this),
      _RetryInterceptor(dio),
    ]);

    return dio;
  }

  // ── Auth endpoints ──────────────────────────────────────────────────────

  Future<ApiResult<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    return _post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<ApiResult<Map<String, dynamic>>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    return _post('/auth/register', data: {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
  }

  Future<ApiResult<Map<String, dynamic>>> refreshToken(
      String refreshToken) async {
    return _post('/auth/refresh', data: {'refresh_token': refreshToken});
  }

  Future<ApiResult<void>> logout() async {
    return _post('/auth/logout', data: {});
  }

  Future<ApiResult<Map<String, dynamic>>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return _post('/auth/change-password', data: {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
  }

  Future<ApiResult<Map<String, dynamic>>> verifyEmail(
      String code) async {
    return _post('/auth/verify-email', data: {'code': code});
  }

  Future<ApiResult<Map<String, dynamic>>> verifyPhone(
      String code) async {
    return _post('/auth/verify-phone', data: {'code': code});
  }

  Future<ApiResult<Map<String, dynamic>>> toggle2FA(
      bool enable) async {
    return _post('/auth/2fa', data: {'enabled': enable});
  }

  Future<ApiResult<Map<String, dynamic>>> toggleBiometric(
      bool enable) async {
    return _post('/auth/biometric', data: {'enabled': enable});
  }

  // ── Profile endpoints ───────────────────────────────────────────────────

  Future<ApiResult<Map<String, dynamic>>> getProfile() async {
    return _get('/profile');
  }

  Future<ApiResult<Map<String, dynamic>>> updateProfile({
    required Map<String, dynamic> updates,
  }) async {
    return _patch('/profile', data: updates);
  }

  Future<ApiResult<void>> deleteAccount() async {
    return _delete('/profile');
  }

  // ── School endpoints ────────────────────────────────────────────────────

  Future<ApiResult<Map<String, dynamic>>> getSchool(
      String schoolId) async {
    return _get('/schools/$schoolId');
  }

  Future<ApiResult<List<dynamic>>> getSchoolChildren(
      String schoolId) async {
    return _getList('/schools/$schoolId/children');
  }

  Future<ApiResult<Map<String, dynamic>>> getAcademicCalendar(
      String schoolId) async {
    return _get('/schools/$schoolId/calendar');
  }

  // ── Children endpoints ──────────────────────────────────────────────────

  Future<ApiResult<List<dynamic>>> getChildren() async {
    return _getList('/children');
  }

  Future<ApiResult<Map<String, dynamic>>> getChild(
      String childId) async {
    return _get('/children/$childId');
  }

  Future<ApiResult<Map<String, dynamic>>> getChildResults(
      String childId) async {
    return _get('/children/$childId/results');
  }

  Future<ApiResult<Map<String, dynamic>>> getChildAttendance(
      String childId) async {
    return _get('/children/$childId/attendance');
  }

  Future<ApiResult<void>> unlinkChild(String childId) async {
    return _delete('/children/$childId');
  }

  // ── Wallet & Transaction endpoints ─────────────────────────────────────

  Future<ApiResult<Map<String, dynamic>>> getWalletBalance() async {
    return _get('/wallet/balance');
  }

  Future<ApiResult<Map<String, dynamic>>> initTopUp({
    required double amount,
    required String paymentMethod,
  }) async {
    return _post('/wallet/topup', data: {
      'amount': amount,
      'payment_method': paymentMethod,
    });
  }

  Future<ApiResult<Map<String, dynamic>>> initiateWithdrawal({
    required double amount,
    required String bankAccountId,
  }) async {
    return _post('/wallet/withdraw', data: {
      'amount': amount,
      'bank_account_id': bankAccountId,
    });
  }

  Future<ApiResult<List<dynamic>>> getTransactions({
    String? childId,
    String? category,
    String? type,
    int page = 1,
    int perPage = 20,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (childId != null) 'child_id': childId,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
    };
    return _getList('/transactions', queryParams: params);
  }

  Future<ApiResult<Map<String, dynamic>>> getTransactionReceipt(
      String txId) async {
    return _get('/transactions/$txId/receipt');
  }

  Future<ApiResult<List<dynamic>>> getLinkedCards() async {
    return _getList('/wallet/cards');
  }

  Future<ApiResult<List<dynamic>>> getLinkedBanks() async {
    return _getList('/wallet/banks');
  }

  // ── Notifications endpoints ─────────────────────────────────────────────

  Future<ApiResult<List<dynamic>>> getNotifications({
    String? category,
    int page = 1,
  }) async {
    return _getList('/notifications', queryParams: {
      'page': page,
      if (category != null && category != 'all') 'category': category,
    });
  }

  Future<ApiResult<void>> markNotificationRead(String id) async {
    return _patch('/notifications/$id/read', data: {});
  }

  Future<ApiResult<void>> markAllNotificationsRead() async {
    return _post('/notifications/read-all', data: {});
  }

  Future<ApiResult<Map<String, dynamic>>> updateNotificationSettings(
      Map<String, dynamic> settings) async {
    return _patch('/settings/notifications', data: settings);
  }

  // ── Generic HTTP helpers ────────────────────────────────────────────────

  Future<ApiResult<Map<String, dynamic>>> _get(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParams,
      );
      if (res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300) {
        return ApiResult.success(res.data ?? {});
      }
      return ApiResult.failure(
        _extractError(res.data),
        statusCode: res.statusCode ?? 0,
      );
    } on DioException catch (e) {
      return ApiResult.failure(_dioError(e));
    } catch (e) {
      return ApiResult.failure(e.toString());
    }
  }

  Future<ApiResult<List<dynamic>>> _getList(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParams,
      );
      if (res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300) {
        final data = res.data?['data'] ?? res.data?['items'] ?? [];
        return ApiResult.success(data as List<dynamic>);
      }
      return ApiResult.failure(
        _extractError(res.data),
        statusCode: res.statusCode ?? 0,
      );
    } on DioException catch (e) {
      return ApiResult.failure(_dioError(e));
    } catch (e) {
      return ApiResult.failure(e.toString());
    }
  }

  Future<ApiResult<Map<String, dynamic>>> _post(
    String path, {
    required Map<String, dynamic> data,
  }) async {
    try {
      final res =
          await _dio.post<Map<String, dynamic>>(path, data: data);
      if (res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300) {
        return ApiResult.success(res.data ?? {});
      }
      return ApiResult.failure(
        _extractError(res.data),
        statusCode: res.statusCode ?? 0,
      );
    } on DioException catch (e) {
      return ApiResult.failure(_dioError(e));
    } catch (e) {
      return ApiResult.failure(e.toString());
    }
  }

  Future<ApiResult<Map<String, dynamic>>> _patch(
    String path, {
    required Map<String, dynamic> data,
  }) async {
    try {
      final res =
          await _dio.patch<Map<String, dynamic>>(path, data: data);
      if (res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300) {
        return ApiResult.success(res.data ?? {});
      }
      return ApiResult.failure(
        _extractError(res.data),
        statusCode: res.statusCode ?? 0,
      );
    } on DioException catch (e) {
      return ApiResult.failure(_dioError(e));
    } catch (e) {
      return ApiResult.failure(e.toString());
    }
  }

  Future<ApiResult<void>> _delete(String path) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(path);
      if (res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300) {
        return const ApiResult.success(null);
      }
      return ApiResult.failure(
        _extractError(res.data),
        statusCode: res.statusCode ?? 0,
      );
    } on DioException catch (e) {
      return ApiResult.failure(_dioError(e));
    } catch (e) {
      return ApiResult.failure(e.toString());
    }
  }

  // ── Error helpers ───────────────────────────────────────────────────────

  String _extractError(Map<String, dynamic>? data) {
    if (data == null) return 'Unknown error';
    return (data['message'] as String?) ??
        (data['error'] as String?) ??
        'Request failed';
  }

  String _dioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out. Please check your internet.';
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond.';
      case DioExceptionType.badResponse:
        return _extractError(
            e.response?.data as Map<String, dynamic>?);
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return e.message ?? 'Network error occurred.';
    }
  }
}

// ── Logging Interceptor ───────────────────────────────────────────────────────

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('→ ${options.method} ${options.uri}');
    }
    handler.next(options);
  }

  @override
  void onResponse(
      Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
          '← ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('✗ ${err.type.name} ${err.requestOptions.uri}');
    }
    handler.next(err);
  }
}

// ── Auth Interceptor (attaches bearer token) ──────────────────────────────────

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._service);
  final ApiService _service;

  // Paths that don't need auth
  static const _publicPaths = [
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
  ];

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) {
    final isPublic =
        _publicPaths.any((p) => options.path.startsWith(p));
    if (!isPublic && _service._accessToken != null) {
      options.headers['Authorization'] =
          'Bearer ${_service._accessToken}';
    }
    handler.next(options);
  }
}

// ── Retry Interceptor (retries once on 5xx) ───────────────────────────────────

class _RetryInterceptor extends Interceptor {
  _RetryInterceptor(this._dio);
  final Dio _dio;
  static const _maxRetries = 1;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    final options = err.requestOptions;
    final retryCount = options.extra['retryCount'] as int? ?? 0;

    final shouldRetry =
        (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            (response != null && response.statusCode != null &&
                response.statusCode! >= 500)) &&
            retryCount < _maxRetries;

    if (shouldRetry) {
      options.extra['retryCount'] = retryCount + 1;
      await Future.delayed(
          Duration(milliseconds: 500 * (retryCount + 1)));
      try {
        final retried = await _dio.fetch(options);
        handler.resolve(retried);
        return;
      } on DioException catch (retryErr) {
        handler.next(retryErr);
        return;
      }
    }

    handler.next(err);
  }
}
