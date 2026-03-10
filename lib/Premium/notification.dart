import '../utils/logger.dart';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point') // ← MUST HAVE for release builds!
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // This runs in its own isolate → re-init Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Print EVERYTHING we can ─────────────────────
  printLog('╔═══════════════════════════════════════');
  printLog('║ 🔥 BACKGROUND MESSAGE RECEIVED');
  printLog('╠═══════════════════════════════════════');
  printLog('║ Message ID     : ${message.messageId}');
  printLog('║ Sender ID      : ${message.senderId}');
  printLog('║ Sent time      : ${message.sentTime}');
  printLog('║ Collapse key   : ${message.collapseKey}');
  printLog('║ From           : ${message.from}');
  printLog('║ Category       : ${message.category}');
  printLog('║ Thread ID      : ${message.threadId}');
  printLog('║ Notification   : ${message.notification != null ? "YES" : "NO"}');

  if (message.notification != null) {
    printLog('║   Title        : ${message.notification?.title}');
    printLog('║   Body         : ${message.notification?.body}');
    printLog('║   Android data : ${message.notification?.android?.toMap()}');
    printLog('║   iOS data     : ${message.notification?.apple?.toMap()}');
  }

  printLog('║ Data payload   : ${message.data}');
  printLog('╚═══════════════════════════════════════');

  // Optional: try to show local notification anyway (for data-only messages)
  // try {
  //   String title = message.notification?.title ?? message.data['title'] ?? 'Background Msg';
  //   String body  = message.notification?.body  ?? message.data['body']  ?? 'New background message';
  //
  //   await flutterLocalNotificationsPlugin.show(
  //     DateTime.now().millisecondsSinceEpoch.remainder(1000000),
  //     title,
  //     body,
  //     NotificationDetails(
  //       android: AndroidNotificationDetails(
  //         channel.id,
  //         channel.name,
  //         channelDescription: channel.description,
  //         importance: Importance.max,
  //         priority: Priority.high,
  //       ),
  //     ),
  //     payload: message.data['payload'] ?? message.data['user_id'],
  //   );
  //   printLog('→ Local notification attempted from background');
  // } catch (e) {
  //   printLog('→ Failed to show local notif in background: $e');
  // }
}

const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'Used for important notifications',
  importance: Importance.max,
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initializeNotifications() async {
  try {
    printLog('📩 Setting up background message handler...');
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    printLog('✅ Background handler set');

    printLog('⚙️ Initializing local notifications...');
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@drawable/ezhrm_logo');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) =>
          printLog('👉 [Notification Tapped] Payload: ${response.payload}'),
    );
    printLog('✅ Local notifications initialized');

    printLog('📢 Creating Android notification channel...');
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    printLog('✅ Notification channel created: ${channel.id}');

    printLog('🔒 Requesting notification permission...');
    final settings = await FirebaseMessaging.instance.requestPermission();
    printLog('✅ Permission request returned: ${settings.authorizationStatus}');

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      printLog('⚠️ CRITICAL: User did NOT grant notification permission!');
      printLog('   Authorization Status: ${settings.authorizationStatus}');
      printLog('   Listeners will NOT receive FCM messages');
      printLog('   ❌ Aborting listener registration');
      return;
    }

    printLog('✅ Permission GRANTED - Proceeding to register listeners...');

    // Enable foreground notifications for iOS
    if (Platform.isIOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      printLog('✅ iOS Foreground Notification Options Enabled');
    }

    // Foreground message listener
    printLog('📡 Registering onMessage listener...');
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      printLog('╔═══════════════════════════════════════');
      printLog('║ ✨ FOREGROUND MESSAGE RECEIVED');
      printLog('╠═══════════════════════════════════════');
      printLog('║ Message ID     : ${message.messageId}');
      printLog('Message is ${message.toString()}');
      printLog(
          '║ Notification?  : ${message.notification != null ? "YES" : "NO"}');
      if (message.notification != null) {
        printLog('║   Title        : ${message.notification?.title}');
        printLog('║   Body         : ${message.notification?.body}');
      }
      printLog('║ Data           : ${message.data}');
      printLog('╚═══════════════════════════════════════');

      final notification = message.notification;
      final android = message.notification?.android;

      // Use data if notification payload is missing
      final title =
          notification?.title ?? message.data['title'] ?? 'New Notification';
      final body = notification?.body ??
          message.data['body'] ??
          'You have a new message';

      // Trigger local notification ONLY on Android
      if (Platform.isAndroid) {
        await flutterLocalNotificationsPlugin.show(
          DateTime.now().millisecondsSinceEpoch.remainder(1000000), // unique ID
          title,
          body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              importance: Importance.max,
              priority: Priority.high,
              icon: android?.smallIcon ?? '@drawable/ezhrm_logo',
            ),
          ),
          payload: message.data['user_id'], // optional extra
        );
        printLog('📢 Local notification shown in foreground (Android).');
      } else {
        printLog('🍎 iOS Foreground Notification handled natively by APNs');
      }
    });

    // When app is opened from background
    printLog('📡 Registering onMessageOpenedApp listener...');
    // Also enhance onMessageOpenedApp (optional but useful)

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      printLog('╔═══════════════════════════════════════');
      printLog('║ 📲 APP OPENED FROM NOTIFICATION (background → foreground)');
      printLog('╠═══════════════════════════════════════');
      printLog('║ Title    : ${message.notification?.title ?? "No title"}');
      printLog('║ Body     : ${message.notification?.body ?? "No body"}');
      printLog('║ Data     : ${message.data}');
      printLog('╚═══════════════════════════════════════');
    });

    // When app is opened from terminated state
    printLog('📡 Checking getInitialMessage (terminated state)...');
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      printLog('╔═══════════════════════════════════════');
      printLog('║ 🚀 APP LAUNCHED FROM TERMINATED STATE via NOTIFICATION');
      printLog('╠═══════════════════════════════════════');
      printLog(
          '║ Title    : ${initialMessage.notification?.title ?? "No title"}');
      printLog(
          '║ Body     : ${initialMessage.notification?.body ?? "No body"}');
      printLog('║ Data     : ${initialMessage.data}');
      printLog('╚═══════════════════════════════════════');
    } else {
      printLog('No initial (terminated) message found');
    }

    printLog('🎉 ✅ ALL FCM LISTENERS SUCCESSFULLY REGISTERED AND READY!');
  } catch (e) {
    printLog('❌ Initialization error: $e');
  }
}
