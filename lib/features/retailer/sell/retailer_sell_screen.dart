import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/retailer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/animations/stagger_list.dart';

class RetailerSellScreen extends ConsumerWidget {
  const RetailerSellScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(retailerProvider);

    // Calculate metrics
    final totalListedItems = state.inventory.length;
    final totalB2BOrders = state.salesOrders.length;
    final pendingFulfillment = state.salesOrders.where((o) => o.status == 'Pending' || o.status == 'Confirmed').length;

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Export B2B Desk', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kBlue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Metrics Summary Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      'Listed Crops',
                      '$totalListedItems Categories',
                      Icons.list_alt,
                      AppColors.kBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      'B2B Revenue',
                      Formatters.formatLargeBDT(state.totalSalesRevenue),
                      Icons.monetization_on_outlined,
                      AppColors.kGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      'Fulfillment Queue',
                      '$pendingFulfillment Pending',
                      Icons.hourglass_empty_outlined,
                      AppColors.kAmber,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      'Completed Sales',
                      '${totalB2BOrders - pendingFulfillment} Orders',
                      Icons.check_circle_outline,
                      AppColors.kPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Active Sourcing Catalog for Exporters
              Text('Active Export Listings', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 4),
              Text('These stocks are actively visible on the Exporter procurement board.', style: AppTextStyles.bodySmall),
              const SizedBox(height: 12),
              
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.inventory.length,
                itemBuilder: (context, index) {
                  final item = state.inventory[index];
                  return StaggerList(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: AgriCard(
                        accentColor: AppColors.kBlue,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.productName, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                                Text('Minimum Order: 100 kg • Origin: ${item.sourceFarm}', style: AppTextStyles.bodySmall),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.verified_user_outlined, size: 14, color: AppColors.kGreen),
                                    const SizedBox(width: 4),
                                    Text('Phytosanitary Pre-cleared', style: AppTextStyles.bodySmall.copyWith(color: AppColors.kGreen, fontWeight: FontWeight.bold, fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '৳${item.pricePerKg.toStringAsFixed(0)}/kg',
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kBlue),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: AppColors.kBlueLight, borderRadius: BorderRadius.circular(4)),
                                  child: Text('EXPORT READY', style: AppTextStyles.uppercaseBadge.copyWith(fontSize: 9, color: AppColors.kBlue)),
                                )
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

              // B2B Sales to Exporters
              Text('Exporter Purchase Requests', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),
              state.salesOrders.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('No active exporter orders found.', style: TextStyle(color: AppColors.kTextSecondary)),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.salesOrders.length,
                      itemBuilder: (context, index) {
                        final order = state.salesOrders[index];
                        final isPending = order.status == 'Pending' || order.status == 'Confirmed';

                        return StaggerList(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AgriCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(order.productName, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                                          Text('Exporter: ${order.buyerName}', style: AppTextStyles.bodySmall),
                                        ],
                                      ),
                                      StatusChip(status: order.status),
                                    ],
                                  ),
                                  const Divider(height: 20, color: AppColors.kBorder),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${order.quantity} ${order.unit} • ${Formatters.formatDate(order.date)}', style: AppTextStyles.bodySmall),
                                      Text(
                                        Formatters.formatBDT(order.totalPrice),
                                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kBlue),
                                      ),
                                    ],
                                  ),
                                  if (isPending) ...[
                                    const SizedBox(height: 12),
                                    AgriButton(
                                      label: 'Fulfill & Dispatch Cargo',
                                      icon: Icons.local_shipping_outlined,
                                      backgroundColor: AppColors.kBlue,
                                      onPressed: () {
                                         // Update state order status to 'Delivered'
                                         ref.read(retailerProvider.notifier).updateSalesOrderStatus(order.id, 'Delivered');

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Order ${order.id} shipped and phytosanitary certificate generated!'),
                                            backgroundColor: AppColors.kGreen,
                                          ),
                                        );
                                      },
                                    ),
                                  ]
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

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.kSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: AppColors.kBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kTextPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
