import 'package:material_ui/material_ui.dart';

import '../services/auth_and_profile_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/widgets/app_brand_mark.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';
import 'onboarding_screen.dart';
import 'status_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});

  final AuthAndProfileService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthAndProfileService _authService;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _is16PlusConfirmed = false;
  bool _isLoading = false;
  bool _otpSent = false;
  bool _otpVerified = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthAndProfileService();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();
    if (!_is16PlusConfirmed) return;
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _errorMessage = 'Vui lòng nhập địa chỉ Email hợp lệ.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.sendOtpEmail(email);
      setState(() {
        _otpSent = true;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gửi OTP thất bại: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();

    if (!_is16PlusConfirmed) {
      setState(() {
        _errorMessage = 'Vui lòng xác nhận đủ 16 tuổi để tiếp tục.';
      });
      return;
    }

    if (!_otpVerified && otp.length < 6) {
      setState(() {
        _errorMessage = 'Vui lòng nhập đủ mã OTP 6 chữ số.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (!_otpVerified) {
        await _authService.verifyOtp(email: email, token: otp);
        _otpVerified = true;
      }
      await _authService.attestAge16Plus();
      await _checkProfileAndNavigate();
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = _otpVerified
              ? 'Không thể lưu xác nhận độ tuổi hoặc tải hồ sơ. Vui lòng thử lại.'
              : 'Xác thực OTP thất bại. Vui lòng thử lại.';
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _checkProfileAndNavigate() async {
    final profile = await _authService.fetchMyProfile();
    if (!mounted) return;

    if (profile != null) {
      // User cũ -> Màn hình Status (AC3)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StatusScreen(profile: profile)),
      );
    } else {
      // User mới -> Màn hình Onboarding khảo sát (AC2)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  Future<void> _signOutAfterOtp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.signOut();
      if (!mounted) return;
      setState(() {
        _is16PlusConfirmed = false;
        _otpSent = false;
        _otpVerified = false;
        _otpController.clear();
        _emailController.clear();
      });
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: AppCard(
                      hudFrame: true,
                      padding: const EdgeInsets.all(AppTokens.space3),
                      child: AppBrandMark(
                        size: 44,
                        backgroundColor: colors.primaryContainer,
                        markColor: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space3),
                  Text(
                    'HỆ THỐNG / ĐĂNG NHẬP',
                    textAlign: TextAlign.center,
                    style: context.appText.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  Text(
                    'Thức Tỉnh',
                    textAlign: TextAlign.center,
                    style: context.appText.headlineMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space1),
                  Text(
                    'Biến mục tiêu đời thực thành hành trình của bạn.',
                    textAlign: TextAlign.center,
                    style: context.appText.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space6),
                  AppCard(
                    hudFrame: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              AppIcons.shieldCheck,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: AppTokens.space2),
                            Expanded(
                              child: Text(
                                'XÁC THỰC NGƯỜI DÙNG',
                                style: context.appText.labelSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: AppTokens.space5),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _is16PlusConfirmed,
                          onChanged: _isLoading
                              ? null
                              : (value) {
                                  setState(() {
                                    _is16PlusConfirmed = value ?? false;
                                    if (!_is16PlusConfirmed && !_otpVerified) {
                                      _otpSent = false;
                                      _otpController.clear();
                                    }
                                  });
                                },
                          title: const Text(
                            'Tôi xác nhận mình từ 16 tuổi trở lên.',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: AppTokens.space5,
                            right: AppTokens.space2,
                          ),
                          child: Text(
                            'Đây là lời tự xác nhận; không cần cung cấp ngày sinh.',
                            style: context.appText.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTokens.space3),
                        TextField(
                          controller: _emailController,
                          enabled:
                              _is16PlusConfirmed && !_otpSent && !_isLoading,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Địa chỉ email',
                            hintText: 'ten@vidu.vn',
                            prefixIcon: Icon(AppIcons.envelope),
                          ),
                        ),
                        if (_otpSent) ...[
                          const SizedBox(height: AppTokens.space3),
                          TextField(
                            controller: _otpController,
                            enabled: !_isLoading && !_otpVerified,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            maxLength: 6,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(
                              labelText: 'Mã đăng nhập',
                              hintText: 'Nhập mã 6 chữ số',
                              prefixIcon: Icon(AppIcons.key),
                              counterText: '',
                            ),
                          ),
                        ],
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
                          emphasized: true,
                          onPressed: !_is16PlusConfirmed
                              ? null
                              : (_otpSent ? _handleVerifyOtp : _handleSendOtp),
                          isLoading: _isLoading,
                          child: Text(
                            _otpVerified
                                ? 'Xác nhận và tiếp tục'
                                : (_otpSent
                                      ? 'Xác nhận mã'
                                      : 'Gửi mã đăng nhập'),
                          ),
                        ),
                        if (_otpVerified)
                          TextButton(
                            onPressed: _isLoading ? null : _signOutAfterOtp,
                            child: const Text('Không tiếp tục · Đăng xuất'),
                          ),
                      ],
                    ),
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
