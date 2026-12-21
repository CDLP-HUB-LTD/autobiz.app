import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../presentation/model/public_website_request.dart';
import '../presentation/model/public_website_response.dart';
import '../presentation/notifier/public_website_notifier.dart';

class PublicWebsiteScreen extends StatelessWidget {
  const PublicWebsiteScreen({super.key});

  @override
  Widget build(BuildContext context) => _WebsiteScaffold(
    title: 'Website information',
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _menu(
          context,
          Icons.public,
          'Countries, states and cities',
          const PublicWebsiteRequest.countries(),
          resultTitle: 'Countries',
        ),
        _menu(
          context,
          Icons.help_outline,
          'Frequently asked questions',
          const PublicWebsiteRequest.faqs(),
        ),
        _menu(
          context,
          Icons.article_outlined,
          'Page descriptions',
          const PublicWebsiteRequest.pageDescriptions(),
        ),
        _menu(
          context,
          Icons.lock_outline,
          'Security questions',
          const PublicWebsiteRequest.securityQuestions(),
        ),
        _menu(
          context,
          Icons.person_search_outlined,
          'Referral sources',
          const PublicWebsiteRequest.discoverySources(),
        ),
        _tile(Icons.link, 'Find a website by code', () {
          _open(
            context,
            const _WebsiteLookupScreen(
              title: 'Find a website by code',
              fieldLabel: 'Website code',
              command: PublicWebsiteCommand.domainLink,
            ),
          );
        }),
        _tile(Icons.palette_outlined, 'Website branding', () {
          _open(
            context,
            const _WebsiteLookupScreen(
              title: 'Website branding',
              fieldLabel: 'Domain name',
              command: PublicWebsiteCommand.brand,
            ),
          );
        }),
      ],
    ),
  );

  Widget _menu(
    BuildContext context,
    IconData icon,
    String title,
    PublicWebsiteRequest request, {
    String? resultTitle,
  }) => _tile(
    icon,
    title,
    () => _open(
      context,
      _WebsiteResultScreen(title: resultTitle ?? title, request: request),
    ),
  );

  Widget _tile(IconData icon, String title, VoidCallback onTap) => _card(
    ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: _titleStyle),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    ),
  );
}

void _open(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

class _WebsiteLookupScreen extends StatefulWidget {
  const _WebsiteLookupScreen({
    required this.title,
    required this.fieldLabel,
    required this.command,
  });

  final String title;
  final String fieldLabel;
  final PublicWebsiteCommand command;

  @override
  State<_WebsiteLookupScreen> createState() => _WebsiteLookupScreenState();
}

class _WebsiteLookupScreenState extends State<_WebsiteLookupScreen> {
  final _form = GlobalKey<FormState>();
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _lookup() {
    if (!_form.currentState!.validate()) return;
    final value = _input.text.trim();
    final request = widget.command == PublicWebsiteCommand.domainLink
        ? PublicWebsiteRequest.domainLink(value)
        : PublicWebsiteRequest.brand(value);
    FocusScope.of(context).unfocus();
    _open(context, _WebsiteResultScreen(title: widget.title, request: request));
  }

  @override
  Widget build(BuildContext context) => _WebsiteScaffold(
    title: widget.title,
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Form(
          key: _form,
          child: TextFormField(
            controller: _input,
            decoration: _fieldDecoration(widget.fieldLabel),
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            onFieldSubmitted: (_) => _lookup(),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a ${widget.fieldLabel.toLowerCase()}.'
                : null,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _lookup,
          style: _buttonStyle,
          child: const Text('Look up'),
        ),
      ],
    ),
  );
}

class _WebsiteResultScreen extends ConsumerStatefulWidget {
  const _WebsiteResultScreen({required this.title, required this.request});

  final String title;
  final PublicWebsiteRequest request;

  @override
  ConsumerState<_WebsiteResultScreen> createState() =>
      _WebsiteResultScreenState();
}

