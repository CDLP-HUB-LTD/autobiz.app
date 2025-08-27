import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;

  // Initialize notification service
  Future<void> initialize() async {
    try {
      // Request permissions
      await _requestPermissions();

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Get FCM token
      await _getFCMToken();

      // Set up message handlers
      _setupMessageHandlers();

      if (kDebugMode) {
        print('✅ NotificationService initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error initializing NotificationService: $e');
      }
    }
  }

  // Request notification permissions
  Future<void> _requestPermissions() async {
    try {
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      if (kDebugMode) {
        print('🔔 Permission granted: ${settings.authorizationStatus}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error requesting permissions: $e');
      }
    }
  }

  // Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestSoundPermission: true,
            requestBadgePermission: true,
            requestAlertPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channel for Android
      if (Platform.isAndroid) {
        await _createNotificationChannel();
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error initializing local notifications: $e');
      }
    }
  }

  // Create notification channel for Android
  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'autobiz_high_importance_channel', // id
      'AutoBiz Notifications', // title
      description: 'Important notifications for AutoBiz app', // description
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode) {
      print('🔔 Notification tapped: ${response.payload}');
    }

    try {
      // Parse the payload to navigate to specific screen
      final payload = response.payload;
      if (payload != null) {
        _handleNotificationNavigation(payload);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error handling notification tap: $e');
      }
    }
  }

  // Get FCM token
  Future<String?> _getFCMToken() async {
    try {
      _fcmToken = await _firebaseMessaging.getToken();
      if (kDebugMode) {
        print('🔑 FCM Token: $_fcmToken');
      }

      // Send token to your server for push notifications
      await _sendTokenToServer(_fcmToken);

      return _fcmToken;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting FCM token: $e');
      }
      return null;
    }
  }

  // Send token to your server
  Future<void> _sendTokenToServer(String? token) async {
    if (token != null) {
      try {
        // TODO: Replace with your actual API endpoint
        // Example: await ApiService.sendFCMToken(token);

        if (kDebugMode) {
          print('📤 Sending FCM token to server: ${token.substring(0, 20)}...');
          // In production, send this to your AutoBiz server
          // so it can send push notifications to this device
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Error sending token to server: $e');
        }
      }
    }
  }

  // Set up message handlers
  void _setupMessageHandlers() {
    try {
      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification opened from background/terminated state
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // Handle initial message if app was opened from notification
      _handleInitialMessage();

      // Listen for token refresh
      _firebaseMessaging.onTokenRefresh.listen(_onTokenRefresh);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error setting up message handlers: $e');
      }
    }
  }

  // Handle foreground messages (when app is active)
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (kDebugMode) {
      print('📱 Foreground message received: ${message.notification?.title}');
    }

    // Show local notification when app is in foreground
    await _showLocalNotification(message);
  }

  // Handle message when app is opened from notification (background)
  Future<void> _handleMessageOpenedApp(RemoteMessage message) async {
    if (kDebugMode) {
      print('🔔 Message opened app: ${message.notification?.title}');
    }

    // Handle navigation based on notification data
    _handleNotificationNavigation(message.data.toString());
  }

  // Handle initial message (app opened from terminated state)
  Future<void> _handleInitialMessage() async {
    try {
      RemoteMessage? initialMessage = await _firebaseMessaging
          .getInitialMessage();

      if (initialMessage != null) {
        if (kDebugMode) {
          print('🚀 Initial message: ${initialMessage.notification?.title}');
        }
        // Delay navigation to ensure app is fully loaded
        Future.delayed(const Duration(seconds: 2), () {
          _handleNotificationNavigation(initialMessage.data.toString());
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error handling initial message: $e');
      }
    }
  }

  // Handle token refresh
  void _onTokenRefresh(String token) {
    _fcmToken = token;
    if (kDebugMode) {
      print('🔄 FCM Token refreshed: ${token.substring(0, 20)}...');
    }
    _sendTokenToServer(token);
  }

  // Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'autobiz_high_importance_channel',
            'AutoBiz Notifications',
            channelDescription: 'Important notifications for AutoBiz app',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            icon: '@mipmap/ic_launcher',
            color: Color(0xFF2196F3), // Your app primary color
            enableVibration: true,
            playSound: true,
          );

      const DarwinNotificationDetails iosPlatformChannelSpecifics =
          DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
      );

      await _localNotifications.show(
        message.hashCode,
        message.notification?.title ?? 'AutoBiz Notification',
        message.notification?.body ?? 'You have a new notification',
        platformChannelSpecifics,
        payload: message.data.toString(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error showing local notification: $e');
      }
    }
  }

  // Handle notification navigation
  void _handleNotificationNavigation(String payload) {
    try {
      if (kDebugMode) {
        print('🧭 Handling navigation for payload: $payload');
      }

      // Parse notification data and navigate accordingly
      // You can customize this based on your notification structure

      // Example navigation logic:
      // if (payload.contains('transaction')) {
      //   NavigationService.navigateTo('/transaction');
      // } else if (payload.contains('dashboard')) {
      //   NavigationService.navigateTo('/dashboard');
      // }

      // For now, just log the payload
      // You can implement actual navigation logic here
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error handling notification navigation: $e');
      }
    }
  }

  // Public methods for app usage

  // Get current FCM token
  Future<String?> getToken() async {
    try {
      return _fcmToken ?? await _firebaseMessaging.getToken();
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting token: $e');
      }
      return null;
    }
  }

  // Subscribe to topic for broadcast notifications
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      if (kDebugMode) {
        print('✅ Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error subscribing to topic $topic: $e');
      }
    }
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      if (kDebugMode) {
        print('✅ Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error unsubscribing from topic $topic: $e');
      }
    }
  }

  // Show a test notification (for testing purposes)
  Future<void> showTestNotification() async {
    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'autobiz_high_importance_channel',
            'AutoBiz Notifications',
            channelDescription: 'Important notifications for AutoBiz app',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: DarwinNotificationDetails(),
      );

      await _localNotifications.show(
        0,
        'AutoBiz Test Notification',
        'This is a test notification from AutoBiz app',
        platformChannelSpecifics,
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error showing test notification: $e');
      }
    }
  }
}

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase if not already done
  await Firebase.initializeApp();

  if (kDebugMode) {
    print('🔔 Background message: ${message.notification?.title}');
  }

  // Handle background message logic here if needed
}
