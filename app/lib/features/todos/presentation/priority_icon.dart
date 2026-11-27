import 'package:flutter/material.dart';

/// The priority mark: a little fire when it's urgent ("this is burning"),
/// a faint outline when it isn't. One place, so the symbol is easy to swap.
class PriorityIcon extends StatelessWidget {
  const PriorityIcon({super.key, required this.on, this.size});

  final bool on;
  final double? size;

  static const _flame = Color(0xFFF4511E); // deep orange 600

  @override
  Widget build(BuildContext context) => on
      ? Icon(Icons.local_fire_department, color: _flame, size: size)
      : Icon(
          Icons.local_fire_department_outlined,
          color: Theme.of(context).colorScheme.outlineVariant,
          size: size,
        );
}
