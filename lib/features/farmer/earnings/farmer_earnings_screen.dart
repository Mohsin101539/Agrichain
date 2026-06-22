import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../providers/farmer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../data/mock/mock_data.dart';
import '../../../shared/animations/stagger_list.dart';

class FarmerEarningsScreen extends ConsumerWidget {
  const FarmerEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(farmerProvider);

    final List<Color> gradientColors = [
      AppColors.kGreen,
      AppColors.kGreen.withOpacity(0.3),
    ];

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(title: 'Earnings Ledger'),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Earnings Summary Card
              AgriCard(
                accentColor: AppColors.kGreen,
                child: Row(
                  children: [
                    _buildSummaryItem('Total Revenue', Formatters.formatLargeBDT(state.totalEarned)),
                    _buildDivider(),
                    _buildSummaryItem('This Month', Formatters.formatLargeBDT(state.thisMonthEarned)),
                    _buildDivider(),
                    _buildSummaryItem('Pending Escrow', Formatters.formatLargeBDT(state.pendingEarned)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Performance Chart Card
              Text('Revenue Trend (Jan - Jun)', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),
              AgriCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 5,
                            getDrawingHorizontalLine: (value) => const FlLine(
                              color: AppColors.kBorder,
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 10,
                                getTitlesWidget: (value, meta) => Text(
                                  '৳${value.toInt()}K',
                                  style: AppTextStyles.label.copyWith(fontSize: 9, color: AppColors.kTextMuted),
                                ),
                                reservedSize: 32,
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
                                  if (value >= 0 && value < months.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6.0),
                                      child: Text(
                                        months[value.toInt()],
                                        style: AppTextStyles.label.copyWith(fontSize: 10, color: AppColors.kTextSecondary),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minX: 0,
                          maxX: 5,
                          minY: 0,
                          maxY: 30,
                          lineBarsData: [
                            LineChartBarData(
                              spots: MockData.revenueData
                                  .asMap()
                                  .entries
                                  .map((e) => FlSpot(e.key.toDouble(), e.value['revenue'] as double))
                                  .toList(),
                              isCurved: true,
                              color: AppColors.kGreen,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: gradientColors.map((color) => color.withOpacity(0.2)).toList(),
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Completed Transactions Feed
              Text('Transactions', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),
              state.orders.where((o) => o.status == 'Delivered').isEmpty
                  ? const Center(child: Text('No completed transactions found.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.orders.where((o) => o.status == 'Delivered').length,
                      itemBuilder: (context, index) {
                        final order = state.orders.where((o) => o.status == 'Delivered').toList()[index];

                        return StaggerList(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: AgriCard(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.productName,
                                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Buyer: ${order.buyerName} • ${Formatters.formatDate(order.date)}',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '+${Formatters.formatBDT(order.totalPrice)}',
                                    style: AppTextStyles.bodyLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.kGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.label.copyWith(color: AppColors.kTextSecondary, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.kGreen,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.kBorder,
    );
  }
}
