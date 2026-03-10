import '../utils/logger.dart';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'notification/modal/notification_modal.dart';

class FcmService {
  // Initialize FCM and request token
  static Future<void> initialize() async {
    // UserDetails userDetails = getIt<UserDetails>();
    final prefs = await SharedPreferences.getInstance();
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permissions (same as before)
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      printLog('User granted notification permission');
    } else {
      printLog('User declined or has not granted permission');
      return; // Early exit if no permission
    }

    // Get FCM token (works on both Android and iOS)
    String? token = await messaging.getToken();
    if (token != null) {
      // await userDetails.setFcmToken(token);
      await prefs.setString('fcm_token', token);
      printLog('🎫 FCM Token retrieved: $token');
      String? savedToken = prefs.getString('fcm_token');
      printLog('💾 FCM token saved locally: $savedToken');

      // Send to server (uncomment and fix user ID)
      printLog('📤 Sending FCM token to server...');
      // await sendTokenToServer(token, 'actual_user_id_here');
    } else {
      printLog(
          '❌ Failed to get FCM token (check permissions, internet, or APNs config on iOS)');
    }

    // Handle token refresh (same for both platforms)
    messaging.onTokenRefresh.listen((newToken) async {
      printLog('🔄 FCM Token refreshed: $newToken');
      // userDetails.setFcmToken(newToken);
      await prefs.setString('fcm_token', newToken);
      printLog('💾 New token saved locally');
      // await sendTokenToServer(newToken, 'actual_user_id_here');
    });
  }

  // Send FCM token to your Laravel server
  static Future<void> sendTokenToServer(String token, String userId) async {
    try {
      printLog('🌐 Sending FCM token to server...');
      final response = await http.post(
        Uri.parse(
            'https://your-server.com/api/save-token'), // Replace with your server's API URL
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'device_token': token,
          'user_id': userId,
        }),
      );

      if (response.statusCode == 200) {
        printLog('✅ FCM token successfully sent to server');
        printLog('   Response: ${response.body}');
      } else {
        printLog('❌ Failed to send FCM token');
        printLog('   Status: ${response.statusCode}');
        printLog('   Response: ${response.body}');
      }
    } catch (e) {
      printLog('❌ Error sending FCM token to server: $e');
    }
  }
}

class NotificationStore {
  static final List<AppNotification> _notifications = [];

  static List<AppNotification> get notifications => _notifications;

  static void addNotification(AppNotification notification) {
    _notifications.insert(0, notification); // Add to the top
  }
}
