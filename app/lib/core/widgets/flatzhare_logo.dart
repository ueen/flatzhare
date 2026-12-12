import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The Flatzhare logo: a house whose roof turns into a Z, with a window for
/// each flatmate. Drawn from the same geometry as `branding/logo.svg` (and
/// `logo-dark.svg` on a dark theme), so it is sharp at any size and needs no
/// asset or SVG package.
class FlatzhareLogo extends StatelessWidget {
  const FlatzhareLogo({super.key, this.width = 120});

  final double width;

  /// The SVG's viewBox: 17.8 24.6 171.0 160.4.
  static const _box = Rect.fromLTWH(17.8, 24.6, 171, 160.4);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Flatzhare',
      image: true,
      child: CustomPaint(
        size: Size(width, width * _box.height / _box.width),
        painter: _LogoPainter(dark ? _LogoColors.dark : _LogoColors.light),
      ),
    );
  }
}

class _LogoColors {
  const _LogoColors(this.house, this.windows, this.roof, this.z);

  final Color house;
  final List<Color> windows;
  final Color roof;
  final Color z;

  static const light = _LogoColors(
    Color(0xFFA0F2DD),
    [
      Color(0xFF257DE0),
      Color(0xFFF2A600),
      Color(0xFFEE7FAC),
      Color(0xFFF47230),
    ],
    Color(0xFFA0F2DD),
    Color(0xFF1F5A4E),
  );

  static const dark = _LogoColors(
    Color(0xFF3FA28C),
    [
      Color(0xFF4D97EA),
      Color(0xFFF2B53A),
      Color(0xFFF29BBE),
      Color(0xFFF68A52),
    ],
    Color(0xFF3FA28C),
    Color(0xFFDDF3EC),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.colors);

  final _LogoColors colors;

  static Path _polygon(List<double> xy) {
    final path = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i], xy[i + 1]);
    }
    return path..close();
  }

  /// Fills [path] and strokes it in the same colour with round joins, like
  /// the SVG's `stroke-linejoin="round"`, which rounds the corners.
  /// With [blur], both are blurred by that sigma (for the roof's shadow).
  static void _blob(
    Canvas canvas,
    Path path,
    Color color,
    double stroke, {
    double? blur,
  }) {
    final mask = blur == null ? null : MaskFilter.blur(BlurStyle.normal, blur);
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..maskFilter = mask,
      )
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..maskFilter = mask
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeJoin = StrokeJoin.round,
      );
  }

  /// Runs [draw] rotated by [degrees] around ([cx], [cy]).
  static void _rotated(
    Canvas canvas,
    double degrees,
    double cx,
    double cy,
    void Function() draw,
  ) {
    canvas
      ..save()
      ..translate(cx, cy)
      ..rotate(degrees * math.pi / 180)
      ..translate(-cx, -cy);
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    const box = FlatzhareLogo._box;
    canvas
      ..save()
      ..scale(size.width / box.width)
      ..translate(-box.left, -box.top);

    _rotated(canvas, 1, 100, 110, () {
      _blob(
        canvas,
        _polygon([38, 75.7, 100, 37, 162, 75.7, 162, 170, 38, 170]),
        colors.house,
        12,
      );
    });

    // x, y, width, height, rotation.
    const windows = [
      (56.0, 83.0, 22.0, 16.0, -3.0),
      (88.0, 72.0, 20.0, 16.0, 2.0),
      (136.0, 110.0, 20.0, 24.0, -2.0),
      (101.0, 126.0, 28.0, 20.0, 3.0),
    ];
    for (final (i, (x, y, w, h, deg)) in windows.indexed) {
      _rotated(canvas, deg, x + w / 2, y + h / 2, () {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            const Radius.circular(5),
          ),
          Paint()..color = colors.windows[i],
        );
      });
    }

    final roof = _polygon([31.1, 85.3, 102.4, 40.8, 97.6, 33.2, 26.4, 77.7]);
    // The roof is the house's colour; a soft shadow below it sets it apart.
    canvas
      ..saveLayer(null, Paint()..color = const Color(0x47000000))
      ..translate(1.2, 2.2);
    _blob(canvas, roof, const Color(0xFF17211E), 9, blur: 1.1);
    canvas.restore();
    _blob(canvas, roof, colors.roof, 9);
    _blob(
      canvas,
      _polygon([
        97.6, 40.8, 161, 80.4, 33.2, 127.9, 110.9, 176.5, //
        115.7, 168.9, 52.4, 129.3, 180.2, 81.8, 102.4, 33.2,
      ]),
      colors.z,
      9,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.colors != colors;
}
