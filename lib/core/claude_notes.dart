// ignore_for_file: avoid_print
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:child/core/utils/extensions.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

//https://image.shutterstock.com/image-photo/sign-written-succession-planning-group-260nw-2629334035.jpg

//cthU1XOETgmP3Zh87Aa7wQ:APA91bFmhSkMw68gjcTBRpt7bpxewXSrGvjOxC5OsQfvQdLT3C5MwweQAOr1BAsdrKw6axqUx5wNA5i6iDbXi7fSqBeBnl7kE0dx84PG8xwvx6z0INzzPEU

// ─────────────────────────────────────────────────────────────────────────────
// HOW TO USE
// ─────────────────────────────────────────────────────────────────────────────
//
// 1. In main():
//      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//      await NotificationService.instance.initialize();
//      NotificationNavigator.instance.attach(yourGoRouter);
//      NotificationImageHelper.clearOldCache().ignore();
//
// 2. In your first screen's initState (after the router has mounted):
//      WidgetsBinding.instance.addPostFrameCallback((_) async {
//        await NotificationService.instance.requestPermissions();
//        NotificationNavigator.instance.processPendingNavigation();
//      });
//
// 3. On login — associate the FCM token with a user ID:
//      await NotificationService.instance.tokenManager
//          .uploadToken(null, userId: 'user_abc');
//
// 4. On logout — deregister so the user stops receiving pushes:
//      await NotificationService.instance.tokenManager
//          .deregisterToken(userId: 'user_abc');
//
// 5. Show a local notification manually:
//      await NotificationService.instance.showNotification(
//        id: 1,
//        title: 'Hello',
//        body: 'Tap to open order',
//        payload: const NotificationPayload(route: '/orders/42'),
//        imageUrl: 'https://example.com/image.jpg',
//        priority: NotificationPriority.high,
//      );
//
// FCM data payload keys (all optional):
//   route        → GoRouter path, e.g. /orders/42
//   routeParams  → JSON string of query params, e.g. {"tab":"tracking"}
//   title        → notification title
//   body         → notification body
//   imageUrl     → remote image URL
//   priority     → "high" | "default" | "low"
//   silent       → "true" | "false"
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// ENUMS
// ─────────────────────────────────────────────────────────────────────────────

enum NotificationPriority { high, defaultPriority, low }

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATION PAYLOAD
// ─────────────────────────────────────────────────────────────────────────────

class NotificationPayload {
  const NotificationPayload({
    this.route,
    this.routeParams,
    this.title,
    this.body,
    this.imageUrl,
    this.priority = NotificationPriority.defaultPriority,
    this.silent = false,
    this.extra,
  });

  /// GoRouter path, e.g. `/orders/42`
  final String? route;

  /// Extra query params forwarded to the route
  final Map<String, String>? routeParams;

  final String? title;
  final String? body;
  final String? imageUrl;
  final NotificationPriority priority;
  final bool silent;

  /// Any non-reserved keys from the FCM data payload
  final Map<String, dynamic>? extra;

  // ── Factories ──────────────────────────────────────────────────

  factory NotificationPayload.fromRemoteMessage(RemoteMessage message) {
    final data = message.data;
    return NotificationPayload(
      route: data['route'] as String?,
      routeParams: _parseStringMap(data['routeParams']),
      title: data['title'] as String? ?? message.notification?.title,
      body: data['body'] as String? ?? message.notification?.body,
      imageUrl: data['imageUrl'] as String?,
      priority: _parsePriority(data['priority'] as String?),
      silent: (data['silent'] as String?)?.toLowerCase() == 'true',
      extra: Map<String, dynamic>.from(data)
        ..removeWhere((k, _) => _reservedKeys.contains(k)),
    );
  }

