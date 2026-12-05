import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../controllers/app_controller.dart';
import '../../core/app_theme.dart';
import '../alerts/alerts_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../flood/flood_map_screen.dart';
import '../more/more_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PageStorageBucket _bucket = PageStorageBucket();

  late final List<Widget> _pages = const <Widget>[
    DashboardScreen(key: PageStorageKey<String>('dashboard')),
    FloodMapScreen(key: PageStorageKey<String>('map')),
    HistoryScreen(key: PageStorageKey<String>('history')),
    AlertsScreen(key: PageStorageKey<String>('alerts')),
    MoreScreen(key: PageStorageKey<String>('more')),
  ];

  @override
  Widget build(BuildContext context) {
    final int selectedIndex =
        context.select<AppController, int>((AppController c) {
      return c.selectedTab.clamp(0, 4);
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF4FAFC),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        backgroundColor: AppColors.background,
        body: PageStorage(
          bucket: _bucket,
          child: IndexedStack(
            index: selectedIndex,
            sizing: StackFit.expand,
            children: _pages,
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.98),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.border),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.13),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: NavigationBar(
                height: 70,
                elevation: 0,
                backgroundColor: Colors.transparent,
                indicatorColor: const Color(0xFFD8F8F2),
                selectedIndex: selectedIndex,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                onDestinationSelected:
                    context.read<AppController>().setSelectedTab,
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.space_dashboard_outlined),
                    selectedIcon: Icon(Icons.space_dashboard_rounded),
                    label: 'Tổng quan',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.flood_outlined),
                    selectedIcon: Icon(Icons.flood_rounded),
                    label: 'Bản đồ ngập',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.monitor_heart_outlined),
                    selectedIcon: Icon(Icons.monitor_heart_rounded),
                    label: 'Quan trắc',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.notifications_none_rounded),
                    selectedIcon: Icon(Icons.notifications_active_rounded),
                    label: 'Cảnh báo',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.apps_rounded),
                    selectedIcon: Icon(Icons.grid_view_rounded),
                    label: 'Tiện ích',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
