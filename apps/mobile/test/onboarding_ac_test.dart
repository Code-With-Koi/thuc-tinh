import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thuc_tinh/models/profile_model.dart';
import 'package:thuc_tinh/screens/age_attestation_screen.dart';
import 'package:thuc_tinh/screens/auth_check_screen.dart';
import 'package:thuc_tinh/screens/login_screen.dart';
import 'package:thuc_tinh/screens/onboarding_screen.dart';
import 'package:thuc_tinh/screens/status_screen.dart';
import 'package:thuc_tinh/services/auth_and_profile_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/widgets/app_primary_button.dart';

Widget _appWithForui(Widget home) => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) =>
      FBasicTheme(data: AppTheme.foruiLight, child: child!),
  home: home,
);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://127.0.0.1:54321',
      publishableKey: 'widget-test-key',
    );
  });

  group('QA-Safety Tests for Feature 001 (Onboarding & Status)', () {
    test(
      'AC2: Verification of Initial Profile Creation & Class Stat Bonuses',
      () {
        // Warrior bonus: STR +1
        final warriorProfile = ProfileModel.fromJson({
          'id': 'test-uuid-1',
          'user_id': 'user-1',
          'nickname': 'Chiến binh Alex',
          'class': 'warrior',
          'level': 1,
          'xp': 0,
          'str': 2,
          'int': 1,
          'fin': 1,
        });

        expect(warriorProfile.level, equals(1));
        expect(warriorProfile.xp, equals(0));
        expect(warriorProfile.str, equals(2));
        expect(warriorProfile.intStat, equals(1));
        expect(warriorProfile.fin, equals(1));
        expect(warriorProfile.classNameVietnamese, equals('Chiến binh'));

        // Scholar bonus: INT +1
        final scholarProfile = ProfileModel.fromJson({
          'id': 'test-uuid-2',
          'user_id': 'user-2',
          'nickname': 'Học giả Sophia',
          'class': 'scholar',
          'level': 1,
          'xp': 0,
          'str': 1,
          'int': 2,
          'fin': 1,
        });

        expect(scholarProfile.str, equals(1));
        expect(scholarProfile.intStat, equals(2));
        expect(scholarProfile.fin, equals(1));
        expect(scholarProfile.classNameVietnamese, equals('Học giả'));

        // Merchant bonus: FIN +1
        final merchantProfile = ProfileModel.fromJson({
          'id': 'test-uuid-3',
          'user_id': 'user-3',
          'nickname': 'Thương nhân Mark',
          'class': 'merchant',
          'level': 1,
          'xp': 0,
          'str': 1,
          'int': 1,
          'fin': 2,
        });

        expect(merchantProfile.str, equals(1));
        expect(merchantProfile.intStat, equals(1));
        expect(merchantProfile.fin, equals(2));
        expect(merchantProfile.classNameVietnamese, equals('Thương nhân'));
      },
    );

    testWidgets('AC1: OTP remains unavailable until age confirmation', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService();
      await tester.pumpWidget(_appWithForui(LoginScreen(authService: service)));

      expect(
        tester.widget<TextField>(find.byType(TextField).first).enabled,
        isFalse,
      );
      expect(
        tester
            .widget<AppPrimaryButton>(find.byType(AppPrimaryButton))
            .onPressed,
        isNull,
      );

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();

      expect(
        tester.widget<TextField>(find.byType(TextField).first).enabled,
        isTrue,
      );
      expect(
        tester
            .widget<AppPrimaryButton>(find.byType(AppPrimaryButton))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('OTP success writes age attestation before onboarding', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService();
      await tester.pumpWidget(_appWithForui(LoginScreen(authService: service)));

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'new@example.test');
      await tester.tap(find.text('Gửi mã đăng nhập'));
      await tester.pump();

      expect(service.sendOtpCalls, 1);
      expect(find.byType(TextField), findsNWidgets(2));

      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Xác nhận mã'));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(service.verifyOtpCalls, 1);
      expect(service.attestCalls, 1);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('attestation retry does not consume OTP a second time', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService()..failAttest = true;
      await tester.pumpWidget(_appWithForui(LoginScreen(authService: service)));

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField).first,
        'retry@example.test',
      );
      await tester.tap(find.text('Gửi mã đăng nhập'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Xác nhận mã'));
      await tester.pump(const Duration(milliseconds: 110));

      expect(service.verifyOtpCalls, 1);
      expect(service.attestCalls, 1);
      expect(
        find.textContaining('Không thể lưu xác nhận độ tuổi'),
        findsOneWidget,
      );

      service.failAttest = false;
      await tester.ensureVisible(find.text('Xác nhận và tiếp tục'));
      await tester.pump();
      await tester.tap(find.text('Xác nhận và tiếp tục'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(service.verifyOtpCalls, 1);
      expect(service.attestCalls, 2);
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('withdrawing before OTP verification allows changing email', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService();
      await tester.pumpWidget(_appWithForui(LoginScreen(authService: service)));

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField).first,
        'first@example.test',
      );
      await tester.tap(find.text('Gửi mã đăng nhập'));
      await tester.pump(const Duration(milliseconds: 110));
      expect(find.byType(TextField), findsNWidgets(2));

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      await tester.enterText(find.byType(TextField), 'second@example.test');
      await tester.tap(find.text('Gửi mã đăng nhập'));
      await tester.pump(const Duration(milliseconds: 110));

      expect(service.sendOtpCalls, 2);
    });

    testWidgets('user can sign out after OTP instead of attesting', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService()..failAttest = true;
      await tester.pumpWidget(_appWithForui(LoginScreen(authService: service)));

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'exit@example.test');
      await tester.tap(find.text('Gửi mã đăng nhập'));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.enterText(find.byType(TextField).last, '123456');
      await tester.tap(find.text('Xác nhận mã'));
      await tester.pump();
      expect(service.sessionActive, isTrue);

      await tester.ensureVisible(find.text('Không tiếp tục · Đăng xuất'));
      await tester.pump();
      await tester.tap(find.text('Không tiếp tục · Đăng xuất'));
      await tester.pump(const Duration(milliseconds: 110));

      expect(service.sessionActive, isFalse);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('existing session without attestation is gated before route', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService(hasSession: true);
      await tester.pumpWidget(
        _appWithForui(AuthCheckScreen(authService: service)),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(service.statusCalls, 1);
      expect(find.byType(AgeAttestationScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.byType(StatusScreen), findsNothing);

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      await tester.tap(find.text('Xác nhận và tiếp tục'));
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(service.attestCalls, 1);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('current attestation lets existing profile reach status', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService(
        hasSession: true,
        hasAttestation: true,
        profile: _testProfile(),
      );
      await tester.pumpWidget(
        _appWithForui(AuthCheckScreen(authService: service)),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(find.byType(StatusScreen), findsOneWidget);
      expect(find.byType(AgeAttestationScreen), findsNothing);
      expect(service.attestCalls, 0);
    });

    testWidgets('failed age write keeps the session behind the gate', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService()..failAttest = true;
      await tester.pumpWidget(
        _appWithForui(AgeAttestationScreen(authService: service)),
      );

      await tester.tap(find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'));
      await tester.pump();
      await tester.tap(find.text('Xác nhận và tiếp tục'));
      await tester.pump(const Duration(milliseconds: 110));

      expect(find.byType(AgeAttestationScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.textContaining('Không thể lưu xác nhận'), findsOneWidget);
    });

    testWidgets('declining age confirmation signs out to login', (
      tester,
    ) async {
      final service = _FakeAuthAndProfileService(hasSession: true);
      await tester.pumpWidget(
        _appWithForui(AgeAttestationScreen(authService: service)),
      );

      expect(
        tester
            .widget<AppPrimaryButton>(find.byType(AppPrimaryButton))
            .onPressed,
        isNull,
      );
      await tester.ensureVisible(find.text('Không đồng ý · Đăng xuất'));
      await tester.pump();
      await tester.tap(find.text('Không đồng ý · Đăng xuất'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(service.sessionActive, isFalse);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('age gate scrolls at narrow width and large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _FakeAuthAndProfileService();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: AgeAttestationScreen(authService: service),
          builder: (context, child) => FBasicTheme(
            data: AppTheme.foruiLight,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.8)),
              child: child!,
            ),
          ),
        ),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(
        find.text('Tôi xác nhận mình từ 16 tuổi trở lên.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}

ProfileModel _testProfile() => ProfileModel(
  id: 'profile-1',
  userId: 'user-1',
  nickname: 'Tân thủ',
  characterClass: 'warrior',
  level: 1,
  xp: 0,
  str: 2,
  intStat: 1,
  fin: 1,
);

class _FakeAuthAndProfileService extends AuthAndProfileService {
  _FakeAuthAndProfileService({
    bool hasSession = false,
    this.hasAttestation = false,
    this.profile,
  }) : sessionActive = hasSession;

  bool sessionActive;
  bool hasAttestation;
  bool failAttest = false;
  ProfileModel? profile;
  int sendOtpCalls = 0;
  int verifyOtpCalls = 0;
  int statusCalls = 0;
  int attestCalls = 0;

  @override
  bool get hasSession => sessionActive;

  @override
  Future<bool> hasCurrentAgeAttestation() async {
    statusCalls++;
    return hasAttestation;
  }

  @override
  Future<void> attestAge16Plus() async {
    attestCalls++;
    if (failAttest) throw Exception('network unavailable');
    hasAttestation = true;
  }

  @override
  Future<void> sendOtpEmail(String email) async {
    sendOtpCalls++;
  }

  @override
  Future<void> verifyOtp({required String email, required String token}) async {
    verifyOtpCalls++;
    sessionActive = true;
  }

  @override
  Future<ProfileModel?> fetchMyProfile() async => profile;

  @override
  Future<void> signOut() async {
    sessionActive = false;
  }
}
