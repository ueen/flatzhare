import 'package:flutter/material.dart';

/// The eight categorical hues (validated for neighbouring slices, light and
/// dark), one per member in the order they joined. A member keeps their colour
/// on every screen and whatever the ranking; from the ninth member on, and for
/// members who left, it is a grey.
const _lightHues = [
  Color(0xFF257DE0),
  Color(0xFFF47230),
  Color(0xFF00B894),
  Color(0xFFF2A600),
  Color(0xFFEE7FAC),
  Color(0xFF008A17),
  Color(0xFF6A4CE2),
  Color(0xFFEC4647),
];
const _darkHues = [
  Color(0xFF338CED),
  Color(0xFFE76624),
  Color(0xFF00A888),
  Color(0xFFD28E05),
  Color(0xFFE24D8B),
  Color(0xFF0AAC23),
  Color(0xFF9887EF),
  Color(0xFFEB6263),
];

/// How many members get a colour of their own.
const memberHueCount = 8;

/// The slot of a member who left or isn't known: past every hue.
const noMemberSlot = 1 << 20;

/// [id]'s place among the flat's current members, in join order.
int memberSlot(List<String> currentIds, String? id) {
  final i = currentIds.indexOf(id ?? '');
  return i < 0 ? noMemberSlot : i;
}

Color memberColor(BuildContext context, int slot) {
  final theme = Theme.of(context);
  final hues = theme.brightness == Brightness.dark ? _darkHues : _lightHues;
  return slot >= 0 && slot < hues.length
      ? hues[slot]
      : theme.colorScheme.outline;
}

/// [color] as text: a little darker on light surfaces (lighter on dark ones),
/// so a yellow or pink initial stays readable.
Color memberInk(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.15)!
    : Color.lerp(color, Colors.black, 0.25)!;

/// A member's first letter in a disc of their colour.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    required this.name,
    required this.slot,
    this.size = 40,
    super.key,
  });

  final String name;
  final int slot;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = memberColor(context, slot);
    final text = Theme.of(context).textTheme;
    // Inline in a line of text (about 18) the letter shrinks with the circle.
    final style = size < 24
        ? text.labelSmall?.copyWith(fontSize: size * 0.58, height: 1)
        : size < 36
        ? text.labelLarge
        : text.titleMedium;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(
          color: color,
          width: size < 24 ? 1.5 : (size < 36 ? 2 : 2.5),
        ),
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: style?.copyWith(
          color: memberInk(context, color),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
