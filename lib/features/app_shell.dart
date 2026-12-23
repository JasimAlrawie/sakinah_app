import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_strings.dart';
import '../providers/app_controller.dart';
import 'azkar/azkar_screen.dart';
import 'home/home_screen.dart';
import 'streak/streak_screen.dart';
import 'tasbeeh/tasbeeh_screen.dart';

/// Root navigation shell with sleek Material 3 bottom NavigationBar (4 tabs).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  static const List<Widget> _pages = [
    HomeScreen(),
    TasbeehScreen(),
    AzkarScreen(),
    StreakScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appControllerProvider.notifier).ensureTodayAzkarProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appControllerProvider);
    final strings = AppStrings(appState.settings.isArabic);

    return Directionality(
      textDirection:
          appState.settings.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: IndexedStack(
          index: appState.currentTabIndex,
          children: _pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: appState.currentTabIndex,
          onDestinationSelected: (index) =>
              ref.read(appControllerProvider.notifier).setTabIndex(index),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: strings.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.touch_app_outlined),
              selectedIcon: const Icon(Icons.touch_app_rounded),
              label: strings.navTasbeeh,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: strings.navAzkar,
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_fire_department_outlined),
              selectedIcon: const Icon(Icons.local_fire_department_rounded),
              label: strings.navStreak,
            ),
          ],
        ),
      ),
    );
  }
}
