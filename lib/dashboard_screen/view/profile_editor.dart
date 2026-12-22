import 'package:autobiz_app/website_screen/presentation/model/public_website_request.dart';
import 'package:autobiz_app/website_screen/presentation/model/public_website_response.dart';
import 'package:autobiz_app/website_screen/presentation/notifier/public_website_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../presentation/member_profile.dart';

enum ProfileField {
  name('Edit Name'),
  phone('Phone', 'phone'),
  street('Street', 'street'),
  dob('Date of Birth', 'dob'),
  location('Country, State and City'),
  security('Security Questions'),
  survey('How You Found Us');

  const ProfileField(this.title, [this.key]);
  final String title;
  final String? key;
}

class ProfileEditor extends ConsumerStatefulWidget {
  const ProfileEditor({super.key, required this.profile, required this.field});
  final MemberProfile profile;
  final ProfileField field;
  @override
  ConsumerState<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<ProfileEditor> {
  late final values = {...widget.profile.values};
  bool busy = false;
  String? error;

  Future<void> submit() async {
    if (busy) return;
    final fields = <String, String>{
      for (final e in values.entries)
        if (e.value.trim() != (widget.profile.values[e.key] ?? ''))
          e.key: e.value.trim(),
    };
    void fail(String message) => setState(() => error = message);
    if (fields.isEmpty) return fail('Make a change before saving.');
    for (final key in ['firstname', 'lastname', 'phone']) {
      if (fields[key] == '') return fail('This field is required.');
    }
    if (widget.field == ProfileField.location) {
      if (values['country'] == '' ||
          values['state'] == '' ||
          values['city'] == '') {
        return fail('Select country, state and city.');
      }
    }
    for (final n in [1, 2]) {
      final question = 'secret_question$n', answer = 'secret_answer$n';
      if (fields.containsKey(question) || fields.containsKey(answer)) {
        if (values[question]!.isEmpty || (fields[answer] ?? '').isEmpty) {
          return fail('Complete question $n and its answer.');
        }
        fields[question] = values[question]!;
      }
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await ref.read(profileApiProvider).save(widget.profile, fields);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = e is FormatException
              ? e.message
              : 'Unable to save. Refresh your profile and try again.';
        });
      }
    }
  }

  Widget input(String key, String label, {bool secret = false}) =>
      TextFormField(
        initialValue: values[key] ?? '',
        enabled: !busy,
        obscureText: secret,
        enableSuggestions: !secret,
        autocorrect: false,
        keyboardType: key == 'phone' ? TextInputType.phone : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        onChanged: (value) => values[key] = value,
      );

  Widget dropdown(String key, String label, Map<String, String> options) {
    final selected = values[key];
    return DropdownButtonFormField<String>(
      key: ValueKey((key, selected)),
      isExpanded: true,
      initialValue: options.containsKey(selected) ? selected : null,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final e in options.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: busy
          ? null
          : (value) => setState(() {
              if (value == null || value == selected) return;
              values[key] = value;
              if (key == 'country') values['state'] = '';
              if (key == 'country' || key == 'state') values['city'] = '';
            }),
    );
  }

  Widget choices(String key, String label, PublicWebsiteRequest request) {
    final provider = publicWebsiteProvider(request);
    Widget retry() => TextButton(
      onPressed: () => ref.invalidate(provider),
      child: Text('Reload $label'),
    );
    return ref
        .watch(provider)
        .when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => retry(),
          data: (data) {
            final rows = websiteRows(data);
            final options = switch (request.command) {
              PublicWebsiteCommand.securityQuestions => {
                for (final q in rows.whereType<String>()) q: q,
              },
              PublicWebsiteCommand.discoverySources => {
                for (final row in rows.whereType<Map>())
                  if (row['find_id'] != null && row['find_name'] != null)
                    row['find_id'].toString(): row['find_name'].toString(),
              },
              _ => {
                for (final place in WebsiteLocation.fromData(
                  data,
                  countries: key == 'country',
                ))
                  place.id: place.name,
              },
            };
            if (options.isEmpty) return retry();
            return dropdown(key, label, options);
          },
        );
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final current = DateTime.tryParse(values['dob'] ?? '');
    final first = DateTime(1900);
    final date = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: now,
      initialDate:
          current != null && !current.isBefore(first) && !current.isAfter(now)
          ? current
          : null,
    );
    if (mounted && date != null) {
      setState(() => values['dob'] = date.toIso8601String().split('T').first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          field.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        scrollable: true,
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (field == ProfileField.name) ...[
                input('firstname', 'First Name'),
                input('lastname', 'Last Name'),
              ] else if (field == ProfileField.dob)
                TextButton.icon(
                  onPressed: busy ? null : pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    values['dob']!.isEmpty ? 'Select date' : values['dob']!,
                  ),
                )
              else if (field.key != null)
                input(field.key!, field.title)
              else if (field == ProfileField.location) ...[
                choices(
                  'country',
                  'Country',
                  const PublicWebsiteRequest.countries(),
                ),
                if (values['country']!.isNotEmpty)
                  choices(
                    'state',
                    'State',
                    PublicWebsiteRequest.states(values['country']!),
                  ),
                if (values['state']!.isNotEmpty)
                  choices(
                    'city',
                    'City',
                    PublicWebsiteRequest.cities(values['state']!),
                  ),
              ] else if (field == ProfileField.security) ...[
                const Text('Leave unchanged answers blank.'),
                for (final n in [1, 2]) ...[
                  choices(
                    'secret_question$n',
                    'Question $n',
                    const PublicWebsiteRequest.securityQuestions(),
                  ),
                  input('secret_answer$n', 'New answer $n', secret: true),
                ],
              ] else if (field == ProfileField.survey) ...[
                choices(
                  'findus',
                  'How did you find us?',
                  const PublicWebsiteRequest.discoverySources(),
                ),
                dropdown('toured', 'Have you toured our site?', {
                  '0': 'No',
                  '1': 'Yes',
                }),
              ],
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(busy ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    );
  }
}
