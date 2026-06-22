import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/farmer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/agri_stat_card.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/market_price_ticker.dart';
import '../../../data/mock/mock_data.dart';
import '../../../shared/animations/stagger_list.dart';

class FarmerDashboardScreen extends ConsumerWidget {
  const FarmerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(farmerProvider);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'নমস্কার, Karim 👋',
        subtitle: 'Jessore Eco Farm',
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Market Price Ticker
            MarketPriceTicker(prices: MockData.marketPrices),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Horizontal Stats Row
                  SizedBox(
                    height: 104,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        AgriStatCard(
                          value: Formatters.formatLargeBDT(state.totalEarned),
                          label: 'Total Earned',
                          icon: Icons.monetization_on,
                          color: AppColors.kGreen,
                          change: '+14%',
                        ),
                        const SizedBox(width: 12),
                        AgriStatCard(
                          value: state.products.where((p) => p.status == 'Active').length.toString(),
                          label: 'Active Listings',
                          icon: Icons.inventory,
                          color: AppColors.kBlue,
                        ),
                        const SizedBox(width: 12),
                        AgriStatCard(
                          value: state.orders.where((o) => o.status == 'Pending').length.toString(),
                          label: 'Pending Orders',
                          icon: Icons.shopping_cart,
                          color: AppColors.kAmber,
                          change: '+1 new',
                        ),
                        const SizedBox(width: 12),
                        AgriStatCard(
                          value: Formatters.formatLargeBDT(state.thisMonthEarned),
                          label: 'This Month',
                          icon: Icons.calendar_today,
                          color: AppColors.kPurple,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions Grid (2x2)
                  Text(
                    'Quick Actions',
                    style: AppTextStyles.h3.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.2,
                    children: [
                      _QuickActionCard(
                        title: 'Add Product',
                        icon: Icons.add_circle_outline,
                        color: AppColors.kGreen,
                        onTap: () => context.go('/farmer/products'),
                      ),
                      _QuickActionCard(
                        title: 'View Earnings',
                        icon: Icons.bar_chart,
                        color: AppColors.kPurple,
                        onTap: () => context.push('/farmer/earnings'),
                      ),
                      _QuickActionCard(
                        title: 'Market Prices',
                        icon: Icons.trending_up,
                        color: AppColors.kBlue,
                        onTap: () => context.push('/farmer/market'),
                      ),
                      _QuickActionCard(
                        title: 'Weather Bogura',
                        icon: Icons.wb_sunny_outlined,
                        color: AppColors.kAmber,
                        onTap: () => _showWeatherDialog(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Horizontal Product Scroller
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Listed Products',
                        style: AppTextStyles.h3.copyWith(fontSize: 18),
                      ),
                      TextButton(
                        onPressed: () => context.go('/farmer/products'),
                        child: Text(
                          'View All',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.kGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: state.products.isEmpty
                        ? const Center(child: Text('No products listed yet.'))
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.products.length > 3 ? 3 : state.products.length,
                            itemBuilder: (context, index) {
                              final product = state.products[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 12.0),
                                child: Container(
                                  width: 160,
                                  decoration: BoxDecoration(
                                    color: AppColors.kSurface,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x06000000),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        child: Image.network(
                                          product.imageUrl,
                                          height: 100,
                                          width: 160,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            height: 100,
                                            color: AppColors.kGreenLight,
                                            child: Icon(Icons.broken_image, color: AppColors.kGreen),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.name,
                                              style: AppTextStyles.bodyMedium.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '৳${product.price.toStringAsFixed(0)}/${product.unit}',
                                              style: AppTextStyles.bodySmall.copyWith(
                                                color: AppColors.kGreen,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            StatusChip(status: product.status),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 24),

                  // Recent Orders List (Vertical)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Sales Orders',
                        style: AppTextStyles.h3.copyWith(fontSize: 18),
                      ),
                      TextButton(
                        onPressed: () => context.go('/farmer/orders'),
                        child: Text(
                          'See Orders',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.kGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  state.orders.isEmpty
                      ? const Center(child: Text('No orders received yet.'))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.orders.length > 3 ? 3 : state.orders.length,
                          itemBuilder: (context, index) {
                            final order = state.orders[index];
                            return StaggerList(
                              index: index,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: AgriCard(
                                  onTap: () => context.go('/farmer/orders'),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            order.id,
                                            style: AppTextStyles.bodyMedium.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'Buyer: ${order.buyerName}',
                                            style: AppTextStyles.bodySmall,
                                          ),
                                          Text(
                                            '${order.productName} • ${order.quantity} ${order.unit}',
                                            style: AppTextStyles.bodySmall.copyWith(
                                              color: AppColors.kTextSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            Formatters.formatBDT(order.totalPrice),
                                            style: AppTextStyles.bodyLarge.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.kGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          StatusChip(status: order.status),
                                        ],
                                      )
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
          ],
        ),
      ),
    );
  }

  void _showWeatherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.wb_sunny, color: AppColors.kAmber),
            const SizedBox(width: 8),
            const Text('Jessore Weather'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '29°C Sunny',
              style: AppTextStyles.h2.copyWith(color: AppColors.kTextPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Humidity: 65% • Wind: 12 km/h',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.kGreenLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.eco, color: AppColors.kGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Crop Advisory: Perfect day for rice harvest and tomato sun drying.',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.kGreen, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.kTextPrimary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
