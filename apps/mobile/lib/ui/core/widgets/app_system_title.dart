import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'app_brand_mark.dart';

class AppSystemTitle extends StatelessWidget {
  const AppSystemTitle({super.key, required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final showEyebrow = MediaQuery.textScalerOf(context).scale(12) <= 16;

    return Semantics(
      header: true,
      child: Row(
        children: [
          ExcludeSemantics(
            child: AppBrandMark(
              size: 32,
              backgroundColor: colors.primaryContainer,
              markColor: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppTokens.space2),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showEyebrow)
                  Text(
                    eyebrow.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
