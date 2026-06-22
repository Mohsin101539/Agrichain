import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/exporter_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/agri_stat_card.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/animations/stagger_list.dart';

class ExporterDashboardScreen extends ConsumerWidget {
  const ExporterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(exporterProvider);

    // Active shipments calculation
    final activeShipments = state.shipments.where((s) => s.status != 'Delivered').toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'Jahan Export Corp 👋',
        subtitle: 'Dhaka Port Terminal',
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
                      value: Formatters.formatUSD(state.totalRevenueUSD),
                      label: 'Export Rev (USD)',
                      icon: Icons.public,
                      color: AppColors.kPurple,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: Formatters.formatLargeBDT(state.totalProcurementCost),
                      label: 'Procurement Cost',
                      icon: Icons.payments,
                      color: AppColors.kBlue,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: Formatters.formatLargeBDT(state.netProfitBDT),
                      label: 'Simulated Profit',
                      icon: Icons.trending_up,
                      color: AppColors.kGreen,
                    ),
                    const SizedBox(width: 12),
                    AgriStatCard(
                      value: activeShipments.length.toString(),
                      label: 'Active Cargoes',
                      icon: Icons.anchor,
                      color: AppColors.kAmber,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Currency Exchange Rates
              Text('Exchange Rates desk (Live)', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),
              AgriCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildExchangeItem('USD/BDT', '৳${state.exchangeRateUSD.toStringAsFixed(1)}', Icons.attach_money),
                    _buildExchangeItem('EUR/BDT', '৳${state.exchangeRateEUR.toStringAsFixed(1)}', Icons.euro),
                    _buildExchangeItem('GBP/BDT', '৳${state.exchangeRateGBP.toStringAsFixed(1)}', Icons.currency_pound),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Active B2B Shipments Pipeline
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Active Cargo Pipelines', style: AppTextStyles.h3.copyWith(fontSize: 18)),
                  TextButton(
                    onPressed: () => context.go('/exporter/operations'),
                    child: Text('Manage Ops', style: TextStyle(color: AppColors.kPurple, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const SizedBox(height: 12),

              activeShipments.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('All cargo shipments delivered!', style: TextStyle(color: AppColors.kTextSecondary)),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activeShipments.length,
                      itemBuilder: (context, index) {
                        final shipment = activeShipments[index];
                        return StaggerList(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: AgriCard(
                              accentColor: AppColors.kPurple,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(shipment.destinationFlag, style: const TextStyle(fontSize: 22)),
                                          const SizedBox(width: 8),
                                          Text(
                                            shipment.destination,
                                            style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      StatusChip(status: shipment.status),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${shipment.product} • Supplier: ${shipment.supplier}',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                  const Divider(height: 24, color: AppColors.kBorder),

                                  // Stepper Progress Line
                                  _buildPipelineStepper(shipment.status),
                                  const SizedBox(height: 16),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'FOB Cargo Value: ${Formatters.formatUSD(shipment.valueUSD)}',
                                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kPurple),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.arrow_forward, color: AppColors.kPurple),
                                        onPressed: () => context.go('/exporter/operations'),
                                      )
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
      ),
    );
  }

  Widget _buildExchangeItem(String pair, String rate, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.kPurple, size: 20),
        const SizedBox(height: 6),
        Text(pair, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
        Text(rate, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kTextPrimary)),
      ],
    );
  }

  Widget _buildPipelineStepper(String currentStatus) {
    final stages = ['Sourcing', 'Packing', 'Customs', 'Shipping'];
    final int activeIdx = stages.indexOf(currentStatus);

    return Row(
      children: List.generate(stages.length, (idx) {
        final isCompleted = idx <= activeIdx;
        final isLast = idx == stages.length - 1;

        return Expanded(
          child: Row(
            children: [
              // Circle
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.kPurple : AppColors.kBorder,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 10)
                    : Text('${idx + 1}', style: const TextStyle(fontSize: 8, color: AppColors.kTextSecondary)),
              ),
              const SizedBox(width: 4),
              // Label
              Text(
                stages[idx],
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 10,
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? AppColors.kPurple : AppColors.kTextSecondary,
                ),
              ),
              if (!isLast) ...[
                const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 2,
                    color: isCompleted ? AppColors.kPurple : AppColors.kBorder,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ],
          ),
        );
      }),
    );
  }
}
