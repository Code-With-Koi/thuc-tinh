import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../theme/app_tokens.dart';
import 'app_brand_mark.dart';
import 'app_card.dart';

class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Semantics(
        liveRegion: true,
        label: label,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space4),
            child: AppCard(
              hudFrame: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppBrandMark(
                    size: 36,
                    backgroundColor: colors.primaryContainer,
                    markColor: colors.onPrimaryContainer,
                  ),
                  const SizedBox(height: AppTokens.space3),
                  Text(
                    'HỆ THỐNG / ĐANG XỬ LÝ',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  FCircularProgress(semanticsLabel: label),
                  const SizedBox(height: AppTokens.space3),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
