import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum PortalRole { farmer, retailer, exporter, importer, admin }

class PortalModel {
  final PortalRole role;
  final String title;
  final String description;
  final String emoji;
  final Color color;
  final String dashboardRoute;

  PortalModel({
    required this.role,
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
    required this.dashboardRoute,
  });

  static List<PortalModel> get allPortals => [
        PortalModel(
          role: PortalRole.farmer,
          title: 'Farmer',
          description: 'Sell direct, view live market prices, connect with suppliers',
          emoji: '🌾',
          color: AppColors.kGreen,
          dashboardRoute: '/farmer/dashboard',
        ),
        PortalModel(
          role: PortalRole.retailer,
          title: 'Retailer',
          description: 'Buy from farmers, manage inventory, sell to exporters',
          emoji: '🏪',
          color: AppColors.kBlue,
          dashboardRoute: '/retailer/dashboard',
        ),
        PortalModel(
          role: PortalRole.exporter,
          title: 'Exporter',
          description: 'Bulk buy, track custom clearances, ship internationally',
          emoji: '💼',
          color: AppColors.kPurple,
          dashboardRoute: '/exporter/dashboard',
        ),
        PortalModel(
          role: PortalRole.importer,
          title: 'Importer',
          description: 'Browse global catalogue, negotiate trades, manage shipping docs',
          emoji: '🌍',
          color: AppColors.kRose,
          dashboardRoute: '/importer/dashboard',
        ),
        PortalModel(
          role: PortalRole.admin,
          title: 'Admin Console',
          description: 'Verify KYC logs, resolve escrow disputes, check analytics',
          emoji: '⚙️',
          color: AppColors.kAmber,
          dashboardRoute: '/admin/dashboard',
        ),
      ];
}
