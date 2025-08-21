import 'package:autobiz_app/dashboard_screen/view/dashboard_screen.dart';
import 'package:autobiz_app/hosting_screen/view/hosting_screen.dart';
import 'package:autobiz_app/hosting_screen/view/hosting_screen_wrapper.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HostManager',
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
            } else {
              // Show domain selection screen first
              return MaterialPageRoute(builder: (_) => HostingWrapperScreen());
            }

          case '/transaction':
            return MaterialPageRoute(
              builder: (_) => const TransactionsScreen(),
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
      },
    );
  }
}
