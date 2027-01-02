import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino_ui;
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/notification_service.dart';
import 'screens/auth_check_screen.dart';
import 'ui/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String supabaseUrl = const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://127.0.0.1:54321',
  );

  // Automatically map localhost/127.0.0.1 to 10.0.2.2 for Android Emulator
  try {
    if (Platform.isAndroid) {
      supabaseUrl = supabaseUrl
          .replaceAll('127.0.0.1', '10.0.2.2')
          .replaceAll('localhost', '10.0.2.2');
    }
  } catch (_) {
    // Non-io environments
  }

  const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_default',
  );

  // Initialize Supabase client configuration
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);

  runApp(const ThucTinhApp());
  unawaited(NotificationService.init());
}

class ThucTinhApp extends StatelessWidget {
  const ThucTinhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thức Tỉnh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      locale: const Locale('vi'),
      localizationsDelegates: const [
        ...FLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        cupertino_ui.GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('vi')],
      builder: (context, child) {
        final brightness = MediaQuery.platformBrightnessOf(context);
        return FBasicTheme(
          data: brightness == Brightness.dark
              ? AppTheme.foruiDark
              : AppTheme.foruiLight,
          child: child!,
        );
      },
      home: const AuthCheckScreen(),
    );
  }
}
