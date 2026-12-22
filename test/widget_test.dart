import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/dashboard_screen/view/workspace_screen.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/main.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/services/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('push token is optional without a default Firebase app', () async {
    expect(await NotificationService().getToken(), isNull);
  });

  testWidgets('AutoBiz starts on the sign-in screen inside Riverpod', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1170, 2532);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('AutoBiz'), findsOneWidget);
    expect(
      find.text('Sign in to manage your website services.'),
      findsOneWidget,
    );
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('The workspace keeps its navigation while changing sections', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          final cmd = (request.data as Map)['cmd'];
          final data = switch (cmd) {
            'get_connected_website' => [
              {
                'id': 1,
                'domain_name': 'First site',
                'domain_url': 'first.example',
                'status': 'active',
              },
              {
                'id': 2,
                'domain_name': 'Second site',
                'domain_url': 'second.example',
                'status': 'active',
              },
            ],
            'refresh_data' => {'wallet_balance': '12345.50'},
            'get_campaign' => <String, Object?>{},
            'faq_list' => [
              {
                'question': 'How do I get help?',
                'answer': 'Create a support ticket.',
              },
            ],
            'list_tickets' => {'tickets': []},
            _ => [],
          };
          handler.resolve(
            Response(
              requestOptions: request,
              statusCode: 200,
              data: {'status': true, 'data': data, 'server_message': 'OK'},
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiDioProvider.overrideWithValue(dio)],
        child: MaterialApp(
          theme: buildAutoBizTheme(),
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('₦12,345.50'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();
    expect(find.text('₦12,345.50'), findsNothing);
    await tester.tap(find.byTooltip('Show balance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fund wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Complete KYC'), findsOneWidget);
    Navigator.pop(tester.element(find.text('Complete KYC')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    Navigator.pop(tester.element(find.text('Logout')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Marketplace'));
    await tester.tap(find.text('Marketplace'));
    await tester.pumpAndSettle();
    expect(find.text('first.example'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final nav = find.byType(NavigationBar);

    Future<void> openTab(String tab) async {
      await tester.tap(find.descendant(of: nav, matching: find.text(tab)));
      await tester.pumpAndSettle();
    }

    await openTab('Sites');
    expect(find.byTooltip('Website information'), findsNothing);
    expect(find.text('first.example'), findsOneWidget);
    await tester.tap(find.text('first.example'));
    await tester.pumpAndSettle();
    expect(find.text('Hosting'), findsOneWidget);
    await tester.tap(find.text('second.example'));
    await tester.pumpAndSettle();
    expect(find.text('Hosting'), findsOneWidget);
    await tester.tap(find.text('first.example'));
    await tester.pumpAndSettle();
    final market = find.text('Marketplace');
    await tester.ensureVisible(market);
    await tester.tap(market);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ArenaScreen>(find.byType(ArenaScreen)).domain,
      'first.example',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openTab('Activity');
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Activity')),
      findsOneWidget,
    );
    await openTab('Support');
    expect(find.text('Support Tickets'), findsOneWidget);
    await tester.tap(find.text('FAQs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How do I get help?'));
    await tester.pumpAndSettle();
    expect(find.text('Create a support ticket.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openTab('Home');
    expect(find.text('₦12,345.50'), findsOneWidget);
    expect(nav, findsOneWidget);
  });

  testWidgets('Sites combines status, search and alphabetical order', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [
                  {'id': 1, 'domain_url': 'zeta.example', 'status': 'active'},
                  {'id': 2, 'domain_url': 'beta.example', 'status': 'inactive'},
                  {'id': 3, 'domain_url': 'alpha.example', 'status': 'Active'},
                ],
              },
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiDioProvider.overrideWithValue(dio)],
        child: MaterialApp(
          theme: buildAutoBizTheme(),
          home: const WebsitesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double top(String title) => tester.getTopLeft(find.text(title)).dy;
    expect(top('zeta.example'), lessThan(top('alpha.example')));
    await tester.tap(find.text('Sort A–Z'));
    await tester.pumpAndSettle();
    expect(top('alpha.example'), lessThan(top('zeta.example')));
    await tester.tap(find.byTooltip('Filter by status'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<String>, 'Active'),
    );
    await tester.pumpAndSettle();
    expect(find.text('beta.example'), findsNothing);
    await tester.enterText(find.byType(TextField), 'ZETA');
    await tester.pumpAndSettle();
    expect(find.text('zeta.example'), findsOneWidget);
    expect(find.text('alpha.example'), findsNothing);
    await tester.enterText(find.byType(TextField), 'beta');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('beta.example'), findsOneWidget);
    await tester.tap(find.text('Original order'));
    await tester.pumpAndSettle();
    expect(top('zeta.example'), lessThan(top('alpha.example')));
  });
}