class _WebsiteResultScreenState extends ConsumerState<_WebsiteResultScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = publicWebsiteProvider(widget.request);
    return _WebsiteScaffold(
      title: widget.title,
      body: ref
          .watch(provider)
          .when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      error is PublicWebsiteApiException
                          ? error.message
                          : 'Could not load this information.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => ref.invalidate(provider),
                      style: _buttonStyle,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
            data: (data) {
              final rows = _rows(data);
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: rows.length,
                itemBuilder: (_, index) => rows[index],
              );
            },
          ),
    );
  }

  List<Widget> _rows(Object? data) {
    final command = widget.request.command;
    switch (command) {
      case PublicWebsiteCommand.countries:
      case PublicWebsiteCommand.states:
      case PublicWebsiteCommand.cities:
        return _locations(data, command);
      case PublicWebsiteCommand.pageDescriptions:
        return [
          for (final entry in websiteRows(data))
            if (WebsitePageDescription.fromData(entry) case final page?)
              _card(
                ListTile(
                  title: Text(_label(page.type), style: _titleStyle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(
                    context,
                    _WebsiteResultScreen(
                      title: _label(page.type),
                      request: PublicWebsiteRequest.pageDescription(page.type),
                    ),
                  ),
                ),
              ),
          if (websiteRows(data).isEmpty)
            _empty('No page descriptions are available.'),
        ];
      case PublicWebsiteCommand.pageDescription:
        final page = WebsitePageDescription.fromData(data);
        final description = page?.description ?? websiteText(data);
        return [
          if (description == null)
            _empty('No description is available.')
          else
            _card(
              Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(description),
              ),
            ),
        ];
      case PublicWebsiteCommand.securityQuestions:
        return _options(data, [
          'question',
          'name',
          'title',
        ], 'No security questions are available.');
      case PublicWebsiteCommand.discoverySources:
        return _options(data, [
          'name',
          'label',
          'source',
          'title',
          'how_found',
        ], 'No referral sources are available.');
      case PublicWebsiteCommand.faqs:
        final faqs = [
          for (final row in websiteRows(data))
            if (_fieldText(row, ['question', 'faq_question', 'title'])
                case final question?)
              _card(
                ExpansionTile(
                  title: Text(question, style: _titleStyle),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedAlignment: Alignment.centerLeft,
                  children: [
                    Text(
                      _fieldText(row, [
                            'answer',
                            'faq_answer',
                            'description',
                            'content',
                          ]) ??
                          'No answer is available.',
                    ),
                  ],
                ),
              ),
        ];
        return faqs.isEmpty ? [_empty('No FAQs are available.')] : faqs;
      case PublicWebsiteCommand.domainLink:
        return _domainResult(data);
      case PublicWebsiteCommand.brand:
        return _brandResult(data);
    }
  }

  List<Widget> _locations(Object? data, PublicWebsiteCommand command) {
    final locations = WebsiteLocation.fromData(
      data,
      countries: command == PublicWebsiteCommand.countries,
    );
    final matching = locations.where(
      (location) => location.name.toLowerCase().contains(_search),
    );
    if (locations.isEmpty) return [_empty('No locations are available.')];
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          decoration: _fieldDecoration('Search ${widget.title.toLowerCase()}'),
          onChanged: (value) =>
              setState(() => _search = value.trim().toLowerCase()),
        ),
      ),
      for (final location in matching)
        _card(
          ListTile(
            title: Text(location.name, style: _titleStyle),
            trailing: command == PublicWebsiteCommand.cities
                ? null
                : const Icon(Icons.chevron_right),
            onTap: switch (command) {
              PublicWebsiteCommand.countries => () => _open(
                context,
                _WebsiteResultScreen(
                  title: 'States in ${location.name}',
                  request: PublicWebsiteRequest.states(location.id),
                ),
              ),
              PublicWebsiteCommand.states => () => _open(
                context,
                _WebsiteResultScreen(
                  title: 'Cities in ${location.name}',
                  request: PublicWebsiteRequest.cities(location.id),
                ),
              ),
              _ => null,
            },
          ),
        ),
      if (matching.isEmpty) _empty('No matching locations.'),
    ];
  }

  List<Widget> _options(Object? data, List<String> keys, String empty) {
    final labels = [
      for (final row in websiteRows(data)) ?_fieldText(row, keys),
    ];
    return [
      for (final label in labels) _card(ListTile(title: Text(label))),
      if (labels.isEmpty) _empty(empty),
    ];
  }

  List<Widget> _domainResult(Object? data) {
    const linkFields = [
      'domain_link',
      'domain_url',
      'website_url',
      'url',
      'link',
    ];
    final link =
        _fieldText(data, linkFields) ??
        _fieldText(websiteRows(data).firstOrNull, linkFields);
    final uri = link == null ? null : Uri.tryParse(link);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return [_empty('Autobiz returned no valid website link.')];
    }
    return [
      _card(
        ListTile(
          title: const Text('Website link', style: _titleStyle),
          subtitle: SelectableText(link!),
        ),
      ),
      FilledButton(
        style: _buttonStyle,
        onPressed: () async {
          try {
            if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
              return;
            }
          } catch (_) {
            // Show the link in the app when no browser can handle it.
          }
          if (mounted) {
            showTopSnackBar(
              context,
              const SnackBar(content: Text('Could not open this website.')),
              isSuccess: false,
            );
          }
        },
        child: const Text('Open website'),
      ),
    ];
  }

  List<Widget> _brandResult(Object? data) {
    if (data is! Map<String, dynamic> || data.isEmpty) {
      return [_empty('No branding is available.')];
    }
    final services = [
      for (final service in websiteRows(data['display_main_services']))
        if (_fieldText(service, ['name', 'label', 'title', 'key'])
            case final name?)
          _label(name),
    ];
    return [
      _card(
        ListTile(
          leading: const Icon(Icons.language, color: AppColors.primary),
          title: Text(
            widget.request.argument?.trim() ?? '',
            style: _titleStyle,
          ),
        ),
      ),
      if (websiteText(data['theme_mode']) case final theme?)
        _card(
          ListTile(
            title: const Text('Theme mode'),
            subtitle: Text(_label(theme)),
          ),
        ),
      if (services.isNotEmpty)
        _card(
          ListTile(
            title: const Text('Main services'),
            subtitle: Text(services.join(', ')),
          ),
        ),
      if (data['has_referral_field'] is bool)
        _card(
          ListTile(
            title: const Text('Referral field'),
            subtitle: Text(
              data['has_referral_field'] == true ? 'Shown' : 'Hidden',
            ),
          ),
        ),
      if (data['show_cashback_card'] is bool)
        _card(
          ListTile(
            title: const Text('Cashback card'),
            subtitle: Text(
              data['show_cashback_card'] == true ? 'Shown' : 'Hidden',
            ),
          ),
        ),
    ];
  }
}

