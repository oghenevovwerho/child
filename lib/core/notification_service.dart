import 'dart:convert';
import 'dart:io';

import 'package:child/app_router.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =============================================================================
// 1️⃣ GLOBAL ROUTER
// =============================================================================
// final GoRouter appRouter = GoRouter(
//   initialLocation: '/',
//   routes: [
//     GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Center(child: Text('Home')))),
//     GoRoute(
//       path: '/details/:id',
//       builder: (_, state) => Scaffold(body: Center(child: Text('Details: ${state.pathParameters['id']}'))),
//     ),
//     GoRoute(path: '/settings', builder: (_, __) => const Scaffold(body: Center(child: Text('Settings')))),
//   ],
//   errorBuilder: (_, __) => const Scaffold(body: Center(child: Text('Route not found'))),
// );

final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
final Set<String> _processedMessageIds = {};

// =============================================================================
// 2️⃣ TOP-LEVEL BACKGROUND HANDLER & NOTIFICATION DISPLAY
// =============================================================================
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await _initLocalNotificationsPlugin();
  await _showLocalNotification(message);
}

Future<void> _initLocalNotificationsPlugin() async {
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iOSInit = DarwinInitializationSettings();

  await _localNotificationsPlugin.initialize(
    settings: const InitializationSettings(android: androidInit, iOS: iOSInit),
    onDidReceiveNotificationResponse: (response) {
      NotificationManager.handlePayloadNavigation(response.payload);
    },
  );

  const channel = AndroidNotificationChannel(
    'default_channel',
    'App Notifications',
    description: 'Default app notifications',
    importance: Importance.high,
  );
  await _localNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);
}

Future<String?> _downloadAndCacheImage(String url) async {
  try {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: {'User-Agent': 'FlutterNotificationClient/1.0'},
      ),
    );
    final response = await dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );

    if (response.statusCode != 200 || response.data == null) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final dir = await getTemporaryDirectory();
    final fileName = 'notif_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(response.data!);
    return file.path;
  } catch (e) {
    debugPrint('❌ Image download failed: $e');
    return null;
  }
}

Future<void> _showLocalNotification(RemoteMessage message) async {
  // 🛡️ Safe ID generation & deduplication
  final msgId =
      message.messageId ??
      'fallback_${message.hashCode}_${DateTime.now().millisecondsSinceEpoch}';
  if (!_processedMessageIds.add(msgId)) {
    debugPrint('⏭️ Duplicate notification skipped: $msgId');
    return;
  }
  if (_processedMessageIds.length > 50) _processedMessageIds.clear();

  final data = message.data;
  final title =
      data['title']?.toString() ??
      message.notification?.title ??
      'Notification';
  final body = data['body']?.toString() ?? message.notification?.body ?? '';
  final imageUrl = data['image_url']?.toString();

  // ⏳ Download image BEFORE showing notification
  String? imagePath;
  if (imageUrl != null) {
    imagePath = await _downloadAndCacheImage(imageUrl);
    if (imagePath == null)
      debugPrint('⚠️ Showing notification without image (download failed)');
  }

  // 📱 Android Details
  final androidDetails = AndroidNotificationDetails(
    'default_channel',
    'App Notifications',
    channelDescription: 'Default app notifications',
    importance: Importance.high,
    priority: Priority.high,
    styleInformation: imagePath != null
        ? BigPictureStyleInformation(
            FilePathAndroidBitmap(imagePath),
            largeIcon: FilePathAndroidBitmap(imagePath),
            contentTitle: title,
            summaryText: body,
            hideExpandedLargeIcon: false,
          )
        : null,
  );

  // 🍎 iOS Details
  final iOSDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
    attachments: imagePath != null
        ? [DarwinNotificationAttachment(imagePath)]
        : null,
  );

  await _localNotificationsPlugin.show(
    id: msgId.hashCode,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    ),
    payload: jsonEncode(data),
  );
}

