import 'package:flutter/material.dart';

import '../models/quest_model.dart';
import '../services/quest_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_loading_view.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_state_view.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({
    super.key,
    this.questService,
    this.initialLevel = 1,
  });

  final QuestService? questService;
  final int initialLevel;

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  late final QuestService _questService = widget.questService ?? QuestService();
  late int _currentLevel = widget.initialLevel;
  bool _isLoading = true;
  List<QuestModel> _quests = [];
  String? _errorMessage;
  String? _completingQuestId;

  @override
  void initState() {
    super.initState();
    _loadDailyQuests();
  }

  Future<void> _loadDailyQuests() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final quests = await _questService.getDailyQuests();
      if (!mounted) return;
      setState(() {
        _quests = quests;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Không thể tải nhiệm vụ: ${e.toString()}';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCompleteQuest(QuestModel quest) async {
    if (quest.isCompleted ||
        _completingQuestId != null ||
        quest.verifyType == 'sensor') {
      return;
    }
    if (quest.verifyType == 'quiz' && !quest.hasQuizContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Câu hỏi quiz chưa sẵn sàng.')),
      );
      return;
    }

    var isSubmitting = false;
    try {
      final answerId = quest.verifyType == 'quiz'
          ? await showDialog<String>(
              context: context,
              builder: (context) => _QuizAnswerDialog(quest: quest),
            )
          : null;

      if (!mounted || (quest.verifyType == 'quiz' && answerId == null)) return;

      setState(() => _completingQuestId = quest.userQuestId);
      isSubmitting = true;
      final result = await _questService.completeQuest(
        quest.userQuestId,
        completionMode: quest.verifyType,
        answerId: answerId,
      );
      final xpAwarded = result['xp_awarded'] as int;
      final newLevel = result['level'] as int;
      final newXp = result['xp'] as int;
      final stat = result['stat'] as String;
      final newValue = result['new_stat_value'] as int;
      final didLevelUp = newLevel > _currentLevel;
      final unlockedStorySegments = <int>[];
      if (didLevelUp) {
        for (var level = _currentLevel + 1;
            level <= newLevel && level <= 5;
            level++) {
          if (level >= 2) unlockedStorySegments.add(level);
        }
      }

      if (!mounted) return;

      setState(() {
        _currentLevel = newLevel;
        _completingQuestId = null;
      });
      isSubmitting = false;

      await showDialog<void>(
        context: context,
        builder: (ctx) {
          final colors = Theme.of(ctx).colorScheme;
          return AlertDialog(
            icon: Icon(
              didLevelUp ? Icons.upgrade_rounded : Icons.task_alt,
              color: colors.primary,
            ),
            title: Text(
              didLevelUp ? 'Lên cấp $newLevel!' : 'Nhiệm vụ hoàn thành',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nhận được: +$xpAwarded XP',
                  style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppTokens.space2),
                Text('Chỉ số ${stat.toUpperCase()} tăng lên: $newValue'),
                const SizedBox(height: AppTokens.space2),
                Text('Cấp $newLevel · $newXp / 100 XP'),
                if (unlockedStorySegments.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space2),
                  Text(
                    'Cốt truyện chương 1 đã mở khóa: '
                    '${unlockedStorySegments.map((segment) => 'Phân đoạn $segment').join(', ')}.',
                  ),
                ],
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tiếp tục'),
              ),
            ],
          );
        },
      );

      await _loadDailyQuests();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${e.toString()}')),
      );
    } finally {
      if (mounted && isSubmitting) {
        setState(() => _completingQuestId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'HỆ THỐNG / TÁC VỤ',
          title: 'Nhiệm vụ hôm nay',
        ),
      ),
      body: SystemAtmosphereBackground(
        child: _isLoading
            ? const AppLoadingView(label: 'Đang tải nhiệm vụ')
            : _errorMessage != null
                ? AppStateView(
                    icon: Icons.cloud_off_outlined,
                    title: 'Không thể tải nhiệm vụ',
                    message: _errorMessage,
                    actionLabel: 'Thử lại',
                    onAction: _loadDailyQuests,
                  )
                : RefreshIndicator(
                    onRefresh: _loadDailyQuests,
                    color: colors.primary,
                    child: _quests.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.sizeOf(context).height * 0.65,
                                child: AppStateView(
                                  icon: Icons.checklist_outlined,
                                  title: 'Chưa có nhiệm vụ hôm nay',
                                  message:
                                      'Kéo xuống để cập nhật danh sách nhiệm vụ.',
                                  actionLabel: 'Cập nhật',
                                  onAction: _loadDailyQuests,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppTokens.space2,
                            ),
                            itemCount: _quests.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return const AppPageContent(
                                  padding: EdgeInsets.fromLTRB(
                                    AppTokens.space4,
                                    AppTokens.space3,
                                    AppTokens.space4,
                                    AppTokens.space2,
                                  ),
                                  child: AppSectionHeader(
                                    eyebrow: 'NHIỆM VỤ / HÔM NAY',
                                    title: 'Lệnh được giao',
                                    description:
                                        'Hoàn thành theo nhịp phù hợp với bạn.',
                                  ),
                                );
                              }

                              final quest = _quests[index - 1];
                              final isCompleting =
                                  _completingQuestId == quest.userQuestId;
                              final canComplete = !quest.isCompleted &&
                                  quest.verifyType != 'sensor' &&
                                  (quest.verifyType != 'quiz' ||
                                      quest.hasQuizContent) &&
                                  _completingQuestId == null;

                              return AppPageContent(
                                padding: const EdgeInsets.fromLTRB(
                                  AppTokens.space4,
                                  AppTokens.space2,
                                  AppTokens.space4,
                                  AppTokens.space2,
                                ),
                                child: AppCard(
                                  hudFrame: true,
                                  borderColor: quest.isCompleted
                                      ? colors.primary
                                      : colors.outlineVariant,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: AppTokens.space3,
                                        runSpacing: AppTokens.space2,
                                        children: [
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: colors.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppTokens.radiusInput,
                                              ),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: AppTokens.space2,
                                                vertical: AppTokens.space1,
                                              ),
                                              child: Text(
                                                quest.statLabel,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelMedium
                                                    ?.copyWith(
                                                      color: colors
                                                          .onPrimaryContainer,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          Wrap(
                                            spacing: AppTokens.space3,
                                            runSpacing: AppTokens.space2,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.schedule_outlined,
                                                    size: 18,
                                                    color:
                                                        colors.onSurfaceVariant,
                                                  ),
                                                  const SizedBox(
                                                    width: AppTokens.space1,
                                                  ),
                                                  Text(
                                                    '${quest.minutes} phút',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                          color: colors
                                                              .onSurfaceVariant,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                '+${quest.xpReward} XP',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.copyWith(
                                                      color: colors.primary,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppTokens.space3),
                                      Text(
                                        quest.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: colors.onSurface,
                                              fontWeight: FontWeight.w700,
                                              decoration: quest.isCompleted
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                      ),
                                      if (quest.verifyType == 'quiz' &&
                                          !quest.hasQuizContent) ...[
                                        const SizedBox(
                                          height: AppTokens.space2,
                                        ),
                                        Text(
                                          'Câu hỏi quiz chưa sẵn sàng.',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(color: colors.error),
                                        ),
                                      ],
                                      const SizedBox(height: AppTokens.space3),
                                      FilledButton.icon(
                                        onPressed: canComplete
                                            ? () => _handleCompleteQuest(quest)
                                            : null,
                                        icon: isCompleting
                                            ? SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: colors.onPrimary,
                                                ),
                                              )
                                            : Icon(
                                                quest.isCompleted
                                                    ? Icons.check_circle_outline
                                                    : quest.verifyType == 'quiz'
                                                        ? Icons.quiz_outlined
                                                        : Icons.task_alt,
                                              ),
                                        label: Text(
                                          quest.isCompleted
                                              ? 'Đã hoàn thành'
                                              : quest.verifyType == 'sensor'
                                                  ? 'Chưa thể xác minh'
                                                  : quest.verifyType == 'quiz'
                                                      ? 'Trả lời câu hỏi'
                                                      : 'Hoàn thành nhiệm vụ',
                                        ),
                                      ),
                                    ],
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

class _QuizAnswerDialog extends StatefulWidget {
  const _QuizAnswerDialog({required this.quest});

  final QuestModel quest;

  @override
  State<_QuizAnswerDialog> createState() => _QuizAnswerDialogState();
}

class _QuizAnswerDialogState extends State<_QuizAnswerDialog> {
  String? _selectedOptionId;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(Icons.quiz_outlined, color: colors.primary),
      title: const Text('Trả lời câu hỏi'),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: SingleChildScrollView(
          child: RadioGroup<String>(
            groupValue: _selectedOptionId,
            onChanged: (value) => setState(() => _selectedOptionId = value),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.quest.quizQuestion!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTokens.space2),
                for (final option in widget.quest.quizOptions)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: option.id,
                    title: Text(option.text),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _selectedOptionId == null
              ? null
              : () => Navigator.pop(context, _selectedOptionId),
          child: const Text('Gửi đáp án'),
        ),
      ],
    );
  }
}
