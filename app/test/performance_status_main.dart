import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thuc_tinh/models/profile_model.dart';
import 'package:thuc_tinh/screens/status_screen.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

const _reduceMotion = bool.fromEnvironment('REDUCE_MOTION');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _PerformanceStatusApp());
}

class _PerformanceStatusApp extends StatelessWidget {
  const _PerformanceStatusApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: _reduceMotion),
        child: FBasicTheme(data: AppTheme.foruiLight, child: child!),
      ),
      home: StatusScreen(
        profile: ProfileModel(
          id: 'performance-profile',
          userId: 'performance-user',
          nickname: 'QA Perf',
          characterClass: 'warrior',
          level: 1,
          xp: 0,
          str: 2,
          intStat: 1,
          fin: 1,
        ),
      ),
    );
  }
}