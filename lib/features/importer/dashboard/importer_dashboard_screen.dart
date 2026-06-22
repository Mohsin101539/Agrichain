import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/importer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/agri_stat_card.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/animations/stagger_list.dart';

class ImporterDashboardScreen extends ConsumerWidget {
  const ImporterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(importerProvider);

    // Active imports count (Pending, Confirmed, Packed, Shipping)
    final activeImports = state.orders.where((o) => o.status != 'Delivered' && o.status != 'Cancelled').toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'Gulf Agri Sourcing 👋',
        subtitle: 'Port of Jebel Ali, UAE',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats horizontal scroller
              SizedBox(
                height: 104,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    AgriStatCard(
                      value: Formatters.formatUSD(state.totalSpentUSD),
                      label: 'Total Spent (USD)',
                      icon: Icons.payments,
                      color: AppColors.kRose,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: activeImports.length.toString(),
                      label: 'Cargoes in Transit',
                      icon: Icons.directions_boat,
                      color: AppColors.kBlue,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: state.rfqs.length.toString(),
                      label: 'Active RFQs',
                      icon: Icons.request_quote,
                      color: AppColors.kAmber,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: state.orders.length.toString(),
                      label: 'All Import Trades',
                      icon: Icons.done_all,
                      color: AppColors.kGreen,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Active Import Timelines
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Incoming B2B Cargoes', style: AppTextStyles.h3.copyWith(fontSize: 18)),
                  TextButton(
                    onPressed: () => context.go('/importer/orders'),
                    child: Text('View Details', style: TextStyle(color: AppColors.kRose, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 12),

              activeImports.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('No shipments currently in transit.', style: TextStyle(color: AppColors.kTextSecondary)),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeImports.length,
                      itemBuilder: (context, index) {
                        final cargo = activeImports[index];
                        final double usdVal = cargo.totalPrice / 118.5; // conversion approximation

                        return StaggerList(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: AgriCard(
                              accentColor: AppColors.kRose,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(cargo.productName, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                                            Text('Exporter: ${cargo.sellerName} 🇧🇩', style: AppTextStyles.bodySmall),
                                          ],
                                        ),
                                      ),
                                      StatusChip(status: cargo.status),
                                    ],
                                  ),
                                  const Divider(height: 20, color: AppColors.kBorder),
                                  
                                  // Sea transit route indicator
                                  Row(
                                    children: [
                                      const Icon(Icons.anchor, size: 16, color: AppColors.kTextSecondary),
                                      const SizedBox(width: 4),
                                      Text('Ctg Port (BD)', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold)),
                                      const Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                                          child: Icon(Icons.arrow_right_alt, color: AppColors.kRose, size: 18),
                                        ),
                                      ),
                                      const Icon(Icons.directions_boat, size: 16, color: AppColors.kRose),
                                      const Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                                          child: Icon(Icons.arrow_right_alt, color: AppColors.kRose, size: 18),
                                        ),
                                      ),
                                      const Icon(Icons.location_on, size: 16, color: AppColors.kGreen),
                                      const SizedBox(width: 4),
                                      Text('Jebel Ali (UAE)', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Value: ${Formatters.formatUSD(usdVal)}',
                                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kRose),
                                      ),
                                      Text(
                                        'Volume: ${cargo.quantity.toStringAsFixed(0)} ${cargo.unit}',
                                        style: AppTextStyles.bodySmall,
                                      ),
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
}
