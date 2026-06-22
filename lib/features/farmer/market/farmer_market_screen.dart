import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/mock/mock_data.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/animations/stagger_list.dart';

class FarmerMarketScreen extends StatelessWidget {
  const FarmerMarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prices = MockData.marketPrices;

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(title: 'Live Market Ticker'),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Price Comparison Card
              AgriCard(
                accentColor: AppColors.kGreen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.kGreenLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.analytics_outlined, color: AppColors.kGreen, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Price Advantage Check',
                          style: AppTextStyles.subtitle.copyWith(
                            color: AppColors.kTextPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your listed Tomato price is ৳45/kg, while the benchmark regional market rate is ৳42/kg.',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.kGreenLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.trending_up, color: AppColors.kGreen, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            "You are ৳3 above the standard Bogura market price!",
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.kGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text('Regional Commodity Prices', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),

              // Commodity Price List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: prices.length,
                itemBuilder: (context, index) {
                  final price = prices[index];
                  final bool isUp = price.trend == 'up';
                  final bool isDown = price.trend == 'down';

                  return StaggerList(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: AgriCard(
                        child: Row(
                          children: [
                            // Left Crop Icon
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: isUp
                                  ? AppColors.kGreenLight
                                  : isDown
                                      ? AppColors.kRoseLight
                                      : const Color(0xFFEDF2F7),
                              child: Icon(
                                Icons.eco,
                                color: isUp
                                    ? AppColors.kGreen
                                    : isDown
                                        ? AppColors.kRose
                                        : AppColors.kTextSecondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Crop details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    price.cropName,
                                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isUp
                                          ? AppColors.kGreenLight
                                          : isDown
                                              ? AppColors.kRoseLight
                                              : const Color(0xFFEDF2F7),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      price.demandStatus.toUpperCase(),
                                      style: AppTextStyles.uppercaseBadge.copyWith(
                                        color: isUp
                                            ? AppColors.kGreen
                                            : isDown
                                                ? AppColors.kRose
                                                : AppColors.kTextSecondary,
                                        fontSize: 8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Sparkline trend
                            SizedBox(
                              width: 60,
                              height: 30,
                              child: LineChart(
                                LineChartData(
                                  gridData: const FlGridData(show: false),
                                  titlesData: const FlTitlesData(show: false),
                                  borderData: FlBorderData(show: false),
                                  minX: 0,
                                  maxX: (price.sparklineData.length - 1).toDouble(),
                                  minY: 0,
                                  maxY: 160,
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: price.sparklineData
                                          .asMap()
                                          .entries
                                          .map((e) => FlSpot(e.key.toDouble(), e.value))
                                          .toList(),
                                      isCurved: true,
                                      color: isUp ? AppColors.kGreen : (isDown ? AppColors.kRose : AppColors.kTextMuted),
                                      barWidth: 2,
                                      dotData: const FlDotData(show: false),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Price & direction
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '৳${price.price.toStringAsFixed(0)}/${price.unit}',
                                  style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      isUp
                                          ? Icons.trending_up
                                          : isDown
                                              ? Icons.trending_down
                                              : Icons.trending_flat,
                                      color: isUp
                                          ? AppColors.kGreen
                                          : isDown
                                              ? AppColors.kRose
                                              : AppColors.kTextSecondary,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      isUp ? '+4.2%' : (isDown ? '-1.8%' : '0.0%'),
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: isUp
                                            ? AppColors.kGreen
                                            : isDown
                                                ? AppColors.kRose
                                                : AppColors.kTextSecondary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