String? _fieldText(Object? value, List<String> keys) {
  if (value is Map<String, dynamic>) {
    for (final key in keys) {
      final text = websiteText(value[key]);
      if (text != null) return text;
    }
    return null;
  }
  return websiteText(value);
}

String _label(String value) => value
    .split(RegExp(r'[_\s-]+'))
    .where((word) => word.isNotEmpty)
    .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');

const _titleStyle = TextStyle(
  color: AppColors.textPrimary,
  fontWeight: FontWeight.w600,
);
final _buttonStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.primary,
  foregroundColor: Colors.white,
);

Card _card(Widget child) => Card(
  color: Colors.white,
  elevation: 0,
  margin: const EdgeInsets.only(bottom: 8),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: const BorderSide(color: AppColors.border),
  ),
  child: child,
);

Widget _empty(String message) => Padding(
  padding: const EdgeInsets.all(16),
  child: Text(
    message,
    textAlign: TextAlign.center,
    style: const TextStyle(color: AppColors.textSecondary),
  ),
);

InputDecoration _fieldDecoration(String label) => InputDecoration(
  labelText: label,
  filled: true,
  fillColor: Colors.white,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.border),
  ),
);

class _WebsiteScaffold extends StatelessWidget {
  const _WebsiteScaffold({required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      centerTitle: true,
      foregroundColor: AppColors.textPrimary,
      backgroundColor: AppColors.background,
      elevation: 0,
    ),
    body: SafeArea(child: body),
  );
}
