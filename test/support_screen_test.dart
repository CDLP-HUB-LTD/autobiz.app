import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/data/api_client.dart';
import 'package:autobiz_app/tickets/views/tickets_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Support keeps drafts, searches paged tickets and refreshes after submission',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 780);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
      addTearDown(dio.close);
      final deletions = <int>[];
      final pages = <int>[];
      final submissions = <Map>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final request = options.data as Map;
            if (request['cmd'] == 'faq_list' ||
                request['cmd'] == 'delete_ticket') {
              final deleting = request['cmd'] == 'delete_ticket';
              if (deleting) deletions.add(request['ticket_id'] as int);
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'status': deleting && deletions.length == 2,
                    'data': [],
                  },
                ),
              );
              return;
            }
            if (request['cmd'] == 'get_ticket_details') {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'data': {
                      'ticket': {
                        'id': 2,
                        'title': 'Older request',
                        'status': 'validated',
                        'description': 'Description of the issue',
                        'created_at': '2026-12-07 15:00:00',
                      },
                      'comments': [
                        {
                          'user_name':
                              'Support agent with a very long display name',
                          'comment': 'Request acknowledged',
                        },
                      ],
                    },
                  },
                ),
              );
              return;
            }
            final creating = request['cmd'] == 'create_ticket';
            final page = request['page'] as int? ?? 1;
            if (creating) {
              submissions.add(request);
            } else {
              pages.add(page);
            }
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'server_message': 'OK',
                  'data': creating
                      ? {'ticket_id': 3}
                      : {
                          'pagination': {'page': page, 'total_pages': 2},
                          'tickets': [
                            if (submissions.isNotEmpty)
                              {
                                'id': 3,
                                'ticket_number': 'AB-3',
                                'title': 'Hosting renewal',
                                'status': 'Pending',
                              },
                            if (deletions.length < 2)
                              {
                                'id': 1,
                                'ticket_number': 'AB-1',
                                'title': 'First request',
                                'status': 'pending',
                              },
                            if (page == 2)
                              {
                                'id': 2,
                                'ticket_number': 'AB-2',
                                'title': 'Older request',
                                'status': 'Completed',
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
          overrides: [apiDioProvider.overrideWithValue(dio)],
          child: MaterialApp(
            theme: buildAutoBizTheme(),
            home: const TicketsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap('Submit ticket');
      expect(submissions, isEmpty);
      expect(find.text('Enter a subject'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Hosting renewal',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'Please check the renewal.',
      );
      await tap('My tickets');
      await tap('Load more tickets');
      expect(pages, [1, 2]);
      expect(find.byTooltip('Delete ticket'), findsOneWidget);
      expect(find.text('First request'), findsOneWidget);
      expect(find.text('Older request'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'ab-2');
      await tester.pumpAndSettle();
      expect(find.text('First request'), findsNothing);
      expect(find.text('Older request'), findsOneWidget);
      expect(find.text('FAQs'), findsNothing);
      await tap('Older request');
      expect(find.text('Validated'), findsOneWidget);
      expect(find.text('7 Dec 2026 · 15:00'), findsOneWidget);
      expect(find.text('Request acknowledged'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap('New ticket');
      expect(find.text('Hosting renewal'), findsOneWidget);
      await tap('Submit ticket');
      expect(submissions.single['ticket_category'], 'general');
      expect(submissions.single['title'], 'Hosting renewal');
      expect(submissions.single['description'], 'Please check the renewal.');
      expect(pages, [1, 2, 1]);
      expect(find.text('AB-3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'AB-1');
      await tester.pumpAndSettle();
      final delete = find.byTooltip('Delete ticket');
      for (final action in ['Cancel', 'Delete', 'Delete']) {
        await tester.tap(delete);
        await tester.pumpAndSettle();
        expect(find.text('Delete ticket #1?'), findsOneWidget);
        await tap(action);
        if (action == 'Cancel') expect(deletions, isEmpty);
        if (deletions.length < 2) {
          expect(find.text('First request'), findsOneWidget);
        }
      }
      expect(deletions, [1, 1]);
      expect(find.text('First request'), findsNothing);
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
    },
  );
}
