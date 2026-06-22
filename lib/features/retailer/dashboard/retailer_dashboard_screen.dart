import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../providers/retailer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/agri_stat_card.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/animations/stagger_list.dart';

class RetailerDashboardScreen extends ConsumerWidget {
  const RetailerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(retailerProvider);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'Rahman Traders 👋',
        subtitle: 'Tejgaon Bulk Center',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Horizontal Scroller
              SizedBox(
                height: 104,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    AgriStatCard(
                      value: Formatters.formatLargeBDT(state.totalStockValue),
                      label: 'Stock Value',
                      icon: Icons.warehouse,
                      color: AppColors.kBlue,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: state.activeSuppliersCount.toString(),
                      label: 'Active Farmers',
                      icon: Icons.people,
                      color: AppColors.kGreen,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: state.purchaseOrders.where((o) => o.status == 'Pending').length.toString(),
                      label: 'Pending Orders',
                      icon: Icons.shopping_basket,
                      color: AppColors.kAmber,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: Formatters.formatLargeBDT(state.totalSalesRevenue),
                      label: 'B2B Revenue',
                      icon: Icons.payments,
                      color: AppColors.kPurple,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Stock categories donut chart & low-stock alerts
              Text('Inventory Summary', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),
              AgriCard(
                child: Row(
                  children: [
                    // Pie/Donut Chart
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 28,
                          sections: [
                            PieChartSectionData(color: AppColors.kGreen, value: 40, title: '', radius: 14),
                            PieChartSectionData(color: AppColors.kBlue, value: 35, title: '', radius: 14),
                            PieChartSectionData(color: AppColors.kPurple, value: 25, title: '', radius: 14),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Legend
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegendRow('Vegetables (40%)', AppColors.kGreen),
                          const SizedBox(height: 4),
                          _buildLegendRow('Rice/Grains (35%)', AppColors.kBlue),
                          const SizedBox(height: 4),
                          _buildLegendRow('Tubers (25%)', AppColors.kPurple),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Low-Stock alerts
              Column(
                children: state.inventory.where((item) => item.status == 'Critical' || item.status == 'Low').map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.kRoseLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.kRose.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning, color: AppColors.kRose, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Low Stock Alert: Only ${item.availableQty.toStringAsFixed(0)}kg left of ${item.productName}',
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.kRose, fontWeight: FontWeight.bold),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(40, 20)),
                            onPressed: () => context.go('/retailer/buy'),
                            child: Text('Reorder', style: TextStyle(color: AppColors.kBlue, fontWeight: FontWeight.bold, fontSize: 12)),
                          )
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Recent Purchases list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Farmer Purchases', style: AppTextStyles.h3.copyWith(fontSize: 18)),
                  TextButton(
                    onPressed: () => context.go('/retailer/buy'),
                    child: Text('Buy Crop', style: TextStyle(color: AppColors.kBlue, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 12),
              state.purchaseOrders.isEmpty
                  ? const Center(child: Text('No purchases made.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.purchaseOrders.length > 2 ? 2 : state.purchaseOrders.length,
                      itemBuilder: (context, index) {
                        final order = state.purchaseOrders[index];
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
                                      Text(order.productName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                                      Text('Farmer: ${order.sellerName}', style: AppTextStyles.bodySmall),
                                      Text('${order.quantity} ${order.unit} • ${Formatters.formatDate(order.date)}', style: AppTextStyles.bodySmall),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(Formatters.formatBDT(order.totalPrice), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kGreen)),
                                      const SizedBox(height: 4),
                                      StatusChip(status: order.status),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
              const SizedBox(height: 24),

              // Recent B2B Sales to Exporters
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('B2B Sales to Exporters', style: AppTextStyles.h3.copyWith(fontSize: 18)),
                  TextButton(
                    onPressed: () => context.go('/retailer/sell'),
                    child: Text('Manage Listings', style: TextStyle(color: AppColors.kBlue, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 12),
              state.salesOrders.isEmpty
                  ? const Center(child: Text('No B2B sales recorded yet.'))
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.salesOrders.length > 2 ? 2 : state.salesOrders.length,
                      itemBuilder: (context, index) {
                        final order = state.salesOrders[index];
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
                                      Text(order.productName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                                      Text('Exporter: ${order.buyerName}', style: AppTextStyles.bodySmall),
                                      Text('${order.quantity} ${order.unit} • ${Formatters.formatDate(order.date)}', style: AppTextStyles.bodySmall),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(Formatters.formatBDT(order.totalPrice), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kBlue)),
                                      const SizedBox(height: 4),
                                      StatusChip(status: order.status),
                                    ],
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

  Widget _buildLegendRow(String label, Color col) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}
