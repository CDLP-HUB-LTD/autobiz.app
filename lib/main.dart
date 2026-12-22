// ignore_for_file: avoid_print
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/dashboard_screen/view/workspace_screen.dart';
import 'package:autobiz_app/notification/notification_screen.dart';
import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:autobiz_app/notification/notification_notifier.dart';
import 'package:autobiz_app/notification/restricted_feed.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:flutter/foundation.dart';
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

  await storeBackgroundNotification(message);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS reads the configuration bundled with the Runner target.
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await NotificationService().initialize();
  } catch (error) {
    debugPrint('Push notification setup failed: $error');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AutoBiz',
      theme: buildAutobizTheme(),
      home: const LoginScreen(),

      // ✅ Dynamic route generation
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(
              builder: (_) => Consumer(
                builder: (context, ref, _) {
                  final account = ref
                      .watch(loginScreenNotifierProvider)
                      .loginScreenResponse
                      ?.data;
                  ref.watch(pushTokenSyncProvider);
                  return account?.restrictedPushOnly == true
                      ? const RestrictedFeed()
                      : const WorkspaceScreen();
                },
              ),
            );

          case '/websites':
            return MaterialPageRoute(builder: (_) => WebsitesScreen());

          case '/hosting':
            // Check if a specific domain is provided
            final String? domain = settings.arguments as String?;
            if (domain != null) {
              // Direct navigation with specific domain
              return MaterialPageRoute(
                builder: (_) =>
                    ArenaScreen(domain: domain, initialSection: 'hosting'),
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
              builder: (_) => const NotificationsScreen(),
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
