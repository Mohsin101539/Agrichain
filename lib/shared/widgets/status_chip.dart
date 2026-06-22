import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  Color _getBgColor() {
    switch (status.toLowerCase()) {
      case 'active':
      case 'verified':
      case 'delivered':
      case 'good':
        return AppColors.kGreenLight;
      case 'pending':
      case 'low':
        return AppColors.kAmberLight;
      case 'sold out':
      case 'suspended':
      case 'critical':
      case 'open':
        return AppColors.kRoseLight;
      case 'confirmed':
      case 'packed':
      case 'shipping':
      case 'customs':
      case 'sourcing':
        return AppColors.kBlueLight;
      case 'under review':
        return AppColors.kPurpleLight;
      case 'resolved':
      case 'stable':
        return const Color(0xFFEDF2F7);
      default:
        return const Color(0xFFEDF2F7);
    }
  }

  Color _getTextColor() {
    switch (status.toLowerCase()) {
      case 'active':
      case 'verified':
      case 'delivered':
      case 'good':
        return AppColors.kGreen;
      case 'pending':
      case 'low':
        return AppColors.kAmber;
      case 'sold out':
      case 'suspended':
      case 'critical':
      case 'open':
        return AppColors.kRose;
      case 'confirmed':
      case 'packed':
      case 'shipping':
      case 'customs':
      case 'sourcing':
        return AppColors.kBlue;
      case 'under review':
        return AppColors.kPurple;
      case 'resolved':
      case 'stable':
        return const Color(0xFF4A5568);
      default:
        return const Color(0xFF4A5568);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getBgColor(),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTextStyles.uppercaseBadge.copyWith(
          color: _getTextColor(),
        ),
      ),
    );
  }
}
