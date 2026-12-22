import 'package:autobiz_app/complete_kyc/presentation/model/complete_kyc_response.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/generate_account/presentation/model/generate_account_number_response.dart';
import 'package:autobiz_app/generate_account/view/generate_account_number.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart'
    as login;
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

const account = {
  'bank_name': 'Test Bank',
  'account_number': '0123456789',
  'customer_name': 'Test User',
};
const challenge = {
  'status': true,
  'text_status': 'otp_required',
  'server_message': 'Check your phone',
  'data': {
    'gateway': 'alatpay',
    'otp_required': true,
    'accounts_generated': true,
  },
};

void main() {
  test('KYC accepts empty arrays and retains failure messages', () {
    for (final ok in [true, false]) {
      final response = CompletekycResponse.fromJson({
        'status': ok,
        'server_message': 'Message',
        'data': [],
      });
      expect(response.status, ok);
      expect(response.serverMessage, 'Message');
    }
  });
  test('Account lists and older keyed maps keep all usable accounts', () {
    for (final rows in [
      [account, account, account],
      {'0': account, '1': account, '2': account, 'true_response': 'OK'},
    ]) {
      final result = GenerateAccountNumberResponse.fromJson({
        'status': true,
        'data': rows,
      });
      expect(result.accounts, hasLength(3));
      expect(result.accounts.first.accountNumber, '0123456789');
    }
  });
  test('Empty and malformed responses never supply a deposit number', () {
    for (final rows in [
      null,
      [],
      {},
      [
        {'bank_name': 'Bank', 'account_number': '0000000000'},
      ],
      [
        {'account_number': '1234567890'},
      ],
    ]) {
      expect(
        GenerateAccountNumberResponse.fromJson({
          'status': true,
          'data': rows,
        }).accounts,
        isEmpty,
      );
    }
  });

  Future<List<Map<String, dynamic>>> start(
    WidgetTester tester,
    List<Map<String, dynamic>> replies,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final requests = <Map<String, dynamic>>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options.data as Map<String, dynamic>);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: replies.removeAt(0),
              ),
            );
          },
        ),
      );
    final container = ProviderContainer(
      overrides: [apiDioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);
    container.listen(loginScreenNotifierProvider, (_, _) {});
    await container
        .read(loginScreenNotifierProvider.notifier)
        .restoreSession(
          login.LoginScreenResponse(
            status: true,
            data: login.Data(apiKey: 'fixture', username: 'fixture'),
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GenerateAccountNumber()),
      ),
    );
    final button = find.widgetWithText(
      ElevatedButton,
      'Generate Account Number',
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(requests.first, {
      'process': 'au_mobile_kyc',
      'cmd': 'process_account_number',
      'supports_account_otp': 1,
    });
    return requests;
  }

  testWidgets(
    'OTP retry preserves gateway, leading zero and updates dashboard accounts',
    (tester) async {
      final requests = await start(tester, [
        challenge,
        {'status': false, 'server_message': 'Wrong code', 'data': []},
        {
          'status': true,
          'data': [account],
        },
      ]);
      expect(find.text('Account Generated!'), findsNothing);
      for (final code in ['1234', '012345']) {
        await tester.enterText(find.byType(TextField), code);
        await tester.tap(find.text('Verify code'));
        await tester.pumpAndSettle();
        expect(requests.last, {
          'process': 'au_mobile_kyc',
          'cmd': 'verify_account_otp',
          'gateway': 'alatpay',
          'otp': code,
        });
        if (code == '1234') expect(find.text('Wrong code'), findsOneWidget);
      }
      expect(find.text('Account Generated!'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(GenerateAccountNumber)),
        listen: false,
      );
      expect(
        container
            .read(loginScreenNotifierProvider)
            .loginScreenResponse
            ?.data
            ?.userAutoWalletAccount
            ?.single['account_number'],
        '0123456789',
      );
    },
  );
  testWidgets('An expired code is never submitted and generation can resume', (
    tester,
  ) async {
    final requests = await start(tester, [
      {
        ...challenge,
        'data': {'gateway': 'alatpay', 'expires_at': '2020-01-01T00:00:00Z'},
      },
      {
        'status': true,
        'data': [account],
      },
    ]);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Verify code'));
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));
    expect(find.textContaining('expired'), findsOneWidget);
    await tester.tap(find.text('Request a new code'));
    await tester.pumpAndSettle();
    expect(requests.last, requests.first);
    expect(find.text('Account Generated!'), findsOneWidget);
  });
  testWidgets('An empty success can be retried without fabricated details', (
    tester,
  ) async {
    await start(tester, [
      {'status': true, 'data': []},
    ]);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Account Generated!'), findsNothing);
    expect(find.text('0000000000'), findsNothing);
  });
}
