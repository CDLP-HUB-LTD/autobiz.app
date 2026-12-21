part of '../arena_screen.dart';

class _Field {
  const _Field(
    this.label, {
    this.required = false,
    this.numeric = false,
    this.initial = '',
  });
  final String label;
  final bool required;
  final bool numeric;
  final String initial;
}

class _ArenaForm extends StatefulWidget {
  const _ArenaForm({
    required this.title,
    required this.fields,
    required this.label,
  });
  final String title;
  final List<_Field> fields;
  final String label;

  @override
  State<_ArenaForm> createState() => _ArenaFormState();
}

class _ArenaFormState extends State<_ArenaForm> {
  final _key = GlobalKey<FormState>();
  late final _controllers = [
    for (final field in widget.fields)
      TextEditingController(text: field.initial),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
    buttonPadding: const EdgeInsets.symmetric(horizontal: 4),
    actionsOverflowButtonSpacing: 8,
    title: Text(widget.title, style: _headingStyle),
    content: Form(
      key: _key,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < widget.fields.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _controllers[index],
                  decoration: InputDecoration(
                    labelText: widget.fields[index].label,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: widget.fields[index].numeric
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  validator: (text) {
                    final field = widget.fields[index];
                    if (field.required &&
                        (text == null || text.trim().isEmpty)) {
                      return 'Required';
                    }
                    if (field.numeric && (arenaNumber(text) ?? 0) <= 0) {
                      return 'Enter a positive amount';
                    }
                    return null;
                  },
                ),
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        style: _arenaTextButtonStyle,
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: _arenaButtonStyle,
        onPressed: () {
          if (_key.currentState!.validate()) {
            Navigator.pop(
              context,
              _controllers.map((c) => c.text.trim()).toList(),
            );
          }
        },
        child: Text(widget.label),
      ),
    ],
  );
}
