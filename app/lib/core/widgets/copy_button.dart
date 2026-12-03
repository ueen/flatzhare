import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies [text] to the clipboard; the icon turns into a tick for 2 s
/// (no toast, the app has none).
class CopyButton extends StatefulWidget {
  const CopyButton({
    super.key,
    required this.text,
    required this.tooltip,
    this.tonal = true,
  });

  final String text;
  final String tooltip;

  /// Filled tonal (next to a big value) or plain (inside a card row).
  final bool tonal;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    _reset?.cancel();
    setState(() => _reset = Timer(const Duration(seconds: 2), _clear));
  }

  void _clear() {
    if (mounted) setState(() => _reset = null);
  }

  @override
  Widget build(BuildContext context) {
    final copied = _reset != null;
    final icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: Icon(copied ? Icons.check : Icons.copy, key: ValueKey(copied)),
    );
    return widget.tonal
        ? IconButton.filledTonal(
            tooltip: widget.tooltip,
            onPressed: _copy,
            icon: icon,
          )
        : IconButton(tooltip: widget.tooltip, onPressed: _copy, icon: icon);
  }
}
