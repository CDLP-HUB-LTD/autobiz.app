import 'package:autobiz_app/arena/presentation/notifier/payment_recovery.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  Future<List<Map<String, dynamic>>> open(
    WidgetTester tester,
    String section, {
    bool resume = false,
  }) async {
    final requests = <Map<String, dynamic>>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final body = options.data as Map<String, dynamic>;
            requests.add(body);
            final data = switch (body['cmd']) {
              'get_arena_summary' => {
                'sections': [
                  {'key': section, 'label': 'Test'},
                ],
              },
              'get_overview' => {
                'session_types': [
                  {'id': 7, 'name': 'Plan', 'fee': 100, 'total_amount': 107.50},
                ],
                'unpaid_invoices': [
                  {'id': 42, 'total_amount': '56.75'},
                ],
              },
              'apply_coupon' => {'new_amount': 80, 'total_amount': 86},
              'get_bundles' => {
                'items': [
                  {
                    'bundle_name': 'Starter',
                    'bundle_code': 'start',
                    'purchasable': true,
                    'price': 100,
                    'payable_total': resume ? 0 : 107.5,
                    'recovery_pending': resume,
                  },
                ],
              },
              _ => <String, dynamic>{},
            };
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'status': true, 'data': data, 'server_message': 'OK'},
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
          paymentOwnerProvider.overrideWithValue('fixture'),
        ],
        child: const MaterialApp(home: ArenaScreen(domain: 'test.example')),
      ),
    );
    await tester.pumpAndSettle();
    return requests;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  for (final coupon in [false, true]) {
    testWidgets(
      'Support subscription sends the inclusive total, coupon=$coupon',
      (tester) async {
        final requests = await open(tester, 'book_session');
        await tap(tester, 'Subscribe');
        if (coupon) await tester.enterText(find.byType(TextField).last, 'SAVE');
        await tap(tester, 'Review payment');
        await tap(tester, 'Subscribe');
        final request = requests.singleWhere(
          (r) => r['cmd'] == 'subscribe_plan',
        );
        expect(request['expected_total'], coupon ? 86 : 107.5);
        expect(request['idempotency_token'], isNotEmpty);
      },
    );
  }
  testWidgets('Invoice sends confirmed total', (tester) async {
    final requests = await open(tester, 'book_session');
    await tap(tester, 'Pay invoice');
    await tap(tester, 'Pay');
    final request = requests.singleWhere((r) => r['cmd'] == 'pay_invoice');
    expect(request['expected_total'], 56.75);
    expect(request['invoice_id'], 42);
  });
  for (final resume in [false, true]) {
    testWidgets('Bundle uses payable total, recovery=$resume', (tester) async {
      final requests = await open(tester, 'deals_bundles', resume: resume);
      await tap(tester, 'Bundles');
      await tap(tester, resume ? 'Resume purchase' : 'Buy bundle');
      await tap(tester, resume ? 'Resume' : 'Pay');
      expect(
        requests.singleWhere(
          (r) => r['cmd'] == 'purchase_bundle',
        )['expected_total'],
        resume ? 0 : 107.5,
      );
    });
  }
}
