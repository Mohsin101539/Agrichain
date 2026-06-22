import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ExporterShell extends StatelessWidget {
  final Widget child;

  const ExporterShell({super.key, required this.child});

  int _getSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location == '/exporter/procurement') return 1;
    if (location == '/exporter/operations') return 2;
    if (location == '/exporter/finance') return 3;
    if (location == '/exporter/connect') return 4;
    return 0; // Default dashboard
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/exporter/dashboard');
        break;
      case 1:
        context.go('/exporter/procurement');
        break;
      case 2:
        context.go('/exporter/operations');
        break;
      case 3:
        context.go('/exporter/finance');
        break;
      case 4:
        context.go('/exporter/connect');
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
          selectedItemColor: AppColors.kPurple,
          unselectedItemColor: AppColors.kTextSecondary,
          selectedLabelStyle: AppTextStyles.label.copyWith(color: AppColors.kPurple, fontSize: 10),
          unselectedLabelStyle: AppTextStyles.label.copyWith(color: AppColors.kTextSecondary, fontSize: 10),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_mall_outlined),
              activeIcon: Icon(Icons.local_mall),
              label: 'Procurement',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.anchor_outlined),
              activeIcon: Icon(Icons.anchor),
              label: 'Export Ops',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Finance',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.public_outlined),
              activeIcon: Icon(Icons.public),
              label: 'Importers',
            ),
          ],
        ),
      ),
    );
  }
}
