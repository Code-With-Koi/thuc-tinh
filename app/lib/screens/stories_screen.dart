import 'package:flutter/material.dart';

import '../models/story_model.dart';
import '../services/story_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_loading_view.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_state_view.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key, this.storyService});

  final StoryService? storyService;

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  late final StoryService _storyService = widget.storyService ?? StoryService();
  bool _isLoading = true;
  List<StoryModel> _stories = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final stories = await _storyService.getUnlockedStories();
      if (!mounted) return;
      setState(() {
        _stories = stories;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không thể tải cốt truyện: ${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showStoryDetail(StoryModel story) async {
    if (!story.unlocked) return;
    final colors = context.appColors;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusFeature),
        ),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(AppTokens.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.outline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Đóng truyện',
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space3),
              Text(
                story.title,
                style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppTokens.space3),
              AppCard(
                hudFrame: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome_outlined,
                            color: colors.primary),
                        const SizedBox(width: AppTokens.space2),
                        Text(
                          'Lời mở đầu Hệ thống',
                          style: Theme.of(sheetContext)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space2),
                    Text(
                      story.intro,
                      style:
                          Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                                fontStyle: FontStyle.italic,
                              ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space5),
              Text(
                story.body?.isNotEmpty == true
                    ? story.body!
                    : 'Nội dung chương này chưa được cập nhật.',
                style: Theme.of(sheetContext).textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface,
                      height: 1.6,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'KHO LƯU TRỮ / CHƯƠNG 01',
          title: 'Cốt truyện chương 1',
        ),
      ),
      body: SystemAtmosphereBackground(
        child: _isLoading
            ? const AppLoadingView(label: 'Đang tải cốt truyện')
            : _errorMessage != null
                ? AppStateView(
                    icon: Icons.cloud_off_outlined,
                    title: 'Không thể tải cốt truyện',
                    message: _errorMessage,
                    actionLabel: 'Thử lại',
                    onAction: _loadStories,
                  )
                : RefreshIndicator(
                    onRefresh: _loadStories,
                    color: colors.primary,
                    child: _stories.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.sizeOf(context).height * 0.65,
                                child: AppStateView(
                                  icon: Icons.menu_book_outlined,
                                  title: 'Chưa có chương truyện',
                                  message:
                                      'Nội dung sẽ xuất hiện khi nhân vật mở khóa chương đầu tiên.',
                                  actionLabel: 'Cập nhật',
                                  onAction: _loadStories,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppTokens.space2,
                            ),
                            itemCount: _stories.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return AppPageContent(
                                  padding: const EdgeInsets.fromLTRB(
                                    AppTokens.space4,
                                    AppTokens.space3,
                                    AppTokens.space4,
                                    AppTokens.space2,
                                  ),
                                  child: AppSectionHeader(
                                    eyebrow: 'LƯU TRỮ / TIẾN TRÌNH',
                                    title: 'Các phân đoạn đã ghi nhận',
                                    description:
                                        'Nội dung mở theo cấp nhân vật.',
                                    trailing: Text(
                                      '${_stories.where((story) => story.unlocked).length}/${_stories.length}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: colors.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                );
                              }

                              final story = _stories[index - 1];

                              return AppPageContent(
                                padding: const EdgeInsets.fromLTRB(
                                  AppTokens.space4,
                                  AppTokens.space2,
                                  AppTokens.space4,
                                  AppTokens.space2,
                                ),
                                child: AppCard(
                                  hudFrame: story.unlocked,
                                  borderColor: story.unlocked
                                      ? colors.primary
                                      : colors.outlineVariant,
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundColor: story.unlocked
                                          ? colors.primaryContainer
                                          : colors.surface,
                                      child: Icon(
                                        story.unlocked
                                            ? Icons.menu_book_outlined
                                            : Icons.lock_outline,
                                        color: story.unlocked
                                            ? colors.onPrimaryContainer
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                    title: Text(
                                      story.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            color: colors.onSurface,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppTokens.space1,
                                      ),
                                      child: Text(
                                        story.unlocked
                                            ? story.intro
                                            : 'Mở khóa ở cấp ${story.requiredLevel}',
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    trailing: story.unlocked
                                        ? Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                            color: colors.primary,
                                          )
                                        : null,
                                    onTap: story.unlocked
                                        ? () => _showStoryDetail(story)
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
      ),
    );
  }
}
