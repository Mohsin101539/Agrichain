import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ImporterShell extends StatelessWidget {
  final Widget child;

  const ImporterShell({super.key, required this.child});

  int _getSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location == '/importer/sourcing') return 1;
    if (location == '/importer/orders') return 2;
    if (location == '/importer/connect') return 3;
    return 0; // Default dashboard
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/importer/dashboard');
        break;
      case 1:
        context.go('/importer/sourcing');
        break;
      case 2:
        context.go('/importer/orders');
        break;
      case 3:
        context.go('/importer/connect');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _getSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(color: Color(0x0F000000), blurRadius: 10, offset: Offset(0, -2))
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) => _onItemTapped(index, context),
          backgroundColor: AppColors.kSurface,
          selectedItemColor: AppColors.kRose,
          unselectedItemColor: AppColors.kTextSecondary,
          selectedLabelStyle: AppTextStyles.label.copyWith(color: AppColors.kRose, fontSize: 10),
          unselectedLabelStyle: AppTextStyles.label.copyWith(color: AppColors.kTextSecondary, fontSize: 10),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined),
              activeIcon: Icon(Icons.search),
              label: 'Global Sourcing',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              activeIcon: Icon(Icons.local_shipping),
              label: 'Import Cargo',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.link_outlined),
              activeIcon: Icon(Icons.link),
              label: 'Exporters',
            ),
          ],
        ),
      ),
    );
  }
}
