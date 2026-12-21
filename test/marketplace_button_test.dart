import 'package:autobiz_app/arena/presentation/model/arena_response.dart';
import 'package:autobiz_app/arena/presentation/notifier/arena_catalog_notifier.dart';
import 'package:autobiz_app/arena/presentation/notifier/marketplace_websites_provider.dart';
import 'package:autobiz_app/arena/view/widgets/marketplace_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Market place opens Arena directly for one website', (
    tester,
  ) async {
    final requested = <String>[];
    await _start(tester, ['example.com'], requested);

    expect(find.text('Choose a website'), findsNothing);
    expect(find.text('Autobiz Arena'), findsOneWidget);
    expect(requested, ['example.com']);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Market place'), findsOneWidget);
  });

  testWidgets('Market place opens Arena for the website selected', (
    tester,
  ) async {
    final requested = <String>[];
    await _start(tester, ['first.example', 'second.example'], requested);

    expect(find.text('Choose a website'), findsOneWidget);
    expect(requested, isEmpty);
    await tester.tap(find.text('second.example'));
    await tester.pumpAndSettle();
    expect(find.text('Autobiz Arena'), findsOneWidget);
    expect(requested, ['second.example']);
  });
}

Future<void> _start(
  WidgetTester tester,
  List<String> domains,
  List<String> requested,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        marketplaceWebsitesProvider.overrideWith((ref) async => domains),
        arenaSummaryProvider.overrideWith((ref, domain) async {
          requested.add(domain);
          return const ArenaReply({}, 'OK');
        }),
      ],
      child: const MaterialApp(home: Scaffold(body: MarketplaceButton())),
    ),
  );
  await tester.tap(find.text('Market place'));
  await tester.pumpAndSettle();
}
