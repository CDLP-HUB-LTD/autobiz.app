import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Activity appends pages, deduplicates recent rows and resets on refresh',
    (tester) async {
      final pages = <int>[];
      final date = DateTime.now().toIso8601String();
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              final request = options.data as Map;
              final page = request['start'] as int?;
              if (page != null) {
                expect(request['supports_pagination'], 1);
                pages.add(page);
              }
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': [
                      {
                        'date': date,
                        'amount': '10',
                        'process': 'out',
                        if (page == null) ...{
                          'wt_id': '1',
                          'beneficiary': 'First',
                        } else ...{
                          'wallet_id': page,
                          'purpose': page == 1 ? 'First' : 'Second',
                        },
                      },
                    ],
                    if (page != null)
                      'data_result': [
                        {'page': page, 'has_more': page == 1},
                      ],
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
          child: const MaterialApp(home: TransactionsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('First'), findsOneWidget);
      await tester.tap(find.text('Load More Transactions'));
      await tester.pumpAndSettle();
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('Load More Transactions'), findsNothing);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(pages, [1, 2, 1]);
      expect(find.text('Second'), findsNothing);
    },
  );

  testWidgets(
    'Archive keeps monthly pages separate from current activity and marks missing months',
    (t) async {
      final calls = <Map>[];
      bool missing = false;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              final request = o.data as Map;
              calls.add(request);
              final archived = request['cmd'] == 'get_archived_wallet_history';
              final page = request['start'] ?? 1;
              final month = request['archive_month'];
              if (archived) {
                expect(month, matches(RegExp(r'^20[0-9]{2}-[0-9]{2}$')));
                expect(request['filterData']['start_date'], '$month-01');
              }
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': [
                      if (!archived || !missing)
                        {
                          'date': archived
                              ? '$month-01 09:00:00'
                              : DateTime.now().toIso8601String(),
                          'amount': '10',
                          'process': 'out',
                          'wallet_id': page,
                          'purpose': archived ? 'Archived $page' : 'Live',
                        },
                    ],
                    'data_result': [
                      {
                        'page': page,
                        'has_more': archived && !missing && page == 1,
                        if (archived) ...{
                          'archive_month': month,
                          'archive_available': !missing,
                        },
                      },
                    ],
                  },
                ),
              );
            },
          ),
        );
      addTearDown(dio.close);
      await t.pumpWidget(
        ProviderScope(
          overrides: [apiDioProvider.overrideWithValue(dio)],
          child: const MaterialApp(home: TransactionsScreen()),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String label) async {
        await t.tap(find.text(label));
        await t.pumpAndSettle();
      }

      await tap('Archive');
      await t.tap(find.byType(DropdownButtonFormField<int>).first);
      await t.pumpAndSettle();
      await tap('${DateTime.now().year - 1}');
      await tap('Load archive');
      expect(
        calls.last['archive_month'],
        startsWith('${DateTime.now().year - 1}-'),
      );
      expect(find.text('Live'), findsNothing);
      expect(find.text('Archived 1'), findsOneWidget);
      await tap('Load More Transactions');
      expect(find.text('Archived 2'), findsOneWidget);
      expect(
        calls.last['archive_month'],
        calls[calls.length - 2]['archive_month'],
      );
      missing = true;
      await tap('Clear filters');
      expect(find.text('No archive available for this month.'), findsOneWidget);
      await tap('Current');
      expect(find.text('Live'), findsOneWidget);
    },
  );
}