  static NotificationPayload? fromJsonString(String raw) {
    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      return NotificationPayload(
        route: map['route'] as String?,
        routeParams: _parseStringMap(map['routeParams']),
        title: map['title'] as String?,
        body: map['body'] as String?,
        imageUrl: map['imageUrl'] as String?,
        priority: _parsePriority(map['priority'] as String?),
        silent: (map['silent'] as bool?) ?? false,
        extra: map['extra'] as Map<String, dynamic>?,
      );
    } catch (_) {
      return null;
    }
  }

  // ── Serialisation ──────────────────────────────────────────────

  String toJsonString() => json.encode({
    if (route != null) 'route': route,
    if (routeParams != null) 'routeParams': routeParams,
    if (title != null) 'title': title,
    if (body != null) 'body': body,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'priority': priority.name,
    'silent': silent,
    if (extra != null) 'extra': extra,
  });

  // ── Helpers ────────────────────────────────────────────────────

  static const _reservedKeys = {
    'route',
    'routeParams',
    'title',
    'body',
    'imageUrl',
    'priority',
    'silent',
  };

  static Map<String, String>? _parseStringMap(dynamic value) {
    if (value == null) return null;
    if (value is Map)
      return value.map((k, v) => MapEntry(k.toString(), v.toString()));
    if (value is String) {
      try {
        final decoded = json.decode(value) as Map;
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static NotificationPriority _parsePriority(String? value) {
    switch (value?.toLowerCase()) {
      case 'high':
        return NotificationPriority.high;
      case 'low':
        return NotificationPriority.low;
      default:
        return NotificationPriority.defaultPriority;
    }
  }

  @override
  String toString() =>
      'NotificationPayload(route: $route, params: $routeParams, priority: $priority)';
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATION IMAGE HELPER
// ─────────────────────────────────────────────────────────────────────────────

class NotificationImageHelper {
  NotificationImageHelper._();

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  /// Returns an [FilePathAndroidBitmap] for Android BigPicture style.
  static Future<FilePathAndroidBitmap?> fetchBigPicture(String imageUrl) async {
    try {
      final path = await _downloadImage(imageUrl);
      return path != null ? FilePathAndroidBitmap(path) : null;
    } catch (e) {
      debugPrint('[NotifImage] BigPicture error: $e');
      return null;
    }
  }

  /// Returns a [DarwinNotificationAttachment] for iOS.
  static Future<DarwinNotificationAttachment?> fetchIosAttachment(
    String imageUrl,
  ) async {
    try {
      final path = await _downloadImage(imageUrl);
      return path != null ? DarwinNotificationAttachment(path) : null;
    } catch (e) {
      debugPrint('[NotifImage] iOS attachment error: $e');
      return null;
    }
  }

  static Future<String?> _downloadImage(String imageUrl) async {
    try {
      final dir = await _cacheDir();
      final fileName =
          'notif_${imageUrl.hashCode.toRadixString(16)}${_ext(imageUrl)}';
      final file = File(p.join(dir.path, fileName));

      if (file.existsSync()) {
        final age = DateTime.now().difference(file.lastModifiedSync());
        if (age.inHours < 24) {
          debugPrint('[NotifImage] Cache hit: $fileName');
          return file.path;
        }
      }

      debugPrint('[NotifImage] Downloading: $imageUrl');
      await _dio.download(
        imageUrl,
        file.path,
        options: Options(headers: {'Accept': 'image/*'}),
      );
      return file.path;
    } on DioException catch (e) {
      debugPrint('[NotifImage] Download failed: ${e.message}');
      return null;
    }
  }

  static Future<Directory> _cacheDir() async {
    final base = await getTemporaryDirectory();
    final dir = Directory(p.join(base.path, 'notification_images'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  static String _ext(String url) {
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    for (final ext in ['.jpg', '.jpeg', '.png', '.webp', '.gif']) {
      if (path.endsWith(ext)) return ext;
    }
    return '.jpg';
  }

  /// Purge images older than [maxAge] from the cache directory.
  static Future<void> clearOldCache({
    Duration maxAge = const Duration(days: 7),
  }) async {
    try {
      final dir = await _cacheDir();
      final now = DateTime.now();
      await for (final entity in dir.list()) {
        if (entity is File &&
            now.difference(await entity.lastModified()) > maxAge) {
          await entity.delete();
        }
      }
    } catch (e) {
      debugPrint('[NotifImage] Cache clear error: $e');
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FCM TOKEN MANAGER
// ─────────────────────────────────────────────────────────────────────────────

class FcmTokenManager {
  FcmTokenManager._();

  static final FcmTokenManager instance = FcmTokenManager._();

  static const _prefKey = 'fcm_token_v1';

  late final Dio _dio;
  StreamSubscription<String>? _tokenRefreshSub;

  String? _currentToken;

  String? get currentToken => _currentToken;

  Future<void> initialize(FirebaseMessaging messaging) async {
    _dio = _buildDio();

    final prefs = await SharedPreferences.getInstance();
    _currentToken = prefs.getString(_prefKey);

    try {
      "================================".print;
      final token = await messaging.getToken();
      "================================".print;
      if (token != null) await _handleNewToken(token, prefs);
    } catch (e) {
      debugPrint('[FCMToken] Failed to get token: $e');
    }

    _tokenRefreshSub = messaging.onTokenRefresh.listen((token) async {
      debugPrint('[FCMToken] Token refreshed');
      final prefs = await SharedPreferences.getInstance();
      await _handleNewToken(token, prefs);
    });
  }

  Future<void> _handleNewToken(String token, SharedPreferences prefs) async {
    if (token == _currentToken) return;
    _currentToken = token;
    await prefs.setString(_prefKey, token);
    debugPrint('[FCMToken] New token: $token');
    await uploadToken(token);
  }

  /// Upload token to backend — call after login with [userId] to associate.
  Future<void> uploadToken(String? token, {String? userId}) async {
    final t = token ?? _currentToken;
    if (t == null) return;
    try {
      await _dio.post(
        '/devices/register',
        data: {
          'token': t,
          if (userId != null) 'userId': userId,
          'platform': defaultTargetPlatform.name.toLowerCase(),
        },
      );
      debugPrint('[FCMToken] Uploaded successfully');
    } on DioException catch (e) {
      debugPrint('[FCMToken] Upload failed: ${e.message}');
    }
  }

  /// Call on logout — stops the user from receiving notifications.
  Future<void> deregisterToken({String? userId}) async {
    final token = _currentToken;
    if (token == null) return;
    try {
      await _dio.delete(
        '/devices/deregister',
        data: {'token': token, if (userId != null) 'userId': userId},
      );
      debugPrint('[FCMToken] Deregistered');
    } on DioException catch (e) {
      debugPrint('[FCMToken] Deregister failed: ${e.message}');
    }
    _currentToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
  }

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        // Set via --dart-define=API_BASE_URL=https://api.example.com/v1
        baseUrl: const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://api.example.com/v1',
        ),
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    dio.interceptors.add(_AuthInterceptor());
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(request: true, responseBody: true, error: true),
      );
    }
    return dio;
  }

  Future<void> dispose() async => _tokenRefreshSub?.cancel();
}

/// Attach your Bearer token here. Swap the commented lines for your auth service.
class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // final token = await SecureStorage.instance.read('access_token');
    // if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 / token refresh here if needed
    handler.next(err);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATION NAVIGATOR  (GoRouter bridge)
// ─────────────────────────────────────────────────────────────────────────────

class NotificationNavigator {
  NotificationNavigator._();

  static final NotificationNavigator instance = NotificationNavigator._();

  GoRouter? _router;
  StreamSubscription<NotificationPayload>? _sub;
  NotificationPayload? _pendingPayload;

  /// Call once after creating your GoRouter, before runApp.
  void attach(GoRouter router) {
    _router = router;
    _sub?.cancel();
    _sub = NotificationService.instance.onNotificationTap.listen(
      _handlePayload,
    );
    debugPrint('[NotifNav] Attached to GoRouter');
  }

  void detach() {
    _sub?.cancel();
    _router = null;
  }

  /// Call from your root screen's initState (addPostFrameCallback) to flush
  /// any navigation that arrived before the router was ready.
  void processPendingNavigation() {
    final payload = _pendingPayload;
    _pendingPayload = null;
    if (payload != null && _router != null) _navigate(_router!, payload);
  }

  void _handlePayload(NotificationPayload payload) {
    final router = _router;
    if (router == null) {
      debugPrint('[NotifNav] Router not ready — queuing navigation');
      _pendingPayload = payload;
      return;
    }
    _navigate(router, payload);
  }

  void _navigate(GoRouter router, NotificationPayload payload) {
    final route = payload.route;
    if (route == null) {
      debugPrint('[NotifNav] No route in payload');
      return;
    }
    debugPrint('[NotifNav] Navigating to: $route');
    try {
      final params = payload.routeParams;
      if (params != null && params.isNotEmpty) {
        router.go(Uri(path: route, queryParameters: params).toString());
      } else {
        router.go(route);
      }
    } catch (e) {
      debugPrint('[NotifNav] Navigation error: $e');
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FCM BACKGROUND HANDLER  (must be top-level)
// ─────────────────────────────────────────────────────────────────────────────

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await NotificationService.instance._handleRemoteMessage(message);
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATION SERVICE  (main orchestrator)
// ─────────────────────────────────────────────────────────────────────────────

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FcmTokenManager tokenManager = FcmTokenManager.instance;

  static const _defaultChannelId = 'default_channel';
  static const _highChannelId = 'high_priority_channel';
  static const _silentChannelId = 'silent_channel';

  final _tapController = StreamController<NotificationPayload>.broadcast();

  Stream<NotificationPayload> get onNotificationTap => _tapController.stream;

  bool _initialized = false;

  // ── Init ───────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    await _setupLocalNotifications();
    await _setupFcm();
    await tokenManager.initialize(_fcm);
  }

  // ── Local notifications setup ──────────────────────────────────

  Future<void> _setupLocalNotifications() async {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher'),
      iOS: DarwinInitializationSettings(
        // Permissions are requested separately via requestPermissions()
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _local.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onLocalTap,
      onDidReceiveBackgroundNotificationResponse: _onLocalBackgroundTap,
    );

    await _createChannels();
  }

  Future<void> _createChannels() async {
    if (!Platform.isAndroid) return;
    final plugin = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    for (final ch in _channels) {
      await plugin?.createNotificationChannel(ch);
    }
  }

  static const _channels = [
    AndroidNotificationChannel(
      _defaultChannelId,
      'General Notifications',
      description: 'Default app notifications',
      importance: Importance.high, // must be high for heads-up banner
      showBadge: true,
    ),
    AndroidNotificationChannel(
      _highChannelId,
      'Important Alerts',
      description: 'High priority notifications',
      importance: Importance.high,
      showBadge: true,
      enableVibration: true,
      playSound: true,
    ),
    AndroidNotificationChannel(
      _silentChannelId,
      'Silent Updates',
      description: 'Background data sync',
      importance: Importance.min,
      showBadge: false,
      enableVibration: false,
      playSound: false,
    ),
  ];

  // ── FCM setup ─────────────────────────────────────────────────

  Future<void> _setupFcm() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_routeFromRemoteMessage);

    // Cold-start: app was fully terminated when notification was tapped
    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      // Delay so the router has time to mount before we navigate
      Future.delayed(const Duration(milliseconds: 500), () {
        _routeFromRemoteMessage(initial);
      });
    }
  }

  // ── Permissions ───────────────────────────────────────────────

  /// Returns true if permission is granted.
  /// Call from your first screen's initState (inside addPostFrameCallback).
  Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    }
    if (Platform.isAndroid) {
      final plugin = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await plugin?.requestNotificationsPermission() ?? false;
    }
    return true;
  }

  // ── Show notification ─────────────────────────────────────────

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    NotificationPayload? payload,
    String? imageUrl,
    NotificationPriority priority = NotificationPriority.defaultPriority,
    bool silent = false,
  }) async {
    final channelId = silent
        ? _silentChannelId
        : priority == NotificationPriority.high
        ? _highChannelId
        : _defaultChannelId;

    final details = NotificationDetails(
      android: await _androidDetails(channelId, imageUrl, priority, silent),
      iOS: await _iosDetails(imageUrl, silent),
    );

    await _local.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload?.toJsonString(),
    );
  }

  Future<AndroidNotificationDetails> _androidDetails(
    String channelId,
    String? imageUrl,
    NotificationPriority priority,
    bool silent,
  ) async {
    StyleInformation? style;
    if (imageUrl != null) {
      final bitmap = await NotificationImageHelper.fetchBigPicture(imageUrl);
      if (bitmap != null) style = BigPictureStyleInformation(bitmap);
    }
    return AndroidNotificationDetails(
      channelId,
      channelId == _highChannelId
          ? 'Important Alerts'
          : 'General Notifications',
      importance: silent ? Importance.min : _importance(priority),
      priority: silent ? Priority.min : _priority(priority),
      styleInformation: style,
      showWhen: true,
      enableLights: !silent,
      enableVibration: !silent,
      playSound: !silent,
    );
  }

  Future<DarwinNotificationDetails> _iosDetails(
    String? imageUrl,
    bool silent,
  ) async {
    final attachments = <DarwinNotificationAttachment>[];
    if (imageUrl != null) {
      final a = await NotificationImageHelper.fetchIosAttachment(imageUrl);
      if (a != null) attachments.add(a);
    }
    return DarwinNotificationDetails(
      presentAlert: !silent,
      presentBadge: !silent,
      presentSound: !silent,
      attachments: attachments.isNotEmpty ? attachments : null,
    );
  }

  // ── FCM message handlers ──────────────────────────────────────

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    debugPrint('[FCM] Foreground: ${message.messageId}');
    await _handleRemoteMessage(message);
  }

  Future<void> _handleRemoteMessage(RemoteMessage message) async {
    final payload = NotificationPayload.fromRemoteMessage(message);
    // We handle all notification display ourselves via flutter_local_notifications.
    // The FCM payload must be data-only (no `notification` block) to prevent
    // FCM from also displaying it, which would cause duplicates.
    await showNotification(
      id: message.messageId.hashCode,
      title: payload.title ?? 'Notification',
      body: payload.body ?? '',
      payload: payload,
      imageUrl: payload.imageUrl,
      priority: payload.priority,
      silent: payload.silent,
    );
  }

  void _routeFromRemoteMessage(RemoteMessage message) {
    final payload = NotificationPayload.fromRemoteMessage(message);
    if (payload.route != null) _tapController.add(payload);
  }

  // ── Local notification tap handlers ──────────────────────────

  void _onLocalTap(NotificationResponse response) {
    if (response.payload == null) return;
    final payload = NotificationPayload.fromJsonString(response.payload!);
    if (payload != null) _tapController.add(payload);
  }

  @pragma('vm:entry-point')
  static void _onLocalBackgroundTap(NotificationResponse response) {
    // Background taps for local notifications land here.
    // FCM background taps are handled via getInitialMessage / onMessageOpenedApp.
  }

  // ── Cancel ────────────────────────────────────────────────────

  Future<void> cancelNotification(int id) => _local.cancel(id: id);

  Future<void> cancelAll() => _local.cancelAll();

  // ── Helpers ───────────────────────────────────────────────────

  Importance _importance(NotificationPriority p) => switch (p) {
    NotificationPriority.high => Importance.high,
    NotificationPriority.low => Importance.low,
    _ => Importance.defaultImportance,
  };

  Priority _priority(NotificationPriority p) => switch (p) {
    NotificationPriority.high => Priority.high,
    NotificationPriority.low => Priority.low,
    _ => Priority.defaultPriority,
  };

  void dispose() => _tapController.close();
}
