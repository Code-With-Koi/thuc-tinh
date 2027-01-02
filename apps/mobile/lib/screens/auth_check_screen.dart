import 'package:material_ui/material_ui.dart';

import '../services/auth_and_profile_service.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';
import 'status_screen.dart';
import 'age_attestation_screen.dart';
import '../ui/core/widgets/app_loading_view.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key, this.authService});

  final AuthAndProfileService? authService;

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  late final AuthAndProfileService _authService;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthAndProfileService();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    if (!_authService.hasSession) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    try {
      final hasCurrentAttestation =
          await _authService.hasCurrentAgeAttestation();
      if (!mounted) return;

      if (!hasCurrentAttestation) {
        _showAgeAttestation();
        return;
      }

      final profile = await _authService.fetchMyProfile();
      if (!mounted) return;

      if (profile != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => StatusScreen(profile: profile)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        );
      }
    } catch (_) {
      if (mounted) _showAgeAttestation();
    }
  }

  void _showAgeAttestation() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AgeAttestationScreen(authService: _authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SystemAtmosphereBackground(
        child: SafeArea(
          child: AppLoadingView(label: 'Đang đồng bộ hồ sơ'),
        ),
      ),
    );
  }
}
