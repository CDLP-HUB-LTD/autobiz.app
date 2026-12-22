import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/dashboard_screen/view/profile_screen.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/login_screen/forgot_password/view/forgot_password_screen.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/tickets/presentation/validate_ticket/validate_ticket_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Every advertised Arena section is reachable from its menu', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const sections = {
      'features': ('Features', 'get_features'),
      'feature_trials': ('Feature Trials', 'get_trial_options'),
      'vendors': ('Vendors', 'get_vendors'),
      'mtn_share_count': ('MTN Share Count', 'get_current_unit_rate'),
      'mobile_apps': ('Mobile Apps', 'get_mobile_apps'),
      'deals_bundles': ('Deals and Bundles', 'get_deals'),
      'book_session': ('Book a Session', 'get_overview'),
      'hosting': ('Hosting', 'get_hosting'),
      'deployment_maintenance': (
        'Deployment and Maintenance',
        'get_deployment_plans',
      ),
      'purchase_history': ('Purchase History', 'get_purchase_history'),
      'pay_small_small': ('Pay Small-Small Plans', 'get_installment_plans'),
      'tickets': ('Tickets', 'list_tickets'),
    };
    final seen = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final command = (options.data as Map)['cmd'] as String;
          seen.add(command);
          final Object data = switch (command) {
            'get_arena_summary' => {
              'sections': [
                for (final entry in sections.entries)
                  {'key': entry.key, 'label': entry.value.$1},
              ],
            },
            'get_current_unit_rate' => {
              'current_unit': 50,
              'share_count_rate': 10,
            },
            'get_purchase_history' => {
              'items': [
                {
                  'name': 'Autobiz Starter',
                  'source_label': 'Mobile App',
                  'status': 'Active',
                  'amount': 0,
                  'purchased_at': '2026-12-09 16:17:29',
                  'description': 'Example description',
                },
                {
                  'name': 'Capacity',
                  'amount': 10750,
                  'balance_before': 10750,
                  'balance_after': 0,
                },
              ],
            },
            'list_tickets' => {'tickets': <Object>[]},
            _ => {'items': <Object>[]},
          };
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: <String, dynamic>{
                'status': true,
                'server_message': 'OK',
                'data': data,
              },
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiDioProvider.overrideWithValue(dio)],
        child: const MaterialApp(home: ArenaScreen(domain: 'test.example')),
      ),
    );
    await tester.pumpAndSettle();
    expect(seen, contains('get_features'));
    for (final section in sections.values.skip(1)) {
      await tester.tap(find.byTooltip('All Arena sections'));
      await tester.pumpAndSettle();
      final item = find.widgetWithText(PopupMenuItem<int>, section.$1);
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(seen, contains(section.$2), reason: section.$1);
      if (section.$2 == 'get_purchase_history') {
        expect(find.text('AutoBiz Starter'), findsOneWidget);
        expect(find.text('9 Dec 2026 · 16:17'), findsOneWidget);
        expect(
          find.textContaining('Before ₦10,750.00  →  After ₦0.00'),
          findsOneWidget,
        );
        expect(find.textContaining('—'), findsNothing);
        await tester.tap(find.text('View details'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Example description', findRichText: true),
          findsWidgets,
        );
        await tester.tap(find.byTooltip('Close details'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: section.$1);
    }
  });

  testWidgets('Sign-in exposes password recovery and biometrics', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    expect(find.text('Sign in with biometrics'), findsOneWidget);
    final forgot = find.text('Forgot Password?');
    await tester.ensureVisible(forgot);
    await tester.tap(forgot);
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
  });

  testWidgets('The profile shows the device biometric control', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ProfileScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
    expect(
      find.widgetWithText(SwitchListTile, 'Biometric sign-in'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Activity filters exclude unmatched recent rows and clear restores them',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final date = DateTime.now().toIso8601String();
      final rows = [
        {
          'wallet_id': 1,
          'purpose': 'Small payment',
          'amount': '₦10.00',
          'date': date,
        },
        {
          'wallet_id': 2,
          'purpose': 'Large payment',
          'amount': '50.00',
          'date': date,
        },
      ];
      final filters = <Map>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final query = options.data as Map;
            if (query['filterData'] case final Map filter) filters.add(filter);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{'status': true, 'data': rows},
              ),
            );
          },
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiDioProvider.overrideWithValue(dio)],
          child: const MaterialApp(home: TransactionsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Small payment'), findsOneWidget);
      expect(find.text('Large payment'), findsOneWidget);

      await tester.tap(find.byTooltip('Advanced Filters'));
      await tester.pumpAndSettle();
      final minimum = find.widgetWithText(TextField, 'Minimum');
      await tester.ensureVisible(minimum);
      await tester.enterText(minimum, '20');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(filters.last['process'], 'all');
      expect(filters.last['amount_min'], 20);
      expect(find.text('Small payment'), findsNothing);
      expect(find.text('Large payment'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(filters.last['amount_min'], isNull);
      expect(find.text('Small payment'), findsOneWidget);
    },
  );

  testWidgets('Sites shows deployment progress only on the selected domain', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final requests = <Map>[];
    void Function()? completeDeployment;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final request = options.data as Map;
          requests.add(request);
          final command = request['cmd'];
          final response = Response(
            requestOptions: options,
            statusCode: 200,
            data: <String, dynamic>{
              'status': true,
              'server_message': switch (command) {
                'deploy_frontend' =>
                  'Frontend deployment failed at the server.',
                'deploy_backend' => 'Backend deployment queued.',
                _ => 'OK',
              },
              'data': command == 'get_connected_website'
                  ? [
                      {
                        'id': 1,
                        'domain_name': 'Test site',
                        'domain_url': 'https://Test.Example/path',
                      },
                      {
                        'id': 2,
                        'domain_name': 'Other site',
                        'domain_url': 'other.example',
                      },
                    ]
                  : [],
            },
          );
          if (command == 'get_connected_website') {
            handler.resolve(response);
          } else {
            completeDeployment = () => handler.resolve(response);
          }
        },
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiDioProvider.overrideWithValue(dio)],
        child: const MaterialApp(home: WebsitesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    Finder inCard(String domain, Finder child) => find.descendant(
      of: find.ancestor(of: find.text(domain), matching: find.byType(Card)),
      matching: child,
    );

    expect(find.text('Deploy Frontend'), findsNothing);
    await tester.tap(find.text('test.example'));
    await tester.pumpAndSettle();
    final market = inCard('test.example', find.text('Marketplace'));
    expect(market, findsOneWidget);
    expect(find.text('AutoBiz Arena'), findsNothing);
    final start = tester.getTopLeft(market).dx;
    await tester.pump(const Duration(seconds: 4));
    expect(tester.getTopLeft(market).dx, start);

    for (final component in ['Frontend', 'Backend']) {
      final label = 'Deploy $component';
      final action = inCard('test.example', find.text(label));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(
        find.text('Start this deployment for test.example?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Deploy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        inCard('test.example', find.byType(CircularProgressIndicator)),
        findsOneWidget,
      );
      expect(
        inCard('other.example', find.byType(CircularProgressIndicator)),
        findsNothing,
      );
      expect(inCard('other.example', find.text(label)), findsNothing);
      final otherComponent = component == 'Frontend' ? 'Backend' : 'Frontend';
      expect(
        inCard('test.example', find.text('Deploy $otherComponent')),
        findsOneWidget,
      );
      expect(completeDeployment, isNotNull);
      completeDeployment!();
      completeDeployment = null;
      await tester.pumpAndSettle();
      expect(requests.last['cmd'], 'deploy_${component.toLowerCase()}');
      expect(requests.last['domain_name'], 'test.example');
      expect(
        find.textContaining(
          component == 'Frontend'
              ? 'Frontend deployment failed at the server.'
              : 'Backend deployment queued.',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(action, findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }
  });

  test('Ticket validation reads both response envelope variants', () {
    expect(
      ValidateTicketResponse.fromJson({
        'status': true,
        'data': [],
      }).serverStatus,
      isTrue,
    );
    expect(
      ValidateTicketResponse.fromJson({
        'server_status': false,
        'text_status': 'danger',
      }).serverStatus,
      isFalse,
    );
  });
}
