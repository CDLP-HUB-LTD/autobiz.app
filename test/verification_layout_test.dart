import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/login_screen/otp_screen/view/otp_screen.dart';
import 'package:autobiz_app/otp_verify_password_screen/otp_verify_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final screen in const [
    OTPVerificationScreen(email: 'member@example.com', userData: {}),
    OTPVerificationPasswordResetScreen(email: 'member@example.com'),
  ]) {
    testWidgets('${screen.runtimeType} fits six digits on a narrow phone', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(theme: buildAutoBizTheme(), home: screen),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(6));
      expect(tester.getRect(fields.first).left, greaterThanOrEqualTo(0));
      expect(tester.getRect(fields.last).right, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
