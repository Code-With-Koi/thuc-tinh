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

    return Padding(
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
                color:
                    borderColor ??
                    (hudFrame ? colors.outline : foruiTheme.colors.border),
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
    );
  }
}
