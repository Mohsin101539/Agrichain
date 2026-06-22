import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Splash & Role Select
import '../../features/splash/splash_screen.dart';
import '../../features/role_select/role_select_screen.dart';

// Farmer
import '../../features/farmer/farmer_shell.dart';
import '../../features/farmer/dashboard/farmer_dashboard_screen.dart';
import '../../features/farmer/products/farmer_products_screen.dart';
import '../../features/farmer/orders/farmer_orders_screen.dart';
import '../../features/farmer/connect/farmer_connect_screen.dart';

// Retailer
import '../../features/retailer/retailer_shell.dart';
import '../../features/retailer/dashboard/retailer_dashboard_screen.dart';
import '../../features/retailer/inventory/retailer_inventory_screen.dart';
import '../../features/retailer/buy/retailer_buy_screen.dart';
import '../../features/retailer/sell/retailer_sell_screen.dart';
import '../../features/retailer/connect/retailer_connect_screen.dart';

// Exporter
import '../../features/exporter/exporter_shell.dart';
import '../../features/exporter/dashboard/exporter_dashboard_screen.dart';
import '../../features/exporter/procurement/exporter_procurement_screen.dart';
import '../../features/exporter/operations/exporter_export_ops_screen.dart';
import '../../features/exporter/finance/exporter_finance_screen.dart';
import '../../features/exporter/connect/exporter_connect_screen.dart';

// Importer
import '../../features/importer/importer_shell.dart';
import '../../features/importer/dashboard/importer_dashboard_screen.dart';
import '../../features/importer/sourcing/importer_sourcing_screen.dart';
import '../../features/importer/orders/importer_orders_screen.dart';
import '../../features/importer/connect/importer_connect_screen.dart';

// Admin
import '../../features/admin/admin_shell.dart';
import '../../features/admin/dashboard/admin_dashboard_screen.dart';
import '../../features/admin/users/admin_users_screen.dart';
import '../../features/admin/disputes/admin_disputes_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _farmerShellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'farmerShell');
final GlobalKey<NavigatorState> _retailerShellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'retailerShell');
final GlobalKey<NavigatorState> _exporterShellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'exporterShell');
final GlobalKey<NavigatorState> _importerShellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'importerShell');
final GlobalKey<NavigatorState> _adminShellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'adminShell');

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // Splash screen
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      // Role select screen
      GoRoute(
        path: '/role-select',
        builder: (context, state) => const RoleSelectScreen(),
      ),

      // Farmer Portal nested inside shell
      ShellRoute(
        navigatorKey: _farmerShellNavigatorKey,
        builder: (context, state, child) => FarmerShell(child: child),
        routes: [
          GoRoute(
            path: '/farmer/dashboard',
            builder: (context, state) => const FarmerDashboardScreen(),
          ),
          GoRoute(
            path: '/farmer/products',
            builder: (context, state) => const FarmerProductsScreen(),
          ),
          GoRoute(
            path: '/farmer/orders',
            builder: (context, state) => const FarmerOrdersScreen(),
          ),
          GoRoute(
            path: '/farmer/connect',
            builder: (context, state) => const FarmerConnectScreen(),
          ),
        ],
      ),

      // Retailer Portal nested inside shell
      ShellRoute(
        navigatorKey: _retailerShellNavigatorKey,
        builder: (context, state, child) => RetailerShell(child: child),
        routes: [
          GoRoute(
            path: '/retailer/dashboard',
            builder: (context, state) => const RetailerDashboardScreen(),
          ),
          GoRoute(
            path: '/retailer/inventory',
            builder: (context, state) => const RetailerInventoryScreen(),
          ),
          GoRoute(
            path: '/retailer/buy',
            builder: (context, state) => const RetailerBuyScreen(),
          ),
          GoRoute(
            path: '/retailer/sell',
            builder: (context, state) => const RetailerSellScreen(),
          ),
          GoRoute(
            path: '/retailer/connect',
            builder: (context, state) => const RetailerConnectScreen(),
          ),
        ],
      ),

      // Exporter Portal nested inside shell
      ShellRoute(
        navigatorKey: _exporterShellNavigatorKey,
        builder: (context, state, child) => ExporterShell(child: child),
        routes: [
          GoRoute(
            path: '/exporter/dashboard',
            builder: (context, state) => const ExporterDashboardScreen(),
          ),
          GoRoute(
            path: '/exporter/procurement',
            builder: (context, state) => const ExporterProcurementScreen(),
          ),
          GoRoute(
            path: '/exporter/operations',
            builder: (context, state) => const ExporterExportOpsScreen(),
          ),
          GoRoute(
            path: '/exporter/finance',
            builder: (context, state) => const ExporterFinanceScreen(),
          ),
          GoRoute(
            path: '/exporter/connect',
            builder: (context, state) => const ExporterConnectScreen(),
          ),
        ],
      ),

      // Importer Portal nested inside shell
      ShellRoute(
        navigatorKey: _importerShellNavigatorKey,
        builder: (context, state, child) => ImporterShell(child: child),
        routes: [
          GoRoute(
            path: '/importer/dashboard',
            builder: (context, state) => const ImporterDashboardScreen(),
          ),
          GoRoute(
            path: '/importer/sourcing',
            builder: (context, state) => const ImporterSourcingScreen(),
          ),
          GoRoute(
            path: '/importer/orders',
            builder: (context, state) => const ImporterOrdersScreen(),
          ),
          GoRoute(
            path: '/importer/connect',
            builder: (context, state) => const ImporterConnectScreen(),
          ),
        ],
      ),

      // Admin Portal nested inside shell
      ShellRoute(
        navigatorKey: _adminShellNavigatorKey,
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/users',
            builder: (context, state) => const AdminUsersScreen(),
          ),
          GoRoute(
            path: '/admin/disputes',
            builder: (context, state) => const AdminDisputesScreen(),
          ),
        ],
      ),
    ],
  );
}
