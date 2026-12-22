import 'dart:convert';
import 'dart:typed_data';

import 'package:autobiz_app/arena/presentation/model/arena_request.dart';
import 'package:autobiz_app/arena/presentation/model/arena_response.dart';
import 'package:autobiz_app/arena/presentation/repository/arena_repository.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/data/rest_client.dart';
import 'package:autobiz_app/login_screen/presentation/model/login_screen_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/public_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/public_website_response.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/public_website_notifier.dart';
import 'package:autobiz_app/website_screen/presentation/repository/public_website_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'api_key': 'fixture-token'});
  });

  test(
    'Public auth commands send neither a session cookie nor a bearer key',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final dio = container.read(apiDioProvider);
      dio.httpClientAdapter = _RecordingAdapter((options, body) {
        expect(options.headers['Authorization'], isNull);
        expect(options.headers['Cookie'], isNull);
        return _json({'status': true});
      });
      for (final cmd in [
        'autobiz_register',
        'forgot_password',
        'resend_otp',
        'verify_mobile_email',
        'change_password',
      ]) {
        await dio.post<Object>(
          autobizMobileEndpoint,
          data: {'process': 'au_mobile_auth', 'cmd': cmd},
        );
      }
    },
  );

  test(
    'legacy JSON requests use the shared client and decode typed responses',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final dio = container.read(apiDioProvider);
      final requestBodies = <Map<String, dynamic>>[];
      dio.httpClientAdapter = _RecordingAdapter((options, body) {
        expect(options.path, autobizMobileEndpoint);
        expect(options.method, 'POST');
        expect(options.contentType, Headers.jsonContentType);
        final json = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
        requestBodies.add(json);
        if (json['cmd'] == 'autobiz_login') {
          expect(options.headers["Authorization"], isNull);
          return _json({'status': true, 'server_message': 'Signed in'});
        }
        expect(options.headers["Authorization"], 'Bearer fixture-token');
        return _json({
          'status': false,
          'server_message': 'No websites',
          'data': [],
        }, status: 400);
      });

      final client = container.read(restClientProvider);
      final login = await client.loginScreenRequest(
        LoginScreenRequest(
          process: 'au_mobile_auth',
          cmd: 'autobiz_login',
          username: 'fixture-user',
          password: 'fixture-password',
          deviceId: 'fixture-device',
        ),
      );
      expect(login.status, isTrue);
      final websites = await client.getConnectedWebsiteRequest(
        GetConnectedWebsiteRequest(
          process: 'au_mobile_website',
          cmd: 'get_connected_website',
        ),
      );
      expect(websites.status, isFalse);
      expect(websites.serverMessage, 'No websites');
      expect(requestBodies.first['device_id'], 'fixture-device');
      expect(requestBodies.last, {
        'process': 'au_mobile_website',
        'cmd': 'get_connected_website',
      });
    },
  );

  test(
    'Arena booking and comment uploads send authenticated multipart files on every attempt',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final dio = container.read(apiDioProvider);
      const fileContent = 'fixture attachment bytes';
      final bodies = <String>[];
      dio.httpClientAdapter = _RecordingAdapter((options, bytes) {
        expect(options.path, autobizMobileEndpoint);
        expect(options.method, 'POST');
        expect(options.headers["Authorization"], 'Bearer fixture-token');
        final contentType = options.contentType!;
        expect(contentType, startsWith('multipart/form-data;'));
        final boundary = contentType.split('boundary=').last;
        final body = utf8.decode(bytes);
        expect(body, contains('--$boundary'));
        expect(body, contains('name="process"\r\n\r\n$arenaBooking'));
        expect(body, contains('name="domain"\r\n\r\ntest.example'));
        expect(body, contains('name="attachments[]"; filename="sample.png"'));
        expect(body, contains('content-type: image/png'));
        expect(body, contains('name="attachments[]"; filename="context.gif"'));
        expect(body, contains('content-type: image/gif'));
        expect(body, contains(fileContent));
        bodies.add(body);
        return _json({'status': true, 'server_message': 'Saved'});
      });

      final repository = container.read(arenaRepositoryProvider);
      final files = [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(fileContent)),
          name: 'sample.png',
          path: 'sample.png',
        ),
        XFile.fromData(
          Uint8List.fromList(utf8.encode('second attachment')),
          name: 'context.gif',
          path: 'context.gif',
        ),
      ];
      final booking = ArenaRequest(
        'create_booking',
        process: arenaBooking,
        domain: 'test.example',
        fields: {'subject': 'Check setup', 'idempotency_token': 'request-123'},
        attachments: files,
      );
      await repository.call(booking);
      await repository.call(booking);
      await repository.call(
        ArenaRequest(
          'add_comment',
          process: arenaBooking,
          domain: 'test.example',
          fields: {'booking_id': 7, 'comment': 'Adding context'},
          attachments: files,
        ),
      );

      expect(bodies, hasLength(3));
      for (final body in bodies.take(2)) {
        expect(body, contains('name="cmd"\r\n\r\ncreate_booking'));
        expect(body, contains('name="idempotency_token"\r\n\r\nrequest-123'));
      }
      expect(bodies.last, contains('name="cmd"\r\n\r\nadd_comment'));
      expect(bodies.last, contains('name="booking_id"\r\n\r\n7'));
    },
  );
  test(
    'the ten documented public Website commands use the shared Dio client without a token',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final dio = container.read(apiDioProvider);
      final requests = <Map<String, dynamic>>[];
      dio.httpClientAdapter = _RecordingAdapter((options, body) {
        expect(options.path, autobizMobileEndpoint);
        expect(options.method, 'POST');
        expect(options.headers['Authorization'], isNull);
        expect(options.headers['Cookie'], isNull);
        final request = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
        requests.add(request);
        return _json({
          'status': true,
          'data': {'command': request['cmd']},
        });
      });
      const commands = [
        (PublicWebsiteRequest.countries(), {'cmd': 'country'}),
        (
          PublicWebsiteRequest.states('160'),
          {'cmd': 'states', 'country_id': '160'},
        ),
        (
          PublicWebsiteRequest.cities('2647'),
          {'cmd': 'cities', 'state_id': '2647'},
        ),
        (
          PublicWebsiteRequest.securityQuestions(),
          {'cmd': 'security_questions'},
        ),
        (PublicWebsiteRequest.discoverySources(), {'cmd': 'findus'}),
        (PublicWebsiteRequest.faqs(), {'cmd': 'faq_list'}),
        (
          PublicWebsiteRequest.pageDescription('airtime'),
          {'cmd': 'get_page_description', 'page_type': 'airtime'},
        ),
        (
          PublicWebsiteRequest.pageDescriptions(),
          {'cmd': 'get_all_page_descriptions'},
        ),
        (
          PublicWebsiteRequest.domainLink(' demo '),
          {'cmd': 'get_domain_link', 'domain_code': 'demo'},
        ),
        (
          PublicWebsiteRequest.brand('autobiz.app'),
          {'cmd': 'config_brand', 'domain': 'autobiz.app'},
        ),
      ];
      for (final (request, fields) in commands) {
        final provider = publicWebsiteProvider(request);
        final subscription = container.listen(provider, (_, _) {});
        try {
          expect(await container.read(provider.future), {
            'command': fields['cmd'],
          });
        } finally {
          subscription.close();
        }
      }
      expect(requests, [
        for (final (_, fields) in commands)
          {'process': 'au_mobile_website', ...fields},
      ]);
    },
  );

  test(
    'public Website handles empty data and plain-text server errors',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final dio = container.read(apiDioProvider);
      dio.httpClientAdapter = _RecordingAdapter((options, body) {
        final request = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
        return switch (request['cmd']) {
          'faq_list' => _json({
            'status': false,
            'data': [],
            'server_message': 'No FAQs found',
          }, status: 400),
          'findus' => _json({
            'status': false,
            'data': [],
            'server_message': 'No records Found',
          }, status: 400),
          'get_domain_link' => _json({
            'status': false,
            'server_message': 'The website code was not found.',
          }, status: 400),
          _ => ResponseBody.fromString('No  Action was provided', 404),
        };
      });
      final repository = container.read(publicWebsiteRepositoryProvider);
      expect(
        await repository.fetch(const PublicWebsiteRequest.faqs()),
        isEmpty,
      );
      expect(
        await repository.fetch(const PublicWebsiteRequest.discoverySources()),
        isEmpty,
      );
      await expectLater(
        repository.fetch(const PublicWebsiteRequest.domainLink('sample')),
        throwsA(
          isA<PublicWebsiteApiException>().having(
            (error) => error.message,
            'message',
            'The website code was not found.',
          ),
        ),
      );
      await expectLater(
        repository.fetch(const PublicWebsiteRequest.securityQuestions()),
        throwsA(
          isA<PublicWebsiteApiException>().having(
            (error) => error.message,
            'message',
            'This feature is currently unavailable on the server.',
          ),
        ),
      );
    },
  );
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handle);
  final ResponseBody Function(RequestOptions, List<int>) handle;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = requestStream == null
        ? <int>[]
        : await requestStream.expand((chunk) => chunk).toList();
    return handle(options, body);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> data, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
