import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/login_screen/registration_screen/view/registration_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final required in [false, true]) {
    testWidgets(
      'Registration stacks names with verification set to $required',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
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
                    'data': {
                      'allow_email_verification': required ? '1' : '0',
                      'allow_otp_reg': '0',
                    },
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
              home: const RegistrationScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final fields = find.byType(TextFormField);
        final first = tester.getRect(fields.at(0));
        final last = tester.getRect(fields.at(1));
        expect(last.top, greaterThan(first.bottom));
        expect(first.width, tester.getSize(fields.at(2)).width);
        expect(last.width, first.width);
        expect(find.textContaining('You can login'), findsNothing);
        expect(
          find.textContaining('Email verification is required'),
          required ? findsOneWidget : findsNothing,
        );
      },
    );
  }
}
