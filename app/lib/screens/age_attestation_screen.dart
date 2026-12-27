import 'package:flutter/material.dart';

import '../models/profile_model.dart';
import '../services/auth_and_profile_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';
import 'status_screen.dart';

class AgeAttestationScreen extends StatefulWidget {
  const AgeAttestationScreen({super.key, this.authService});

  final AuthAndProfileService? authService;

  @override
  State<AgeAttestationScreen> createState() => _AgeAttestationScreenState();
}

class _AgeAttestationScreenState extends State<AgeAttestationScreen> {
  late final AuthAndProfileService _authService;
  bool _isConfirmed = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthAndProfileService();
  }

  Future<void> _confirmAndContinue() async {
    if (!_isConfirmed || _isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.attestAge16Plus();
      final profile = await _authService.fetchMyProfile();
      if (!mounted) return;
      _navigateToDestination(profile);
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Không thể lưu xác nhận hoặc tải hồ sơ. Hãy thử lại khi có kết nối.';
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToDestination(ProfileModel? profile) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => profile == null
            ? const OnboardingScreen()
            : StatusScreen(profile: profile),
      ),
    );
  }

  Future<void> _signOut() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Không thể đăng xuất. Vui lòng thử lại.';
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: SystemAtmosphereBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: AppPageContent(
              maxWidth: 480,
              padding: const EdgeInsets.all(AppTokens.space5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppTokens.space6),
                  Icon(Icons.verified_user_outlined,
                      size: 44, color: colors.primary),
                  const SizedBox(height: AppTokens.space3),
                  Text(
                    'XÁC NHẬN ĐỘ TUỔI',
                    textAlign: TextAlign.center,
                    style: context.appText.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space2),
                  Text(
                    'Trước khi tiếp tục',
                    textAlign: TextAlign.center,
                    style: context.appText.headlineSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space3),
                  Text(
                    'Thức Tỉnh dành cho người từ 16 tuổi trở lên. Đây là lời tự xác nhận; ứng dụng không yêu cầu ngày sinh.',
                    textAlign: TextAlign.center,
                    style: context.appText.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space5),
                  AppCard(
                    hudFrame: true,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _isConfirmed,
                      onChanged: _isLoading
                          ? null
                          : (value) => setState(
                                () => _isConfirmed = value ?? false,
                              ),
                      title: const Text(
                        'Tôi xác nhận mình từ 16 tuổi trở lên.',
                      ),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppTokens.space3),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _errorMessage!,
                        style: context.appText.bodyMedium?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.space4),
                  AppPrimaryButton(
                    onPressed: _isConfirmed ? _confirmAndContinue : null,
                    isLoading: _isLoading,
                    child: const Text('Xác nhận và tiếp tục'),
                  ),
                  const SizedBox(height: AppTokens.space2),
                  TextButton(
                    onPressed: _isLoading ? null : _signOut,
                    child: const Text('Không đồng ý · Đăng xuất'),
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