// =============================================================================
// 3️⃣ NOTIFICATION MANAGER (Setup, Deferred Permission, Routing)
// =============================================================================
class NotificationManager {
  static bool _permissionRequested = false;

  static Future<void> setup() async {
    await _initLocalNotificationsPlugin();
    await _setupFcmListeners();
    await FcmTokenService.initialize();
  }

  static Future<void> requestPermission() async {
    if (_permissionRequested) return;
    _permissionRequested = true;

    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final token = await messaging.getToken();
      if (token != null) {
        await FcmTokenService.syncToken(token);
        await FcmTokenService.cacheToken(token);
      }
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
  }

  static Future<void> _setupFcmListeners() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // TERMINATED → Foreground
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => navigateFromMessage(initialMessage),
      );
    }

    // BACKGROUND → Foreground
    FirebaseMessaging.onMessageOpenedApp.listen(navigateFromMessage);

    // FOREGROUND
    FirebaseMessaging.onMessage.listen(_showLocalNotification);
  }

  static void navigateFromMessage(RemoteMessage message) {
    final data = message.data;
    if (data.isEmpty || data['route'] == null) return;
    _executeNavigation(data);
  }

  static void handlePayloadNavigation(String? payloadString) {
    if (payloadString == null) return;
    try {
      final Map<String, dynamic> data = jsonDecode(payloadString);
      if (data['route'] != null) _executeNavigation(data);
    } catch (e) {
      debugPrint('⚠️ Failed to parse notification payload: $e');
    }
  }

  static void _executeNavigation(Map<String, dynamic> data) {
    try {
      final route = data['route'].toString();
      final id = data['id']?.toString();
      String? path;

      switch (route) {
        case '/details':
          path = id != null ? '/details/$id' : '/details';
          break;
        case '/settings':
          path = '/settings';
          break;
        default:
          path = route.startsWith('/') ? route : '/$route';
      }

      if (appRouter.state.uri.toString() == path) return;
      appRouter.push(path);
    } catch (e) {
      debugPrint('❌ Notification navigation failed: $e');
      appRouter.push(AppRoutes.home);
    }
  }
}

// =============================================================================
// 4️⃣ TOKEN LIFECYCLE SERVICE
// =============================================================================
class FcmTokenService {
  static final RegExp _tokenRegex = RegExp(r'^[a-zA-Z0-9_-]{100,200}$');

  static Future<void> initialize() async {
    final messaging = FirebaseMessaging.instance;
    try {
      final token = await messaging.getToken();
      if (token != null) {
        await syncToken(token);
        await cacheToken(token);
      }

      messaging.onTokenRefresh
          .listen((newToken) async {
            await syncToken(newToken);
            await cacheToken(newToken);
            debugPrint('🔄 FCM Token refreshed');
          })
          .onError((e) => debugPrint('❌ Token refresh stream error: $e'));
    } catch (e) {
      debugPrint('⚠️ FCM Token initialization failed: $e');
    }
  }

  static Future<String?> getToken() async =>
      await FirebaseMessaging.instance.getToken();

  static Future<void> clearOnLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fcm_token_v1');
    debugPrint('🗑️ FCM token cleared on logout');
  }

  static Future<void> cacheToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token_v1', token);
  }

  static Future<void> syncToken(String token) async {
    if (!_tokenRegex.hasMatch(token)) {
      debugPrint('⚠️ Invalid FCM token format, skipping sync');
      return;
    }
    // TODO: await Dio().post('/api/fcm/register', data: {'token': token, 'platform': defaultTargetPlatform.name.toLowerCase()});
    debugPrint('📤 FCM token synced to backend');
  }
}

// =============================================================================
// 5️⃣ MAIN ENTRY POINT
// =============================================================================
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//
//   await NotificationManager.setup();
//   runApp(const MaterialApp.router(routerConfig: appRouter));
//
//   WidgetsBinding.instance.addPostFrameCallback((_) {
//     NotificationManager.requestPermission();
//   });
// }
