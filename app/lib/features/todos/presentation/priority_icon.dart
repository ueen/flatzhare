import 'package:flutter/material.dart';

/// The priority mark: a filled, circled exclamation mark when it's a
/// priority, a faint outline when it isn't. One place, so the symbol is easy
/// to swap.
class PriorityIcon extends StatelessWidget {
  const PriorityIcon({super.key, required this.on, this.size});

  final bool on;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return on
        ? Icon(Icons.error, color: scheme.error, size: size)
        : Icon(Icons.error_outline, color: scheme.outlineVariant, size: size);
  }
}
