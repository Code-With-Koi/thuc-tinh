import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

extension AppBuildContextX on BuildContext {
  ColorScheme get appColors => Theme.of(this).colorScheme;

  TextTheme get appText => Theme.of(this).textTheme;

  bool get isCompactLayout =>
      MediaQuery.sizeOf(this).width < AppTokens.compactBreakpoint;
}
