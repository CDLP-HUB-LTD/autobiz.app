import 'dart:async';

import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';

final _visibleSnackBars = Expando<OverlayEntry>();

void showTopSnackBar(
  BuildContext context,
  SnackBar snackBar, {
  required bool isSuccess,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  final binding = WidgetsBinding.instance;
  binding.addPostFrameCallback((_) {
    if (!overlay.mounted) return;
    final previous = _visibleSnackBars[overlay];
    if (previous != null) {
      previous.remove();
      previous.dispose();
    }

    late final OverlayEntry entry;
    void dismiss() {
      if (_visibleSnackBars[overlay] != entry) return;
      _visibleSnackBars[overlay] = null;
      entry.remove();
      entry.dispose();
    }

    entry = OverlayEntry(
      builder: (_) => themes.wrap(
        _TopSnackBar(
          snackBar: snackBar,
          isSuccess: isSuccess,
          onDismiss: dismiss,
        ),
      ),
    );
    _visibleSnackBars[overlay] = entry;
    overlay.insert(entry);
  });
  binding.ensureVisualUpdate();
}

class _TopSnackBar extends StatefulWidget {
  const _TopSnackBar({
    required this.snackBar,
    required this.isSuccess,
    required this.onDismiss,
  });

  final SnackBar snackBar;
  final bool isSuccess;
  final VoidCallback onDismiss;

  @override
  State<_TopSnackBar> createState() => _TopSnackBarState();
}

class _TopSnackBarState extends State<_TopSnackBar> {
  late final Timer _timeout;

  @override
  void initState() {
    super.initState();
    _timeout = Timer(widget.snackBar.duration, widget.onDismiss);
  }

  @override
  void dispose() {
    _timeout.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snackBar = widget.snackBar;
    final theme = Theme.of(context);
    final barTheme = theme.snackBarTheme;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: IgnorePointer(
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: widget.isSuccess ? AppColors.success : AppColors.error,
                  surfaceTintColor: Colors.transparent,
                  elevation: snackBar.elevation ?? barTheme.elevation ?? 4,
                  shape:
                      snackBar.shape ??
                      barTheme.shape ??
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                  child: Padding(
                    padding:
                        snackBar.padding ??
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                    child: DefaultTextStyle(
                      style:
                          (barTheme.contentTextStyle ??
                                  theme.textTheme.bodyMedium!)
                              .copyWith(color: Colors.white),
                      child: snackBar.content,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
