import 'package:autobiz_app/website_screen/presentation/model/public_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/public_website_response.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/public_website_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FaqAction extends ConsumerWidget {
  const FaqAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(
      publicWebsiteProvider(const PublicWebsiteRequest.faqs()),
    );
    final entries = [
      for (final row in websiteRows(feed.asData?.value).whereType<Map>())
        if (_fieldText(row, const ['question', 'faq_question', 'title'])
            case final question?)
          if (_fieldText(row, const [
                'answer',
                'faq_answer',
                'description',
                'content',
              ])
              case final answer?)
            (question: question, answer: answer),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return TextButton.icon(
      icon: const Icon(Icons.help_outline_rounded, size: 18),
      label: const Text('FAQs'),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Frequently asked questions')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final entry in entries)
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        title: Text(entry.question),
                        shape: const Border(),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        expandedAlignment: Alignment.centerLeft,
                        children: [Text(entry.answer)],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _fieldText(Map row, List<String> keys) {
    for (final key in keys) {
      final text = websiteText(row[key]);
      if (text != null) return text;
    }
    return null;
  }
}
