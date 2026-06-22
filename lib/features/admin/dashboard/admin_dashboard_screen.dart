import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/admin_provider.dart';
import '../../../shared/widgets/agri_stat_card.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/agri_app_bar.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'System Controller',
        subtitle: 'Admin Console',
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Welcome Alert
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.kAmber, Color(0xFFD49C5D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.shield_outlined, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Healthy & Secure',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'All B2B nodes are responsive. Escrow pools are fully locked.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fade(duration: 400.ms).slideY(begin: 0.1, end: 0),

            // Stat Cards Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                AgriStatCard(
                  label: 'Total Platform GMV',
                  value: '৳24,000,000',
                  icon: Icons.currency_exchange,
                  color: AppColors.kGreen,
                  change: '+14.2% MoM',
                ),
                AgriStatCard(
                  label: 'Escrow Earnings',
                  value: '৳1,240,000',
                  icon: Icons.account_balance_wallet,
                  color: AppColors.kBlue,
                  change: '5% Cut Fee',
                ),
                AgriStatCard(
                  label: 'Registered Nodes',
                  value: '${adminState.totalUsersCount}',
                  icon: Icons.dns_outlined,
                  color: AppColors.kAmber,
                  change: '${adminState.pendingKYCCount} Pending KYC',
                ),
                AgriStatCard(
                  label: 'Open Disputes',
                  value: '${adminState.openDisputesCount}',
                  icon: Icons.gavel_outlined,
                  color: AppColors.kRose,
                  change: 'Quality Desk',
                ),
              ],
            ).animate().fade(delay: 100.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // GMV Line Chart
            Text(
              'Gross Merchandise Value (GMV)',
              style: AppTextStyles.h3.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 12),
            AgriCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Platform Throughput (Lakhs ৳)',
                            style: AppTextStyles.label.copyWith(color: AppColors.kTextSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '৳2.4 Crore total transaction value',
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.kGreenLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Target: ৳3C',
                          style: AppTextStyles.label.copyWith(color: AppColors.kGreen, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                switch (value.toInt()) {
                                  case 0:
                                    return const Text('Jan', style: TextStyle(fontSize: 10, color: AppColors.kTextSecondary));
                                  case 1:
                                    return const Text('Feb', style: TextStyle(fontSize: 10, color: AppColors.kTextSecondary));
                                  case 2:
                                    return const Text('Mar', style: TextStyle(fontSize: 10, color: AppColors.kTextSecondary));
                                  case 3:
                                    return const Text('Apr', style: TextStyle(fontSize: 10, color: AppColors.kTextSecondary));
                                  case 4:
                                    return const Text('May', style: TextStyle(fontSize: 10, color: AppColors.kTextSecondary));
                                  case 5:
                                    return const Text('Jun', style: TextStyle(fontSize: 10, color: AppColors.kTextSecondary));
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: 5,
                        minY: 10,
                        maxY: 25,
                        lineBarsData: [
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 12.0),
                              FlSpot(1, 16.5),
                              FlSpot(2, 14.2),
                              FlSpot(3, 20.8),
                              FlSpot(4, 18.5),
                              FlSpot(5, 24.0),
                            ],
                            isCurved: true,
                            color: AppColors.kAmber,
                            barWidth: 4,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.kAmber.withOpacity(0.1),
                            ),
                          ),
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 12.0 * 0.05),
                              FlSpot(1, 16.5 * 0.05),
                              FlSpot(2, 14.2 * 0.05),
                              FlSpot(3, 20.8 * 0.05),
                              FlSpot(4, 18.5 * 0.05),
                              FlSpot(5, 24.0 * 0.05),
                            ],
                            isCurved: true,
                            color: AppColors.kBlue,
                            barWidth: 2,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fade(delay: 200.ms, duration: 400.ms),

            const SizedBox(height: 24),

            // Live Audit Activity Log
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Live Node Activity Feed',
                  style: AppTextStyles.h3.copyWith(fontSize: 16),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.refresh, size: 16, color: AppColors.kAmber),
                  label: Text('Sync Logs', style: AppTextStyles.label.copyWith(color: AppColors.kAmber)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildActivityItem(
                  icon: Icons.agriculture,
                  color: AppColors.kGreen,
                  title: 'New harvest uploaded',
                  details: 'Farmer Karim posted 450kg Premium Red Tomatoes (Grade A) at ৳45/kg.',
                  time: '2m ago',
                ),
                _buildActivityItem(
                  icon: Icons.shopping_basket_outlined,
                  color: AppColors.kBlue,
                  title: 'Retailer purchase processed',
                  details: 'Rahman Traders bought 200kg Red Tomatoes from Karim\'s Eco Farm (Order ORD-8821).',
                  time: '15m ago',
                ),
                _buildActivityItem(
                  icon: Icons.account_balance_outlined,
                  color: AppColors.kAmber,
                  title: 'Escrow deposit funded',
                  details: 'Importer Gulf Agro Sourcing funded escrow for Order ORD-8805 (\$11,400 USD).',
                  time: '1h ago',
                ),
                _buildActivityItem(
                  icon: Icons.local_shipping_outlined,
                  color: AppColors.kPurple,
                  title: 'Phytosanitary check submitted',
                  details: 'BD Export Ltd uploaded phyto health certificate for UK consignment EXP-4093.',
                  time: '2h ago',
                ),
                _buildActivityItem(
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.kRose,
                  title: 'Dispute opened by Importer',
                  details: 'Escrow dispute DIS-091 opened on shipment to UAE (Value ৳1,200,000).',
                  time: '2d ago',
                ),
              ],
            ).animate().fade(delay: 300.ms, duration: 400.ms),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required Color color,
    required String title,
    required String details,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.kBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    Text(
                      time,
                      style: AppTextStyles.label.copyWith(color: AppColors.kTextMuted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
