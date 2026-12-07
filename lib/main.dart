import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/history_provider.dart';
import 'presentation/providers/profiles_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/workout_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'services/foreground_timer_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.initCommunicationPort();
  ForegroundTimerService.initForegroundTask();

  final settingsProvider = SettingsProvider();
  await settingsProvider.load();

  final profilesProvider = ProfilesProvider();
  await profilesProvider.loadProfiles(settingsProvider);

  final historyProvider = HistoryProvider();
  await historyProvider.loadHistory();

  final workoutProvider = WorkoutProvider();
  workoutProvider.bindProviders(settingsProvider, historyProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: profilesProvider),
        ChangeNotifierProvider.value(value: historyProvider),
        ChangeNotifierProvider.value(value: workoutProvider),
      ],
      child: const MashiIntervalWalkingApp(),
    ),
  );
}

class MashiIntervalWalkingApp extends StatelessWidget {
  const MashiIntervalWalkingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.themeMode,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
