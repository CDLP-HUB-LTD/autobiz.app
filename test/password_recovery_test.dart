import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/login_screen/reset_password/view/reset_password_screen.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/login_screen/forgot_password/view/forgot_password_screen.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Recovery sends a code, resets the password and returns to sign-in',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 915);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      FlutterSecureStorage.setMockInitialValues({});
      const email = 'member@example.test';
      final requests = <Map<String, dynamic>>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final request = options.data as Map<String, dynamic>;
            requests.add(request);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'status': true,
                  'server_message': 'OK',
                  'data': [],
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
            home: const LoginScreen(),
          ),
        ),
      );

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Forgot Password?'));
      expect(
        tester.getSize(find.byIcon(Icons.lock_reset)),
        const Size.square(32),
      );
      await tester.enterText(find.byType(TextFormField), email);
      await tap(find.text('Send OTP'));
      expect(requests.single['cmd'], 'forgot_password');
      expect(requests.single['email'], email);
      await tap(find.text('Enter OTP & Reset Password'));
      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byType(TextFormField).at(index),
          '${index + 1}',
        );
        await tester.pump();
        final editable = tester
            .state<EditableTextState>(find.byType(EditableText).at(index))
            .renderEditable;
        expect(editable.size.width, greaterThanOrEqualTo(24));
        expect(editable.size.height, greaterThanOrEqualTo(24));
      }
      final next = find.widgetWithText(ElevatedButton, 'Continue');
      final proceed = tester.widget<ElevatedButton>(next).onPressed;
      expect(proceed, isNotNull);
      proceed!();
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      final reset = find.byType(ResetPasswordScreen);
      expect(reset, findsOneWidget);
      final fields = find.descendant(
        of: reset,
        matching: find.byType(TextFormField),
      );
      for (var index = 0; index < 2; index++) {
        await tester.ensureVisible(fields.at(index));
        await tester.enterText(fields.at(index), 'NewTestPassword9!');
        await tester.pump();
      }
      final update = find.descendant(
        of: reset,
        matching: find.text('Update Password'),
      );
      await tap(update);
      expect(requests.last['cmd'], 'change_password');
      expect(requests.last['email'], email);
      expect(requests.last['otp_code'], '123456');
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets('Signed-in password change uses the account email', (
    tester,
  ) async {
    const email = 'member@example.test';
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ForgotPasswordScreen(accountEmail: email)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Change Password'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.readOnly, isTrue);
    expect(field.controller?.text, email);
  });
}
