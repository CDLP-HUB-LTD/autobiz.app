import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/model/arena_response.dart';
import '../../presentation/notifier/arena_catalog_notifier.dart';
import '../arena_screen.dart';

class ArenaCampaignCard extends ConsumerStatefulWidget {
  const ArenaCampaignCard({super.key});

  @override
  ConsumerState<ArenaCampaignCard> createState() => _ArenaCampaignCardState();
}

class _ArenaCampaignCardState extends ConsumerState<ArenaCampaignCard> {
  DateTime? _timerDeadline;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ref.listenManual(arenaCampaignProvider, (_, next) {
      final campaign = arenaMap(next.asData?.value.data['campaign']);
      final deadline = DateTime.tryParse(arenaText(campaign['countdown_to']));
      if (_timerDeadline == deadline) return;
      _timer?.cancel();
      _timerDeadline = deadline;
      if (deadline == null || !deadline.isAfter(DateTime.now())) return;

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (deadline.isAfter(DateTime.now())) {
          setState(() {});
        } else {
          timer.cancel();
          ref.invalidate(arenaCampaignProvider);
        }
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _openArena(List<String> domains) async {
    final domain = domains.length == 1
        ? domains.single
        : await showDialog<String>(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text('Choose a website'),
              children: [
                for (final domain in domains)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, domain),
                    child: Text(domain),
                  ),
              ],
            ),
          );
    if (!mounted || domain == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ArenaScreen(domain: domain),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final response = ref.watch(arenaCampaignProvider);
    final data = response.asData?.value.data ?? const {};
    final campaign = arenaMap(data['campaign']);
    final rawDomains = data['domains'];
    final domains = rawDomains is List
        ? rawDomains
              .map(arenaText)
              .where((value) => value.isNotEmpty)
              .toSet()
              .toList()
        : const <String>[];
    if (response.isLoading || campaign.isEmpty || domains.isEmpty) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    final background =
        _color(campaign['background_color']) ?? colors.primaryContainer;
    final foreground =
        _color(campaign['text_color']) ?? colors.onPrimaryContainer;
    final accent = _color(campaign['accent_color']) ?? colors.primary;
    final deadline = DateTime.tryParse(arenaText(campaign['countdown_to']));
    final countdown = deadline?.difference(DateTime.now());
    final title = arenaText(campaign['title'] ?? campaign['name']);
    final message = arenaText(campaign['message']);
    final action = arenaText(campaign['button_label']);
    return Card(
      color: background,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: foreground),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: foreground,
                ),
              ),
              if (message.isNotEmpty) Text(message),
              if (countdown != null && !countdown.isNegative)
                Text(
                  '${arenaText(campaign['countdown_label'])} '
                  '${countdown.inDays}d ${countdown.inHours.remainder(24)}h '
                  '${countdown.inMinutes.remainder(60)}m ${countdown.inSeconds.remainder(60)}s',
                ),
              if (campaign['action'] == 'open_arena')
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      onPressed: () => _openArena(domains),
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor:
                            ThemeData.estimateBrightnessForColor(accent) ==
                                Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                      child: Text(action.isEmpty ? 'Open Arena' : action),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Color? _color(Object? value) {
  final text = arenaText(value).replaceFirst('#', '');
  final number = int.tryParse(text, radix: 16);
  return text.length == 6 && number != null ? Color(0xFF000000 | number) : null;
}
