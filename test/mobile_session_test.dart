import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_response.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:autobiz_app/main.dart';
import 'package:autobiz_app/notification/notification_notifier.dart';
import 'package:autobiz_app/tickets/presentation/create_ticket/create_ticket_request.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('Push-only staff login opens the feed without a member request', (
    tester,
  ) async {
    final commands = <String>[];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final cmd = options.data['cmd'] as String;
            commands.add(cmd);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'server_message': 'OK',
                  'data': cmd == 'autobiz_login'
                      ? {
                          'is_restricted_push_only': true,
                          'api_key': 'fixture',
                          'user_type': 'staff',
                        }
                      : {
                          'notifications': [
                            {'title': 'Test notification', 'body': 'Welcome'},
                          ],
                        },
                },
              ),
            );
          },
        ),
      );
    addTearDown(dio.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiDioProvider.overrideWithValue(dio)],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'test');
    await tester.enterText(find.byType(TextField).last, 'fixture');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(commands, ['autobiz_login', 'get_push_feed']);
    expect(find.text('Test notification'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
  test(
    'Token refresh uses the correct command for each account type',
    () async {
      final calls = <RequestOptions>[];
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              calls.add(request);
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 200,
                  data: {'status': true},
                ),
              );
            },
          ),
        );
      addTearDown(dio.close);
      for (final restricted in [false, true]) {
        await syncPushToken(
          dio,
          'new-token',
          Data(apiKey: 'fixture', restrictedPushOnly: restricted),
        );
        expect(calls.last.headers['Authorization'], 'Bearer fixture');
        expect(calls.last.data, {
          'device_id': 'new-token',
          'cmd': restricted ? 'set_push_notification' : 'update_device_token',
          'process': restricted ? 'au_mobile_auth' : 'au_mobile_user',
        });
      }
    },
  );
  test(
    'Background inbox deduplicates and remains scoped to each signed-in member',
    () async {
      for (final id in ['1', '2', '1']) {
        final container = ProviderContainer();
        container.listen(loginScreenNotifierProvider, (_, _) {});
        container.listen(notificationsProvider, (_, _) {});
        await container
            .read(loginScreenNotifierProvider.notifier)
            .restoreSession(
              LoginScreenResponse(
                status: true,
                data: Data(confirmUserId: id, apiKey: 'key-$id'),
              ),
            );
        if (id == '1') {
          for (var i = 0; i < 2; i++) {
            await storeBackgroundNotification(
              const RemoteMessage(
                messageId: 'test',
                data: {'title': 'Test message'},
              ),
            );
          }
        }
        await container.read(notificationsProvider.notifier).init();
        expect(
          container.read(notificationsProvider),
          hasLength(id == '1' ? 1 : 0),
        );
        await SecureStorage().clearSession();
        container.dispose();
      }
    },
  );
  test('Ticket category survives serialization and defaults to general', () {
    final fields = {
      'cmd': 'create_ticket',
      'process': 'au_mobile_ticket',
      'title': 'Title',
      'description': 'Description',
      'images': '',
    };
    expect(
      CreateTicketRequest.fromJson(fields).toJson()['ticket_category'],
      'general',
    );
    for (final category in CreateTicketRequest.categories.keys) {
      expect(
        CreateTicketRequest.fromJson({
          ...fields,
          'ticket_category': category,
        }).toJson()['ticket_category'],
        category,
      );
    }
  });
}
