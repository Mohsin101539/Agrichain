import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AgriStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final String? change; // "+12%" or similar

  const AgriStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    this.change,
  });

  @override
  Widget build(BuildContext context) {
    // Try to parse number for count up animation
    // Strip takas (৳), commas (,), dollar sign ($), and percentages (%)
    final cleanValueStr = value.replaceAll(RegExp(r'[৳\$,%]'), '');
    final double? parsedVal = double.tryParse(cleanValueStr);
    final String symbol = value.startsWith('৳')
        ? '৳'
        : value.startsWith('\$')
            ? '\$'
            : '';
    final String suffix = value.endsWith('%') ? '%' : '';

    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.kSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Small colored top bar decoration
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 24,
              height: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.kTextSecondary,
                        fontSize: 11,
                      ),
                    ),
                    Icon(
                      icon,
                      color: color.withOpacity(0.8),
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                parsedVal != null
                    ? TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: parsedVal),
                        duration: const Duration(milliseconds: 1500),
                        curve: Curves.fastOutSlowIn,
                        builder: (context, val, child) {
                          String formattedVal = val.toStringAsFixed(0);
                          if (parsedVal >= 1000) {
                            formattedVal = val.toStringAsFixed(0);
                            // Simple formatting for thousands
                            if (parsedVal >= 100000) {
                              formattedVal = '${(val / 100000).toStringAsFixed(1)}L';
                            } else if (parsedVal >= 1000) {
                              formattedVal = '${(val / 1000).toStringAsFixed(1)}K';
                            }
                          }
                          return Text(
                            '$symbol$formattedVal$suffix',
                            style: AppTextStyles.h3.copyWith(
                              color: AppColors.kTextPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          );
                        },
                      )
                    : Text(
                        value,
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.kTextPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                if (change != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        change!.startsWith('+') ? Icons.trending_up : Icons.trending_down,
                        color: change!.startsWith('+') ? AppColors.kGreen : AppColors.kRose,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        change!,
                        style: AppTextStyles.label.copyWith(
                          color: change!.startsWith('+') ? AppColors.kGreen : AppColors.kRose,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
