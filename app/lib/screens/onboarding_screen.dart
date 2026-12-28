import 'package:material_ui/material_ui.dart';

import '../services/auth_and_profile_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/utils/character_class_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';
import 'status_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final AuthAndProfileService _authService = AuthAndProfileService();
  final TextEditingController _nicknameController = TextEditingController();

  int _currentStep = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // Survey Data
  String _selectedGoal = 'STR'; // STR, INT, FIN
  int _selectedFreeMinutes = 15; // 5, 15, 30
  String _selectedActivityLevel =
      'Vừa phải'; // Ít vận động, Vừa phải, Thường xuyên
  String _selectedClass = 'warrior'; // warrior, scholar, merchant

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _handleCompleteOnboarding() async {
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      setState(() {
        _errorMessage = 'Vui lòng nhập Tên nhân vật.';
        _currentStep = 0;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _authService.createInitialProfile(
        nickname: nickname,
        characterClass: _selectedClass,
        goal: _selectedGoal,
        freeMinutes: _selectedFreeMinutes,
        activityLevel: _selectedActivityLevel,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StatusScreen(profile: profile)),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Tạo nhân vật thất bại: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildStep0Nickname() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'HIỆU CHUẨN / 01',
          title: 'Danh tính nhân vật',
          description: 'Nhập tên hoặc danh xưng đại diện cho bạn.',
        ),
        const SizedBox(height: AppTokens.space4),
        TextField(
          controller: _nicknameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Tên nhân vật',
            hintText: 'Ví dụ: Minh Anh',
            prefixIcon: Icon(AppIcons.person),
          ),
        ),
      ],
    );
  }

  Widget _buildStep1Survey() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'KHẢO SÁT / 02',
          title: 'Mục tiêu đời thực',
          description:
              'Hệ thống dùng lựa chọn của bạn để gợi ý nhiệm vụ phù hợp.',
        ),
        const SizedBox(height: AppTokens.space5),
        Text('Mục tiêu ưu tiên', style: context.appText.titleSmall),
        const SizedBox(height: AppTokens.space2),
        Wrap(
          spacing: AppTokens.space2,
          runSpacing: AppTokens.space2,
          children: [
            _buildChoiceChip(
              'STR · Thể lực',
              _selectedGoal == 'STR',
              () => setState(() => _selectedGoal = 'STR'),
            ),
            _buildChoiceChip(
              'INT · Trí tuệ',
              _selectedGoal == 'INT',
              () => setState(() => _selectedGoal = 'INT'),
            ),
            _buildChoiceChip(
              'FIN · Tài chính',
              _selectedGoal == 'FIN',
              () => setState(() => _selectedGoal = 'FIN'),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space5),
        Text('Thời gian rảnh mỗi ngày', style: context.appText.titleSmall),
        const SizedBox(height: AppTokens.space2),
        Wrap(
          spacing: AppTokens.space2,
          runSpacing: AppTokens.space2,
          children: [
            _buildChoiceChip(
              '5 phút',
              _selectedFreeMinutes == 5,
              () => setState(() => _selectedFreeMinutes = 5),
            ),
            _buildChoiceChip(
              '15 phút',
              _selectedFreeMinutes == 15,
              () => setState(() => _selectedFreeMinutes = 15),
            ),
            _buildChoiceChip(
              '30 phút',
              _selectedFreeMinutes == 30,
              () => setState(() => _selectedFreeMinutes = 30),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space5),
        Text('Mức độ vận động hiện tại', style: context.appText.titleSmall),
        const SizedBox(height: AppTokens.space2),
        Wrap(
          spacing: AppTokens.space2,
          runSpacing: AppTokens.space2,
          children: [
            _buildChoiceChip(
              'Ít vận động',
              _selectedActivityLevel == 'Ít vận động',
              () => setState(() => _selectedActivityLevel = 'Ít vận động'),
            ),
            _buildChoiceChip(
              'Vừa phải',
              _selectedActivityLevel == 'Vừa phải',
              () => setState(() => _selectedActivityLevel = 'Vừa phải'),
            ),
            _buildChoiceChip(
              'Thường xuyên',
              _selectedActivityLevel == 'Thường xuyên',
              () => setState(() => _selectedActivityLevel = 'Thường xuyên'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2ClassSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'CHỨC NGHIỆP / 03',
          title: 'Chọn hướng phát triển',
          description: 'Chọn định hướng nhiệm vụ phù hợp với mục tiêu của bạn.',
        ),
        const SizedBox(height: AppTokens.space4),
        _buildClassCard(
          classKey: 'warrior',
          title: 'Chiến binh (Warrior)',
          statBonus: 'STR +1 (Tổng: STR=2, INT=1, FIN=1)',
          description: 'Rèn luyện thể lực, dẻo dai và sức bền đời thực.',
        ),
        const SizedBox(height: AppTokens.space3),
        _buildClassCard(
          classKey: 'scholar',
          title: 'Học giả (Scholar)',
          statBonus: 'INT +1 (Tổng: STR=1, INT=2, FIN=1)',
          description: 'Nâng cao tư duy, học tập, đọc sách và tập trung.',
        ),
        const SizedBox(height: AppTokens.space3),
        _buildClassCard(
          classKey: 'merchant',
          title: 'Thương nhân (Merchant)',
          statBonus: 'FIN +1 (Tổng: STR=1, INT=1, FIN=2)',
          description:
              'Quản lý tài chính cá nhân, tiết kiệm và quản lý chi tiêu.',
        ),
      ],
    );
  }

  Widget _buildChoiceChip(String label, bool isSelected, VoidCallback onTap) {
    final colors = context.appColors;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: colors.primaryContainer,
      backgroundColor: colors.surfaceContainerHighest,
      labelStyle: TextStyle(
        color: isSelected ? colors.onPrimaryContainer : colors.onSurface,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: isSelected ? colors.primary : colors.outlineVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      ),
    );
  }

  Widget _buildClassCard({
    required String classKey,
    required String title,
    required String statBonus,
    required String description,
  }) {
    final isSelected = _selectedClass == classKey;
    final colors = context.appColors;

    return Semantics(
      button: true,
      selected: isSelected,
      child: AppCard(
        padding: EdgeInsets.zero,
        borderColor: isSelected ? colors.primary : colors.outlineVariant,
        hudFrame: isSelected,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          onTap: () => setState(() => _selectedClass = classKey),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.space4),
            child: Row(
              children: [
                Icon(
                  CharacterClassIcons.forClass(classKey),
                  size: 32,
                  color: colors.primary,
                ),
                const SizedBox(width: AppTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space1),
                      Text(
                        statBonus,
                        style: context.appText.bodySmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space1),
                      Text(
                        description,
                        style: context.appText.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: AppTokens.space2),
                  Icon(AppIcons.check, color: colors.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final nextLabel = _currentStep == 2 ? 'Tạo nhân vật' : 'Tiếp theo';

    void continueOnboarding() {
      if (_isLoading) return;
      if (_currentStep == 0 && _nicknameController.text.trim().isEmpty) {
        setState(() => _errorMessage = 'Vui lòng nhập tên nhân vật.');
        return;
      }

      if (_currentStep < 2) {
        setState(() {
          _errorMessage = null;
          _currentStep++;
        });
      } else {
        _handleCompleteOnboarding();
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'HIỆU CHUẨN / HỒ SƠ',
          title: 'Tạo nhân vật',
        ),
      ),
      body: SystemAtmosphereBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space4,
                  AppTokens.space2,
                  AppTokens.space4,
                  0,
                ),
                child: AppCard(
                  hudFrame: true,
                  padding: const EdgeInsets.all(AppTokens.space3),
                  child: Column(
                    children: [
                      AppSectionHeader(
                        eyebrow: 'TIẾN TRÌNH / ${_currentStep + 1} / 3',
                        title: 'Hiệu chuẩn nhân vật',
                      ),
                      const SizedBox(height: AppTokens.space2),
                      Semantics(
                        label: 'Tiến trình tạo nhân vật',
                        value: '${_currentStep + 1} trên 3',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusInput,
                          ),
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: (_currentStep + 1) / 3,
                            color: colors.primary,
                            backgroundColor: colors.surface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTokens.space4),
                  child: AppPageContent(
                    padding: EdgeInsets.zero,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_currentStep == 0) _buildStep0Nickname(),
                        if (_currentStep == 1) _buildStep1Survey(),
                        if (_currentStep == 2) _buildStep2ClassSelection(),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: AppTokens.space4),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: context.appText.bodyMedium?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTokens.space4),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final useVerticalLayout =
                        constraints.maxWidth < 360 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18;
                    final continueButton = AppPrimaryButton(
                      emphasized: true,
                      onPressed: continueOnboarding,
                      isLoading: _isLoading,
                      child: Text(nextLabel),
                    );

                    if (_currentStep == 0) return continueButton;

                    final backButton = OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () => setState(() {
                              _errorMessage = null;
                              _currentStep--;
                            }),
                      child: const Text('Quay lại'),
                    );

                    if (useVerticalLayout) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          backButton,
                          const SizedBox(height: AppTokens.space2),
                          continueButton,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: backButton),
                        const SizedBox(width: AppTokens.space2),
                        Expanded(flex: 2, child: continueButton),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
