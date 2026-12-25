import 'package:flutter/material.dart';
import 'core/presentation/localization/app_locale.dart';
import 'core/presentation/navigation/main_shell.dart';
import 'core/presentation/theme/app_theme.dart';
import 'core/state/app_state.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.loadFromDisk();
  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocale.current,
      builder: (context, lang, _) {
        return MaterialApp(
          title: 'BioFit: Biomechanics & Nutrition',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          home: AppState.instance.isOnboarded
              ? const MainShell()
              : const OnboardingScreen(),
        );
      },
    );
  }
}
