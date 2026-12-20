import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app/app.dart';
import 'app/di.dart';
import 'app/locale_controller.dart';
import 'app/theme_controller.dart';
import 'core/utils/local_notifier.dart';
import 'features/onboarding/viewmodel/onboarding_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Uygulama yalnız dikey kullanılır (manifest'te de screenOrientation).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting();
  final theme = ThemeController();
  final locale = LocaleController();
  final onboarding = OnboardingViewModel();
  await Future.wait([theme.load(), locale.load(), onboarding.load()]);
  final deps = AppDependencies();
  // "Beni hatırla" kontrolü açılış kapısında (SplashPage) yapılır.
  runApp(
    BendeVarApp(
      deps: deps,
      themeController: theme,
      localeController: locale,
      onboarding: onboarding,
      notifier: LocalNotifier(),
    ),
  );
}