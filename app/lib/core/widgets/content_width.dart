import 'package:flutter/material.dart';

/// Mobile-first: on wide screens (web, tablets) content stays phone-width and
/// centred.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = phone});

  /// The column width every screen uses on wide screens.
  static const phone = 560.0;

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
