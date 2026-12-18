import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'gpa_chart_screen.dart';
import 'semester_list_screen.dart';
import 'target_simulation_screen.dart';

/// Kerangka navigasi utama dengan Material 3 NavigationBar untuk 4 tab utama.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _navigateToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigateTab: _navigateToTab),
      const SemesterListScreen(),
      TargetSimulationScreen(onGoToSemesters: () => _navigateToTab(1)),
      GpaChartScreen(onGoToSemesters: () => _navigateToTab(1)),
    ];

    final transitionDuration = AppTheme.motionDuration(
      context,
      milliseconds: 220,
    );

    return Scaffold(
      body: Stack(
        children: [
          for (var i = 0; i < screens.length; i++)
            IgnorePointer(
              ignoring: _selectedIndex != i,
              child: AnimatedOpacity(
                opacity: _selectedIndex == i ? 1.0 : 0.0,
                duration: transitionDuration,
                curve: Curves.easeOutCubic,
                child: TickerMode(
                  enabled: _selectedIndex == i,
                  child: screens[i],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Semester',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_outlined),
            selectedIcon: Icon(Icons.track_changes),
            label: 'Simulasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Grafik',
          ),
        ],
      ),
    );
  }
}
