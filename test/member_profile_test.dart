import 'package:autobiz_app/dashboard_screen/view/profile_screen.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late List<Map<String, dynamic>> calls;
  Future<void> start(WidgetTester tester, {bool oldServer = false}) async {
    FlutterSecureStorage.setMockInitialValues({});
    calls = [];
    final member = <String, dynamic>{
      'firstname': 'Ada',
      'lastname': 'Test',
      'email': 'ada@example.test',
      'phone': '08000000000',
      'dob': '1990-01-02',
      'street': '1 Old Road',
      if (!oldServer) 'member_edit': true,
      'secret_question1': 'First school?',
    };
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            final body = o.data as Map<String, dynamic>;
            calls.add(body);
            bool ok = true;
            switch (body['cmd']) {
              case 'update_user_profile':
                member['firstname'] = body['first_name'];
                member['lastname'] = body['last_name'];
              case 'update_member_profile':
                ok = body['phone'] != 'bad';
                if (ok) {
                  member.addAll(
                    {...body}..removeWhere(
                      (key, value) => key.startsWith('secret_answer'),
                    ),
                  );
                }
            }
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: ok ? 200 : 400,
                data: {
                  'status': ok,
                  'server_message': ok ? 'OK' : 'Invalid phone',
                  'data': switch (body['cmd']) {
                    'get_profile' => {...member},
                    'country' => [
                      {'country_id': 1, 'country_name': 'Nigeria'},
                    ],
                    'states' => [
                      {'id': 2, 'name': 'Lagos'},
                    ],
                    'cities' => [
                      {'id': 3, 'name': 'Ikeja'},
                    ],
                    'findus' => [
                      {'find_id': 7, 'find_name': 'Friend'},
                    ],
                    'security_questions' => ['First school?', 'First pet?'],
                    _ => [],
                  },
                },
              ),
            );
          },
        ),
      );
    addTearDown(dio.close);
    container = ProviderContainer(
      overrides: [apiDioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);
    container.listen(loginScreenNotifierProvider, (_, _) {});
    final login = LoginScreenResponse(
      status: true,
      data: Data(
        username: 'ada',
        kyc: Kyc(isBvnVerified: 'yes', isNinVerified: 'no'),
        apiKey: 'fixture',
        email: 'ada@example.test',
        fullname: 'Ada Test',
      ),
    );
    await container
        .read(loginScreenNotifierProvider.notifier)
        .restoreSession(login);
    await SecureStorage().saveBiometricLogin(login);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls.single, {
      'cmd': 'get_profile',
      'process': 'au_mobile_user',
      'profile_view': 'member',
    });
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('Profile groups details and security on narrow screens', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await start(t);
    expect(find.text('AT'), findsOneWidget);
    expect(find.text('BVN · Verified\nNIN · Not verified'), findsOneWidget);
    expect(find.text('2 Jan 1990'), findsOneWidget);
    expect(find.text('Personal details'), findsOneWidget);
    await t.ensureVisible(find.text('Security Questions'));
    await t.pumpAndSettle();
    expect(find.text('Security Questions').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Name update uses profile fields and refreshes member and biometric sessions',
    (tester) async {
      await start(tester);
      await tap(tester, find.text('Edit Name'));
      await tap(tester, find.text('Save'));
      expect(calls, hasLength(1));
      await tester.enterText(find.byType(TextFormField).first, ' Amaka ');
      await tap(tester, find.text('Save'));
      expect(calls[1], {
        'process': 'au_mobile_user',
        'cmd': 'update_member_profile',
        'firstname': 'Amaka',
      });
      expect(find.text('Amaka Test'), findsOneWidget);
      expect(
        container
            .read(loginScreenNotifierProvider)
            .loginScreenResponse
            ?.data
            ?.fullname,
        'Amaka Test',
      );
      expect(
        (await SecureStorage().getBiometricLogin())?.data?.fullname,
        'Amaka Test',
      );
    },
  );
  testWidgets('Email stays read-only and street uses the website field', (
    t,
  ) async {
    await start(t);
    expect(find.byTooltip('Change Email'), findsNothing);
    expect(find.text('ada@example.test'), findsOneWidget);
    await tap(t, find.text('Street'));
    await t.enterText(find.byType(TextFormField), '2 New Street');
    await tap(t, find.text('Save'));
    expect(calls[1], {
      'process': 'au_mobile_user',
      'cmd': 'update_member_profile',
      'street': '2 New Street',
    });
    expect(find.text('2 New Street'), findsOneWidget);
  });
  testWidgets('Rejected phone stays editable for retry', (t) async {
    await start(t);
    await tap(t, find.text('Phone'));
    await t.enterText(find.byType(TextFormField), 'bad');
    await tap(t, find.text('Save'));
    expect(find.text('Invalid phone'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), '08000000001');
    await tap(t, find.text('Save'));
    expect(find.text('08000000001'), findsOneWidget);
  });
  testWidgets('Recovery edits send only the changed question and answer', (
    t,
  ) async {
    await start(t);
    await tap(t, find.text('Security Questions'));
    await t.enterText(find.byType(TextFormField).first, 'fixture');
    await tap(t, find.text('Save'));
    expect(calls[calls.length - 2], {
      'process': 'au_mobile_user',
      'cmd': 'update_member_profile',
      'secret_question1': 'First school?',
      'secret_answer1': 'fixture',
    });
  });
  testWidgets('Location choices follow parent IDs', (t) async {
    await start(t);
    await tap(t, find.text('Country, State and City'));
    for (final item in ['Nigeria', 'Lagos', 'Ikeja']) {
      await tap(t, find.byType(DropdownButtonFormField<String>).last);
      await tap(t, find.text(item).last);
    }
    await tap(t, find.text('Save'));
    expect(calls[calls.length - 2], {
      'process': 'au_mobile_user',
      'cmd': 'update_member_profile',
      'country': '1',
      'state': '2',
      'city': '3',
    });
  });
  testWidgets('Survey stores source ID and retains No as zero', (t) async {
    await start(t);
    await tap(t, find.text('How You Found Us'));
    await tap(t, find.byType(DropdownButtonFormField<String>).first);
    await tap(t, find.text('Friend').last);
    await tap(t, find.byType(DropdownButtonFormField<String>).last);
    await tap(t, find.text('No').last);
    await tap(t, find.text('Save'));
    expect(calls[calls.length - 2], {
      'process': 'au_mobile_user',
      'cmd': 'update_member_profile',
      'findus': '7',
      'toured': '0',
    });
  });
  testWidgets('Birth date saves a local calendar day', (t) async {
    await start(t);
    await tap(t, find.text('Date of Birth'));
    await tap(t, find.byIcon(Icons.calendar_today));
    await tap(t, find.text('15'));
    await tap(t, find.text('OK'));
    await tap(t, find.text('Save'));
    expect(calls[1]['dob'], '1990-01-15');
  });
  testWidgets('Older servers retain name editing only', (t) async {
    await start(t, oldServer: true);
    expect(find.text('Security Questions'), findsNothing);
    await tap(t, find.text('Edit Name'));
    await t.enterText(find.byType(TextFormField).first, 'New');
    await tap(t, find.text('Save'));
    expect(calls[1]['cmd'], 'update_user_profile');
  });
}
