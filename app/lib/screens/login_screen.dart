import 'package:flutter/material.dart';

import '../services/auth_and_profile_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import 'onboarding_screen.dart';
import 'status_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthAndProfileService _authService = AuthAndProfileService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _is16PlusVerified = false;
  bool _isLoading = false;
  bool _otpSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();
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
      setState(() {
        _errorMessage = 'Gửi OTP thất bại: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleVerifyOtp() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();

    if (otp.length < 6) {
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
      await _authService.verifyOtp(email: email, token: otp);
      _checkProfileAndNavigate();
    } catch (e) {
      setState(() {
        _errorMessage = 'Xác thực OTP thất bại. Vui lòng thử lại.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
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

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppPageContent(
            maxWidth: 480,
            padding: const EdgeInsets.all(AppTokens.space5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.shield_outlined, size: 56, color: colors.primary),
                const SizedBox(height: AppTokens.space3),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _is16PlusVerified,
                        onChanged: _isLoading
                            ? null
                            : (value) {
                                setState(() {
                                  _is16PlusVerified = value ?? false;
                                  if (!_is16PlusVerified) _otpSent = false;
                                });
                              },
                        title: const Text(
                          'Tôi xác nhận mình từ 16 tuổi trở lên.',
                        ),
                      ),
                      const SizedBox(height: AppTokens.space3),
                      TextField(
                        controller: _emailController,
                        enabled: _is16PlusVerified && !_otpSent && !_isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ email',
                          hintText: 'ten@vidu.vn',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      if (_otpSent) ...[
                        const SizedBox(height: AppTokens.space3),
                        TextField(
                          controller: _otpController,
                          enabled: !_isLoading,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            labelText: 'Mã đăng nhập',
                            hintText: 'Nhập mã 6 chữ số',
                            prefixIcon: Icon(Icons.password_outlined),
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
                        onPressed: !_is16PlusVerified
                            ? null
                            : (_otpSent ? _handleVerifyOtp : _handleSendOtp),
                        isLoading: _isLoading,
                        child:
                            Text(_otpSent ? 'Xác nhận mã' : 'Gửi mã đăng nhập'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
