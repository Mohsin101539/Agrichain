import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class RetailerShell extends StatelessWidget {
  final Widget child;

  const RetailerShell({super.key, required this.child});

  int _getSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location == '/retailer/inventory') return 1;
    if (location == '/retailer/buy') return 2;
    if (location == '/retailer/sell') return 3;
    if (location == '/retailer/connect') return 4;
    return 0; // Default dashboard
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/retailer/dashboard');
        break;
      case 1:
        context.go('/retailer/inventory');
        break;
      case 2:
        context.go('/retailer/buy');
        break;
      case 3:
        context.go('/retailer/sell');
        break;
      case 4:
        context.go('/retailer/connect');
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
          selectedItemColor: AppColors.kBlue,
          unselectedItemColor: AppColors.kTextSecondary,
          selectedLabelStyle: AppTextStyles.label.copyWith(color: AppColors.kBlue, fontSize: 10),
          unselectedLabelStyle: AppTextStyles.label.copyWith(color: AppColors.kTextSecondary, fontSize: 10),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.warehouse_outlined),
              activeIcon: Icon(Icons.warehouse),
              label: 'Inventory',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart),
              label: 'Buy',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Sell',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.link_outlined),
              activeIcon: Icon(Icons.link),
              label: 'Connect',
            ),
          ],
        ),
      ),
    );
  }
}
