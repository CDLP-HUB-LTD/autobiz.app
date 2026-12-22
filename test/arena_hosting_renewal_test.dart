import 'package:autobiz_app/arena/presentation/notifier/payment_recovery.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets('Hosting renews the active plan from one quoted review', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final requests = <Map<String, dynamic>>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final request = options.data as Map<String, dynamic>;
          requests.add(request);
          final annual = request['billing_cycle'] == 'annual';
          final discounted = request['coupon_code'] == 'SAVE';
          final base = annual ? 1100000 : 100000;
          final discount = discounted ? 10000 : 0;
          final vat = (base - discount) * .075;
          final data = switch (request['cmd']) {
            'get_arena_summary' => {
              'sections': [
                {'key': 'hosting', 'label': 'Hosting'},
              ],
            },
            'get_hosting' => {
              'current': {
                'plan_name': 'Starter',
                'expires_at': 'Starter expiry',
              },
              'plans': [
                {'name': 'Starter', 'is_current': true},
                {
                  'name': 'Standard',
                  'billing_cycles': [
                    'monthly',
                    'quarterly',
                    'semi_annual',
                    'annual',
                  ],
                  'prices': {
                    'monthly': 100000,
                    'quarterly': 280000,
                    'semi_annual': 550000,
                    'annual': 1100000,
                  },
                },
              ],
            },
            'get_available_hosting' => {
              'hosting': 'Standard',
              'hosting_plans': [
                {
                  'id': '3',
                  'name': 'Standard',
                  'price': 100000,
                  'is_current_plan': 'yes',
                },
              ],
            },
            'get_hosting_quote' => {
              'base_amount': base,
              'vat_percentage': 7.5,
              'vat_amount': vat,
              'expected_total': base - discount + vat,
              'can_afford': true,
              'can_purchase': true,
              if (discounted) 'coupon': {'code': 'SAVE', 'discount': discount},
            },
            'purchase_hosting' => <String, dynamic>{},
            _ => throw StateError('Unexpected command'),
          };
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: <String, dynamic>{
                if (request['cmd'] != 'get_available_hosting') 'status': true,
                'data': data,
                'server_message': 'OK',
              },
            ),
          );
        },
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiDioProvider.overrideWithValue(dio),
          paymentOwnerProvider.overrideWithValue('fixture'),
        ],
        child: MaterialApp(
          theme: buildAutoBizTheme(),
          home: const ArenaScreen(
            domain: 'precisesub.com',
            initialSection: 'hosting',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Starter expiry'), findsNothing);
    expect(find.text('Standard'), findsNWidgets(2));
    expect(find.text('Renew'), findsOneWidget);

    await tester.ensureVisible(find.text('Renew'));
    await tester.tap(find.text('Renew'));
    Future<void> paintDialog() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    await paintDialog();

    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.byType(OutlinedButton)),
      findsNWidgets(4),
    );
    expect(find.text('Grand total: ₦107,500.00'), findsOneWidget);
    final initial = requests.lastWhere((r) => r['cmd'] == 'get_hosting_quote');
    expect(initial['plan_name'], 'Standard');
    expect(initial['billing_cycle'], 'monthly');
    expect(initial['coupon_code'], '');

    Future<void> tap(Finder control) async {
      await tester.ensureVisible(control);
      await tester.tap(control);
      await paintDialog();
    }

    await tap(find.text('Yearly'));
    expect(find.text('Grand total: ₦1,182,500.00'), findsOneWidget);
    final coupon = find.widgetWithText(TextField, 'Coupon code (optional)');
    await tester.ensureVisible(coupon);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetViewInsets);
    await paintDialog();
    await tester.ensureVisible(coupon);
    await tester.enterText(coupon, 'SAVE');
    await tester.pump();
    final pay = find.widgetWithText(FilledButton, 'Pay with wallet');
    expect(tester.widget<FilledButton>(pay).onPressed, isNull);
    await tap(find.text('Apply'));
    expect(find.text('Total before coupon: ₦1,182,500.00'), findsOneWidget);
    expect(find.text('Grand total: ₦1,171,750.00'), findsOneWidget);
    await tester.ensureVisible(pay);
    await paintDialog();
    expect(pay.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await paintDialog();
    await tap(pay);
    await tester.pumpAndSettle();
    final purchase = requests.singleWhere(
      (r) => r['cmd'] == 'purchase_hosting',
    );
    expect(purchase['plan_name'], 'Standard');
    expect(purchase['billing_cycle'], 'annual');
    expect(purchase['coupon_code'], 'SAVE');
    expect(purchase['expected_total'], 1171750);
    expect(purchase['request_id'], isNotEmpty);
  });
}
