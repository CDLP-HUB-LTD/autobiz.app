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
import 'package:autobiz_app/website_screen/presentation/model/public_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/public_website_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('push token is optional without a default Firebase app', () async {
    expect(await NotificationService().getToken(), isNull);
  });

  testWidgets('Autobiz starts on the sign-in screen inside Riverpod', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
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
          theme: buildAutobizTheme(),
          home: const WorkspaceScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('₦12,345.50'), findsOneWidget);
    final nav = find.byType(NavigationBar);

    Future<void> openTab(String tab) async {
      await tester.tap(find.descendant(of: nav, matching: find.text(tab)));
      await tester.pumpAndSettle();
    }

    await openTab('Sites');
    expect(find.text('first.example'), findsOneWidget);
    final market = find.text('Market Place').first;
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
    await openTab('Home');
    expect(find.text('₦12,345.50'), findsOneWidget);
    expect(nav, findsOneWidget);
  });

  testWidgets(
    'Website information is reachable from Sites and drills down by location',
    (tester) async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {'status': true, 'data': []},
                ),
              );
            },
          ),
        );
      addTearDown(dio.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiDioProvider.overrideWithValue(dio),
            publicWebsiteProvider.overrideWith(
              (ref, request) async => switch (request.command) {
                PublicWebsiteCommand.countries => [
                  {'country_id': '160', 'country_name': 'Nigeria'},
                ],
                PublicWebsiteCommand.states => [
                  {'id': '2647', 'name': 'Abia'},
                ],
                PublicWebsiteCommand.cities => [
                  {'id': '30691', 'name': 'Aba'},
                ],
                _ => null,
              },
            ),
          ],
          child: const MaterialApp(home: WebsitesScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final info = find.byTooltip('Website information');
      await tester.ensureVisible(info);
      await tester.tap(info);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Countries, states and cities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nigeria'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abia'));
      await tester.pumpAndSettle();
      expect(find.text('Aba'), findsOneWidget);
    },
  );
}
