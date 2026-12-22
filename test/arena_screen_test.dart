import 'dart:convert';

import 'package:autobiz_app/arena/presentation/notifier/payment_recovery.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:autobiz_app/arena/presentation/model/arena_request.dart';
import 'package:autobiz_app/arena/presentation/model/arena_response.dart';
import 'package:autobiz_app/arena/presentation/repository/arena_repository.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/arena/view/arena_screen.dart';
import 'package:autobiz_app/arena/view/arena_video_screen.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets('Feedback uses the top safe area and standard result colors', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetDevicePixelRatio);
    final anchor = GlobalKey();
    await tester.pumpWidget(MaterialApp(home: Scaffold(key: anchor)));

    for (final (message, isSuccess, color) in [
      ('Saved', true, AppColors.success),
      ('Could not save', false, AppColors.error),
    ]) {
      showTopSnackBar(
        anchor.currentContext!,
        SnackBar(content: Text(message)),
        isSuccess: isSuccess,
      );
      await tester.pumpAndSettle();
      final notice = find.ancestor(
        of: find.text(message),
        matching: find.byType(Material),
      );
      expect(tester.getTopLeft(notice).dy, 52);
      expect(tester.widget<Material>(notice).color, color);
    }
    expect(find.text('Saved'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('Could not save'), findsNothing);
  });

  testWidgets('Free Trials activates the selected feature for the website', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 915);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final requests = <ArenaData>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(dio.close);
    var started = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final request = arenaMap(options.data);
          requests.add(request);
          final command = request['cmd'];
          if (command == 'start_trial') started = true;
          final data = switch (command) {
            'get_arena_summary' => {
              'sections': [
                {'key': 'features', 'label': 'Features'},
              ],
            },
            'get_features' => {
              'items': [
                {
                  'id': 31,
                  'name': 'SEO Tools',
                  'item_code': 'seo_tools',
                  'price': 4000,
                  'installment_eligible': true,
                  'trial': {
                    'available': true,
                    'days': 7,
                    'status': started ? 'active' : null,
                  },
                },
                {
                  'id': 32,
                  'name': 'Already tried',
                  'item_code': 'tried',
                  'trial': {'available': true, 'status': 'expired'},
                },
              ],
            },
            'start_trial' => <String, dynamic>{},
            _ => throw StateError('Unexpected command: $command'),
          };
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': data,
                'server_message': command == 'start_trial'
                    ? 'Trial started.'
                    : 'OK',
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
        child: const MaterialApp(home: ArenaScreen(domain: 'shop.example')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('All tabs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Free Trials').last);
    await tester.pumpAndSettle();
    expect(requests.last['filter'], 'free_trial');
    expect(find.text('Start trial'), findsOneWidget);
    expect(find.text('Buy now'), findsNothing);
    expect(find.text('Pay Small-Small'), findsNothing);

    await tester.tap(find.text('Start trial'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('SEO Tools for shop.example\n7 days'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    final request = requests.singleWhere((row) => row['cmd'] == 'start_trial');
    expect(request['domain'], 'shop.example');
    expect(request['feature_id'], 31);
    final notice = find.text('Trial started.');
    expect(notice, findsOneWidget);
    expect(tester.getCenter(notice).dy, lessThan(60));
    expect(find.text('Start trial'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(notice, findsNothing);
  });

  testWidgets('Arena actions remain reachable without horizontal scrolling', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(dio.close);
    final video = Uri.parse('https://youtu.be/M7lc1UVf-VE');
    final filters = <Object?>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final request = arenaMap(options.data);
          final command = request['cmd'];
          if (command == 'get_features') filters.add(request['filter']);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': command == 'get_arena_summary'
                    ? {
                        'sections': [
                          {'key': 'features', 'label': 'Features'},
                        ],
                      }
                    : {
                        'items': [
                          {
                            'name': 'Video feature',
                            'item_code': 'video_feature',
                            'price': 50000,
                            'installment_eligible': true,
                            'video_link': video.toString(),
                          },
                          {'name': 'Missing video link'},
                          {'name': 'Blank video link', 'video_link': '  '},
                          {
                            'name': 'Invalid video link',
                            'video_link': 'https://',
                          },
                        ],
                      },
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
        child: const MaterialApp(home: ArenaScreen(domain: 'shop.example')),
      ),
    );
    await tester.pumpAndSettle();
    const withoutVideos = [
      'Missing video link',
      'Blank video link',
      'Invalid video link',
    ];
    for (final name in withoutVideos) {
      expect(find.text(name), findsOneWidget);
    }
    await tester.tap(find.byTooltip('All tabs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('With Videos').last);
    await tester.pumpAndSettle();
    expect(filters, ['paid', 'with_videos']);
    expect(find.text('Video feature'), findsOneWidget);
    for (final name in withoutVideos) {
      expect(find.text(name), findsNothing);
    }
    final details = find.text('View details');
    final buy = find.text('Buy now');
    final installment = find.widgetWithText(OutlinedButton, 'Pay Small-Small');
    for (final width in [600.0, 390.0, 350.0, 320.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpAndSettle();
      final buyButton = find.widgetWithText(FilledButton, 'Buy now');
      final row = find
          .ancestor(of: buyButton, matching: find.byType(Row))
          .first;
      expect(
        tester.getTopRight(buyButton).dx,
        closeTo(tester.getTopRight(row).dx, 1),
      );
      expect(
        tester.getCenter(details).dy,
        closeTo(tester.getCenter(buyButton).dy, 1),
      );
      expect(
        tester.getCenter(installment).dy,
        closeTo(tester.getCenter(buyButton).dy, 1),
      );
      expect(
        tester.getTopRight(details).dx,
        lessThan(tester.getTopLeft(installment).dx),
      );
      expect(
        tester.getTopRight(installment).dx,
        lessThan(tester.getTopLeft(buyButton).dx),
      );
      for (final action in [details, buy, installment]) {
        expect(action.hitTestable(), findsOneWidget);
        expect(tester.getTopLeft(action).dx, greaterThanOrEqualTo(16));
        expect(tester.getTopRight(action).dx, lessThanOrEqualTo(width - 16));
      }
      expect(tester.takeException(), isNull);
    }
    await tester.ensureVisible(details);
    await tester.pumpAndSettle();
    expect(find.text('Watch video'), findsNothing);
    await tester.tap(details);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Watch video'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ArenaVideoScreen>(find.byType(ArenaVideoScreen)).video,
      video,
    );
    Navigator.of(tester.element(find.byType(ArenaVideoScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Watch video'), findsOneWidget);
  });

  testWidgets('A confirmed Arena purchase refreshes both wallet balances', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 915);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final requests = <ArenaData>[];
    final optionsSeen = <RequestOptions>[];
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.invalid/',
        headers: {'Authorization': 'Bearer test-key'},
      ),
    );
    addTearDown(() => dio.close());
    var paid = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          optionsSeen.add(options);
          final request = arenaMap(options.data);
          requests.add(request);
          final data = switch (request['cmd']) {
            'refresh_data' => {
              'wallet_balance': paid ? 5162.50 : '10000.00',
              'total_amount_spent_this_month': paid ? '4837.50' : '0',
            },
            'get_arena_summary' => {
              'wallet_balance_display': paid ? '₦5,162.50' : '₦10,000.00',
              'sections': [
                {'key': 'vendors', 'label': 'Vendors'},
                {'key': 'features', 'label': 'Features'},
              ],
            },
            'get_features' => {
              'items': [
                {
                  'name': 'SEO Tools',
                  'description':
                      '<h3>Search &amp; discovery</h3>'
                      '<p>Improve <strong>site visibility</strong>.</p>'
                      '<ul><li>Page titles</li><li>Descriptions</li></ul>'
                      '<script>Hidden script text</script>',
                  'item_code': 'seo_tools',
                  'is_available': true,
                  'is_free': false,
                  'price': 5000,
                },
              ],
            },
            'get_vendors' => {
              'items': [
                {'name': 'Test Vendor', 'item_code': 'vendor', 'price': 1000},
              ],
            },
            'get_quote' => {
              'expected_amount': 5000,
              'amount_before_vat': 4500,
              'vat_amount': 337.50,
              'total_amount': 4837.50,
              'can_afford': true,
              'coupon': {'code': 'WELCOME10', 'discount': 500},
            },
            'purchase_catalog_item' when request['total_amount'] == 4837.50 =>
              <String, dynamic>{},
            _ => throw StateError('Unexpected request: ${request['cmd']}'),
          };
          if (request['cmd'] == 'purchase_catalog_item') paid = true;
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

    final providers = ProviderContainer(
      overrides: [
        apiDioProvider.overrideWithValue(dio),
        paymentOwnerProvider.overrideWithValue('fixture'),
      ],
    );
    addTearDown(providers.dispose);
    final dashboardWallet = providers.listen(
      refreshDataNotifierProvider,
      (_, _) {},
    );
    addTearDown(dashboardWallet.close);
    final initialBalance = providers
        .read(refreshDataNotifierProvider.notifier)
        .refreshData();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: providers,
        child: const MaterialApp(home: ArenaScreen(domain: 'test.example')),
      ),
    );
    await tester.pumpAndSettle();
    await initialBalance;
    expect(
      dashboardWallet.read().refreshDataResponse?.data?.walletBalance,
      '10000.00',
    );
    expect(find.text('Features'), findsOneWidget);
    expect(find.text('Hosting'), findsNothing);
    expect(find.text('Platform Features'), findsOneWidget);
    expect(find.text('SEO Tools'), findsOneWidget);
    expect(
      requests.singleWhere(
        (request) => request['cmd'] == 'get_features',
      )['filter'],
      'paid',
    );

    await tester.ensureVisible(find.text('Available Free'));
    await tester.tap(find.text('Available Free'));
    await tester.pumpAndSettle();
    expect(requests.last['filter'], 'free');
    await tester.tap(find.text('Vendors'));
    await tester.pumpAndSettle();
    expect(find.text('Test Vendor'), findsOneWidget);
    expect(find.text('AutoBiz Arena'), findsOneWidget);
    await tester.tap(find.text('Features'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Search & discovery'), findsNothing);
    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('Search & discovery'), findsOneWidget);
    expect(find.textContaining('• Page titles'), findsOneWidget);
    expect(find.textContaining('<strong>'), findsNothing);
    expect(find.textContaining('Hidden script text'), findsNothing);
    await tester.tap(find.byTooltip('Close details'));
    await tester.pumpAndSettle();

    Future<void> settleDialog() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    Future<void> openQuote() async {
      await tester.tap(find.text('Buy now'));
      await settleDialog();
      final review = find.byType(AlertDialog);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(
        find.descendant(of: review, matching: find.text('Base price')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: review, matching: find.text('VAT')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: review, matching: find.text('₦4,837.50')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: review,
          matching: find.textContaining('Search & discovery'),
        ),
        findsOneWidget,
      );
      expect(paid, isFalse);
    }

    await openQuote();
    final activate = find.widgetWithText(FilledButton, 'Activate feature');
    await tester.enterText(
      find.widgetWithText(TextField, 'Coupon code (optional)'),
      'WELCOME10',
    );
    await settleDialog();
    expect(tester.widget<FilledButton>(activate).onPressed, isNull);
    await tester.ensureVisible(find.text('Apply'));
    await tester.tap(find.text('Apply'));
    await settleDialog();
    expect(requests.last['coupon_code'], 'WELCOME10');
    expect(tester.widget<FilledButton>(activate).onPressed, isNotNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(paid, isFalse);
    expect(requests.where((r) => r['cmd'] == 'refresh_data'), hasLength(1));

    await openQuote();
    await tester.tap(activate);
    await settleDialog();
    expect(find.text('Confirm purchase'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(paid, isFalse);
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    expect(paid, isTrue);
    expect(requests.singleWhere((r) => r['cmd'] == 'purchase_catalog_item'), {
      'process': arena,
      'cmd': 'purchase_catalog_item',
      'request_id': matches(RegExp(r'^[a-f0-9-]{36}$')),
      'domain': 'test.example',
      'item_type': 'feature',
      'item_code': 'seo_tools',
      'expected_amount': 5000,
      'total_amount': 4837.50,
      'coupon_code': 'WELCOME10',
    });
    expect(find.text('Wallet balance: ₦5,162.50'), findsOneWidget);
    expect(requests.where((r) => r['cmd'] == 'refresh_data'), hasLength(2));
    final account = dashboardWallet.read().refreshDataResponse?.data;
    expect(account?.walletBalance, '5162.5');
    expect(account?.totalAmountSpentThisMonth, 4837.50);
    for (final options in optionsSeen) {
      expect(options.path, 'autobizapp_mobile.php');
      expect(options.headers['Authorization'], 'Bearer test-key');
      final request = arenaMap(options.data);
      if (request['cmd'] == 'refresh_data') {
        expect(request['process'], 'au_mobile_user');
      } else {
        expect(request['domain'], 'test.example');
      }
    }
  });

  testWidgets(
    'Pay Small-Small requires agreement and charges the confirmed first installment',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final requests = <ArenaData>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final request = arenaMap(options.data);
            requests.add(request);
            final data = switch (request['cmd']) {
              'get_arena_summary' => {
                'wallet_balance_display': '₦15,000.00',
                'vat_percentage': 7.5,
                'sections': [
                  {'key': 'features', 'label': 'Features'},
                ],
              },
              'get_features' => {
                'items': [
                  {
                    'name': 'Email tool',
                    'item_code': 'email_tool',
                    'price': 20000,
                    'is_available': true,
                    'is_free': false,
                    'installment_eligible': true,
                  },
                ],
              },
              'get_quote' => {
                'expected_amount': 20000,
                'total_amount': 21500,
                'vat_amount': 1500,
                'wallet_balance': 15000,
                'can_afford': false,
                'installment': {
                  'minimum_first_payment': 10000,
                  'minimum_first_payment_total': 10750,
                  'total_amount': 20000,
                  'months': 2,
                  'terms':
                      'Installments are paid automatically on each due date.',
                },
              },
              'start_installment_plan' => {'plan_id': 41},
              _ => throw StateError('Unexpected request: ${request['cmd']}'),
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

      Future<void> openPlan() async {
        await tester.tap(
          find.widgetWithText(OutlinedButton, 'Pay Small-Small'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
      }

      await openPlan();
      expect(find.textContaining('Pay in 2 installments'), findsOneWidget);
      expect(find.textContaining('₦10,750.00'), findsOneWidget);
      expect(
        find.textContaining('Installments are paid automatically'),
        findsOneWidget,
      );
      final accept = find.byType(CheckboxListTile);
      final start = find.widgetWithText(FilledButton, 'Start Plan');
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        requests.where((r) => r['cmd'] == 'start_installment_plan'),
        isEmpty,
      );

      await tester.tap(find.text('Buy now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Pay Small-Small'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(requests.where((r) => r['cmd'] == 'get_quote'), hasLength(2));
      final amount = find.widgetWithText(TextFormField, 'Pay now (before VAT)');
      await tester.enterText(amount, '9999');
      await tester.pump();
      await tester.ensureVisible(accept);
      await tester.tap(accept);
      await tester.pump();
      expect(tester.widget<FilledButton>(start).onPressed, isNull);

      await tester.ensureVisible(amount);
      await tester.enterText(amount, '12000');
      await tester.pump();
      expect(find.textContaining('₦12,900.00'), findsOneWidget);
      expect(tester.widget<FilledButton>(start).onPressed, isNotNull);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(
        requests.singleWhere((r) => r['cmd'] == 'start_installment_plan'),
        {
          'process': arena,
          'cmd': 'start_installment_plan',
          'domain': 'test.example',
          'item_type': 'feature',
          'item_code': 'email_tool',
          'first_payment_amount': 12000,
        },
      );
      expect(
        requests.where((r) => r['cmd'] == 'get_arena_summary'),
        hasLength(2),
      );
    },
  );

  testWidgets('Arena reviews and pays existing Pay Small-Small plans', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final requests = <ArenaData>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final request = arenaMap(options.data);
          requests.add(request);
          final data = switch (request['cmd']) {
            'get_arena_summary' => {
              'wallet_balance': 100000,
              'wallet_balance_display': '₦100,000.00',
              'vat_status': 'on',
              'vat_percentage': 7.5,
              'sections': [
                {'key': 'mobile_apps', 'label': 'Mobile Apps'},
                {'key': 'pay_small_small', 'label': 'Pay Small-Small'},
              ],
            },
            'get_mobile_apps' => {'items': []},
            'get_owned_mobile_apps' => {
              'items': [
                {'name': 'Android', 'version_code': 'android_release'},
                {'name': 'iOS', 'version_code': 'ios_release'},
              ],
            },
            'get_installment_plans' => {
              'items': [
                {
                  'id': 15,
                  'item_type': 'mobile_app',
                  'item_name': 'Android and iOS bundle',
                  'status': 'active',
                  'amount_paid': '20.00',
                  'total_amount': '23.75',
                  'minimum_period_amount': '5.00',
                  'catalog_snapshot': jsonEncode({
                    'android_app_key': 'android_release',
                    'ios_app_key': 'ios_release',
                  }),
                },
                {
                  'id': 11,
                  'item_type': 'feature',
                  'item_name': 'Team tools',
                  'status': 'suspended',
                  'amount_paid': '20000.00',
                  'total_amount': '100000.00',
                  'minimum_period_amount': '20000.00',
                  'restore_amount': 40000,
                  'requires_full_payment': false,
                },
              ],
            },
            'pay_installment' => <String, Object?>{},
            _ => throw StateError('Unexpected request: ${request['cmd']}'),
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
    await tester.tap(find.text('Owned Apps'));
    await tester.pumpAndSettle();

    final pay = find.widgetWithText(OutlinedButton, 'Pay Installment');
    expect(find.text('Android and iOS bundle'), findsOneWidget);
    expect(pay, findsOneWidget);

    Future<void> openReview(Finder action) async {
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    await openReview(pay);
    final amount = find.widgetWithText(TextField, 'Payment before VAT');
    expect(tester.widget<TextField>(amount).controller!.text, '3.75');
    expect(tester.widget<TextField>(amount).readOnly, isTrue);
    expect(find.text('Total including VAT: ₦4.03'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(requests.where((r) => r['cmd'] == 'pay_installment'), isEmpty);

    await tester.tap(find.text('My plans'));
    await tester.pumpAndSettle();
    expect(find.text('Suspended'), findsOneWidget);
    expect(
      find.text('Pay the missed installments (₦40,000.00) to restore access.'),
      findsOneWidget,
    );
    await openReview(
      find.widgetWithText(OutlinedButton, 'Pay to Restore Access'),
    );
    expect(tester.widget<TextField>(amount).controller!.text, '40000.00');
    await tester.tap(find.text('Pay remaining balance'));
    await tester.pump();
    expect(tester.widget<TextField>(amount).controller!.text, '80000.00');
    expect(find.text('Total including VAT: ₦86,000.00'), findsOneWidget);
    await tester.tap(find.text('Confirm Payment'));
    await tester.pumpAndSettle();

    final payment = requests.singleWhere((r) => r['cmd'] == 'pay_installment');
    expect(payment, {
      'process': arena,
      'cmd': 'pay_installment',
      'domain': 'test.example',
      'plan_id': 11,
      'amount': 80000,
      'request_id': matches(RegExp(r'^[A-Za-z0-9-]{8,64}$')),
    });
    expect(
      requests.where((r) => r['cmd'] == 'get_arena_summary'),
      hasLength(2),
    );
    expect(
      requests.where((r) => r['cmd'] == 'get_installment_plans'),
      hasLength(3),
    );
  });

  testWidgets(
    'MTN quotes stay usable when the mobile count rejects the domain',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(411, 915);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final requests = <ArenaData>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
      addTearDown(() => dio.close());
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final request = arenaMap(options.data);
            requests.add(request);
            final cmd = request['cmd'];
            final invalidDomain = cmd == 'get_current_unit_rate';
            final data = switch (cmd) {
              'get_arena_summary' => {
                'sections': [
                  {'key': 'mtn_share_count', 'label': 'MTN Share Count'},
                ],
              },
              'get_current_unit_rate' => [],
              'get_mtn_share_quote' => {
                'unit_price': 10,
                'amount_to_pay': 107.5,
                'expected_total': 107.5,
                'can_afford': true,
              },
              _ => throw StateError('Unexpected MTN request: $cmd'),
            };
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: invalidDomain ? 400 : 200,
                data: {
                  'status': !invalidDomain,
                  'data': data,
                  'server_message': invalidDomain ? 'Invalid Domain' : 'OK',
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
          child: const MaterialApp(home: ArenaScreen(domain: 'test.example')),
        ),
      );
      await tester.pumpAndSettle();
      expect(requests.singleWhere((r) => r['cmd'] == 'get_current_unit_rate'), {
        'process': 'au_mobile_website',
        'cmd': 'get_current_unit_rate',
        'domain_name': 'test.example',
      });
      expect(
        find.text('The mobile server has no count for this website.'),
        findsOneWidget,
      );
      final proceed = find.widgetWithText(FilledButton, 'Proceed');
      expect(tester.widget<FilledButton>(proceed).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity'),
        '10',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Get quote'));
      await tester.tap(find.text('Get quote'));
      await tester.pumpAndSettle();
      expect(find.text('₦107.50'), findsOneWidget);
      expect(requests.singleWhere((r) => r['cmd'] == 'get_mtn_share_quote'), {
        'process': arena,
        'cmd': 'get_mtn_share_quote',
        'domain': 'test.example',
        'quantity': 10,
        'coupon_code': '',
      });
      await tester.ensureVisible(proceed);
      await tester.tap(proceed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Pay'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity'),
        '11',
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(proceed).onPressed, isNull);
      expect(requests.where((r) => r['cmd'] == 'purchase_mtn_share'), isEmpty);
    },
  );

  test('Arena reports the production invalid-process envelope', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid/'));
    addTearDown(() => dio.close());
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.reject(
          DioException.badResponse(
            statusCode: 404,
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 404,
              data: jsonDecode(
                '{"status":false,"server_message":"Invalid Process: Process cannot be verified"}',
              ),
            ),
          ),
        ),
      ),
    );
    final api = ArenaRepository(dio);
    await expectLater(
      api.call(const ArenaRequest('get_arena_summary', domain: 'test.example')),
      throwsA(
        isA<ArenaException>().having(
          (error) => error.message,
          'message',
          'AutoBiz Arena is currently unavailable on the mobile server.',
        ),
      ),
    );
  });
}
