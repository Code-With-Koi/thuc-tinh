import 'package:material_ui/material_ui.dart';

class AppBrandMark extends StatelessWidget {
  const AppBrandMark({
    super.key,
    required this.size,
    required this.backgroundColor,
    required this.markColor,
    this.cornerRadiusFactor = 0.22,
  });

  final double size;
  final Color backgroundColor;
  final Color markColor;
  final double cornerRadiusFactor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _AppBrandMarkPainter(
          backgroundColor: backgroundColor,
          markColor: markColor,
          cornerRadiusFactor: cornerRadiusFactor,
        ),
      ),
    );
  }
}

class _AppBrandMarkPainter extends CustomPainter {
  const _AppBrandMarkPainter({
    required this.backgroundColor,
    required this.markColor,
    required this.cornerRadiusFactor,
  });

  final Color backgroundColor;
  final Color markColor;
  final double cornerRadiusFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    if (unit <= 0) return;

    final background = Paint()..color = backgroundColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(unit * cornerRadiusFactor),
      ),
      background,
    );

    final stroke = Paint()
      ..color = markColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = unit * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final portal = Path()
      ..moveTo(unit * 0.29, unit * 0.77)
      ..lineTo(unit * 0.29, unit * 0.46)
      ..cubicTo(
        unit * 0.29,
        unit * 0.31,
        unit * 0.38,
        unit * 0.24,
        unit * 0.50,
        unit * 0.24,
      )
      ..cubicTo(
        unit * 0.62,
        unit * 0.24,
        unit * 0.71,
        unit * 0.31,
        unit * 0.71,
        unit * 0.46,
      )
      ..lineTo(unit * 0.71, unit * 0.77);
    canvas.drawPath(portal, stroke);

    final ascent = Path()
      ..moveTo(unit * 0.38, unit * 0.67)
      ..lineTo(unit * 0.46, unit * 0.58)
      ..lineTo(unit * 0.53, unit * 0.63)
      ..lineTo(unit * 0.60, unit * 0.53);
    canvas.drawPath(ascent, stroke);
  }

  @override
  bool shouldRepaint(_AppBrandMarkPainter oldDelegate) {
    return backgroundColor != oldDelegate.backgroundColor ||
        markColor != oldDelegate.markColor ||
        cornerRadiusFactor != oldDelegate.cornerRadiusFactor;
  }
}
