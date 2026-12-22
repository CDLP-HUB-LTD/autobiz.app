import 'package:autobiz_app/arena/presentation/model/arena_request.dart';
import 'package:autobiz_app/arena/presentation/model/arena_response.dart';
import 'package:autobiz_app/arena/presentation/notifier/payment_recovery.dart';
import 'package:autobiz_app/arena/presentation/repository/arena_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const domain = 'shop.example';
  for (final type in ['mtn', 'feature', 'vendor', 'mobile_app']) {
    final action = type == 'mtn' ? 'purchase_mtn_share' : '$type · demo';
    final payment = ArenaRequest(
      type == 'mtn' ? action : 'purchase_catalog_item',
      domain: domain,
      fields: {
        'request_id': 'fixture-0001',
        if (type != 'mtn') ...{'item_type': type, 'item_code': 'demo'},
      },
    );
    for (final reversed in [false, true]) {
      test(
        '$type interrupted payment survives restart and resolves without a new debit, reversed=$reversed',
        () async {
          FlutterSecureStorage.setMockInitialValues({});
          final calls = <ArenaData>[];
          final dio = Dio()
            ..interceptors.add(
              InterceptorsWrapper(
                onRequest: (options, handler) {
                  calls.add(arenaMap(options.data));
                  if (calls.length == 1) {
                    handler.reject(
                      DioException(
                        requestOptions: options,
                        type: DioExceptionType.receiveTimeout,
                      ),
                    );
                    return;
                  }
                  final pending = calls.length == 2;
                  handler.resolve(
                    Response(
                      requestOptions: options,
                      statusCode: 200,
                      data: {
                        'status': !pending && !reversed,
                        'server_message': pending
                            ? 'Charged but unconfirmed'
                            : reversed
                            ? 'Reversed'
                            : 'Completed',
                        'data': {'charged': pending, 'resolved': !pending},
                      },
                    ),
                  );
                },
              ),
            );
          addTearDown(dio.close);
          final repository = ArenaRepository(dio);
          final first = PaymentRecovery(repository, 'member', domain);
          await expectLater(first.pay(payment), throwsA(isA<ArenaException>()));
          first.dispose();
          for (final (user, site) in [
            ('other', domain),
            ('member', 'other.example'),
          ]) {
            final other = PaymentRecovery(repository, user, site);
            await other.ready;
            expect(other.state, isEmpty);
            other.dispose();
          }
          final restored = PaymentRecovery(repository, 'member', domain);
          await restored.ready;
          expect(restored.state[action], 'fixture-0001');
          await expectLater(
            restored.pay(payment),
            throwsA(isA<ArenaException>()),
          );
          expect(calls, hasLength(1));
          await expectLater(
            restored.check(action),
            throwsA(
              isA<ArenaException>().having(
                (error) => error.uncertain,
                'uncertain',
                true,
              ),
            ),
          );
          expect(restored.state[action], 'fixture-0001');
          if (reversed) {
            await expectLater(
              restored.check(action),
              throwsA(
                isA<ArenaException>().having(
                  (error) => error.terminal,
                  'terminal',
                  true,
                ),
              ),
            );
          } else {
            expect((await restored.check(action)).message, 'Completed');
          }
          expect(restored.state, isEmpty);
          restored.dispose();
          expect(calls, hasLength(3));
          for (final call in calls.skip(1)) {
            expect(call, {
              'process': arena,
              'cmd': 'get_payment_request',
              'domain': domain,
              'request_id': 'fixture-0001',
            });
          }
        },
      );
    }
  }
}
