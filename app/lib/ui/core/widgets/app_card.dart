import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../theme/app_tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.space4),
    this.margin = EdgeInsets.zero,
    this.borderRadius = AppTokens.radiusCard,
    this.borderColor,
    this.hudFrame = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final Color? borderColor;
  final bool hudFrame;

  @override
  Widget build(BuildContext context) {
    final foruiTheme = FTheme.of(context);
    final colors = Theme.of(context).colorScheme;

    return CustomPaint(
      foregroundPainter: hudFrame
          ? _HudCornerPainter(color: colors.primary, radius: borderRadius)
          : null,
      child: Padding(
        padding: margin,
        child: FCard(
          style: FCardStyle(
            decoration: ShapeDecoration(
              color: foruiTheme.colors.card.withAlpha(
                colors.brightness == Brightness.dark ? 242 : 248,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                side: BorderSide(
                  color: borderColor ?? foruiTheme.colors.border,
                  width: borderColor == null ? 1 : 1.5,
                ),
              ),
            ),
            titleTextStyle: foruiTheme.cardStyle.titleTextStyle,
            subtitleTextStyle: foruiTheme.cardStyle.subtitleTextStyle,
            padding: EdgeInsets.zero,
          ),
          child: Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class _HudCornerPainter extends CustomPainter {
  const _HudCornerPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withAlpha(190)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.square;
    final horizontalLength = math.min(
      12.0,
      math.max(0.0, (size.width - (radius * 2) - 8) / 2),
    );
    final verticalLength = math.min(
      12.0,
      math.max(0.0, (size.height - (radius * 2) - 8) / 2),
    );
    const inset = 1.5;

    if (horizontalLength > 0) {
      canvas
        ..drawLine(
          Offset(radius, inset),
          Offset(radius + horizontalLength, inset),
          paint,
        )
        ..drawLine(
          Offset(size.width - radius, inset),
          Offset(size.width - radius - horizontalLength, inset),
          paint,
        )
        ..drawLine(
          Offset(radius, size.height - inset),
          Offset(radius + horizontalLength, size.height - inset),
          paint,
        )
        ..drawLine(
          Offset(size.width - radius, size.height - inset),
          Offset(size.width - radius - horizontalLength, size.height - inset),
          paint,
        );
    }

    if (verticalLength > 0) {
      canvas
        ..drawLine(
          Offset(inset, radius),
          Offset(inset, radius + verticalLength),
          paint,
        )
        ..drawLine(
          Offset(size.width - inset, radius),
          Offset(size.width - inset, radius + verticalLength),
          paint,
        )
        ..drawLine(
          Offset(inset, size.height - radius),
          Offset(inset, size.height - radius - verticalLength),
          paint,
        )
        ..drawLine(
          Offset(size.width - inset, size.height - radius),
          Offset(size.width - inset, size.height - radius - verticalLength),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _HudCornerPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
