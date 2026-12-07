import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import '../../core/constants/app_strings.dart';
import 'history_screen.dart';
import 'profiles_screen.dart';
import 'settings_screen.dart';
import 'workout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      WorkoutScreen(
        onOpenProfiles: () => setState(() => _selectedIndex = 1),
      ),
      ProfilesScreen(
        onProfileSelected: () => setState(() => _selectedIndex = 0),
      ),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    final titles = [
      AppStrings.appTitle,
      AppStrings.tabProfiles,
      AppStrings.tabHistory,
      AppStrings.tabSettings,
    ];

    return WithForegroundTask(
      child: Scaffold(
        appBar: AppBar(
          title: Text(titles[_selectedIndex]),
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer_rounded),
              label: AppStrings.tabWorkout,
            ),
            NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt_rounded),
              label: AppStrings.tabProfiles,
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: AppStrings.tabHistory,
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: AppStrings.tabSettings,
            ),
          ],
        ),
      ),
    );
  }
}
