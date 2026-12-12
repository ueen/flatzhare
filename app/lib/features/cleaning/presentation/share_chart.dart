import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A ring of [values] in [colors] with [center] in the middle: who did how
/// much. Used by the Putzplan history and the tallies.
class ShareDonut extends StatelessWidget {
  const ShareDonut({
    super.key,
    required this.values,
    required this.colors,
    required this.center,
    this.dimension = 168,
  });

  final List<double> values;
  final List<Color> colors;
  final Widget center;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SizedBox.square(
        dimension: dimension,
        child: CustomPaint(
          painter: DonutPainter(
            values: values,
            colors: colors,
            gapColor: theme.cardTheme.color ?? scheme.surfaceContainerLow,
            emptyColor: scheme.surfaceContainerHighest,
            thickness: dimension < 150 ? 20 : 26,
          ),
          child: Center(child: center),
        ),
      ),
    );
  }
}

/// One legend row under a [ShareDonut]: a dot in the member's colour, the
/// name, a [detail] line under it and the [share] at the end.
class ShareLegendRow extends StatelessWidget {
  const ShareLegendRow({
    super.key,
    required this.color,
    required this.label,
    required this.detail,
    required this.share,
  });

  final Color color;
  final String label;
  final Widget detail;
  final String share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, overflow: TextOverflow.ellipsis),
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  child: detail,
                ),
              ],
            ),
          ),
          Text(share, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

/// A ring of [values] with a thin gap between slices.
@visibleForTesting
class DonutPainter extends CustomPainter {
  DonutPainter({
    required this.values,
    required this.colors,
    required this.gapColor,
    required this.emptyColor,
    this.thickness = 26,
  });

  final List<double> values;
  final List<Color> colors;
  final Color gapColor;
  final Color emptyColor;
  final double thickness;

  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2 - thickness / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = emptyColor);
      return;
    }
    final shown = values.where((v) => v > 0).length;
    final gap = shown > 1 ? _gap / radius : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0.0, sweep - gap),
        false,
        paint..color = colors[i],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter old) =>
      old.values.toString() != values.toString() ||
      old.colors.toString() != colors.toString() ||
      old.gapColor != gapColor ||
      old.thickness != thickness;
}
