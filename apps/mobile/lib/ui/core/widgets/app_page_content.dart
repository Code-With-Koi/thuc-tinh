import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

class AppPageContent extends StatelessWidget {
  const AppPageContent({
    super.key,
    required this.child,
    this.padding = AppTokens.pagePadding,
    this.maxWidth = AppTokens.contentMaxWidth,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
