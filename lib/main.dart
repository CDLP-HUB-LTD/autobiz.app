// ignore_for_file: avoid_print
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:autobiz_app/dashboard_screen/view/dashboard_screen.dart';
import 'package:autobiz_app/hosting_screen/view/hosting_screen.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Add Firebase imports
import 'package:firebase_messaging/firebase_messaging.dart';

// Add notification service import
import 'services/notification_service.dart';

// Background message handler (must be at top level, outside any class)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase for background messages
  await Firebase.initializeApp();

  print('📱 Background message received: ${message.notification?.title}');
  // Handle background message logic here if needed
}

void main() async {
  // Ensure Flutter bindings are initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('✅ Firebase connected successfully!');

  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    print('✅ Firebase initialized successfully');

    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Initialize notification service
    await NotificationService().initialize();
    print('✅ NotificationService initialized successfully');
  } catch (e) {
    print(' Error during initialization: $e');
  }

  // Run the app
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Host Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'SF Pro Display',
      ),
      home: const LoginScreen(),

      // ✅ Dynamic route generation
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const DashboardScreen());

          case '/websites':
            return MaterialPageRoute(builder: (_) => WebsitesScreen());

          case '/hosting':
            // Check if a specific domain is provided
            final String? domain = settings.arguments as String?;
            if (domain != null) {
              // Direct navigation with specific domain
              return MaterialPageRoute(
                builder: (_) => HostingScreen(domain: domain),
              );
              // } else {
              //   // Show domain selection screen first
              //   return MaterialPageRoute(builder: (_) => HostingWrapperScreen());
            }

          case '/transaction':
            return MaterialPageRoute(
              builder: (_) => const TransactionsScreen(),
            );

          // Add notification-specific routes
          case '/notification':
            return MaterialPageRoute(
              builder: (_) =>
                  const DashboardScreen(), // Navigate to dashboard for now
            );

          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Center(
                  child: Text('No route defined for ${settings.name}'),
                ),
              ),
            );
        }
        return null;
      },
    );
  }
}
