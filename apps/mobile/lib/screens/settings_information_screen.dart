import 'package:material_ui/material_ui.dart';

import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';

enum SettingsInformationPage { appInfo, policy, rights, faq }

extension on SettingsInformationPage {
  String get title => switch (this) {
    SettingsInformationPage.appInfo => 'Thông tin ứng dụng',
    SettingsInformationPage.policy => 'Chính sách',
    SettingsInformationPage.rights => 'Quyền và nghĩa vụ',
    SettingsInformationPage.faq => 'Câu hỏi thường gặp',
  };

  String get eyebrow => switch (this) {
    SettingsInformationPage.appInfo => 'HỆ THỐNG / THÔNG TIN',
    SettingsInformationPage.policy => 'HỆ THỐNG / CHÍNH SÁCH',
    SettingsInformationPage.rights => 'HỆ THỐNG / QUYỀN VÀ NGHĨA VỤ',
    SettingsInformationPage.faq => 'HỆ THỐNG / HỖ TRỢ',
  };

  IconData get icon => switch (this) {
    SettingsInformationPage.appInfo => AppIcons.sparkle,
    SettingsInformationPage.policy => AppIcons.shield,
    SettingsInformationPage.rights => AppIcons.person,
    SettingsInformationPage.faq => AppIcons.quiz,
  };
}

class SettingsInformationScreen extends StatelessWidget {
  const SettingsInformationScreen({super.key, required this.page});

  final SettingsInformationPage page;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: AppSystemTitle(eyebrow: page.eyebrow, title: page.title),
      ),
      body: SystemAtmosphereBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppTokens.space4),
            children: [
              AppPageContent(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(page.icon, color: colors.primary, size: 32),
                      const SizedBox(height: AppTokens.space3),
                      Text(
                        'Nội dung chưa khả dụng',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppTokens.space2),
                      Text(
                        'Trang này sẽ được cập nhật khi website chính thức dành cho Thức Tỉnh sẵn sàng.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
