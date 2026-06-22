import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/importer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/animations/stagger_list.dart';

class ImporterOrdersScreen extends ConsumerWidget {
  const ImporterOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(importerProvider);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Cargo Sourcing Deck', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kRose,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Banner instruction
          Container(
            width: double.infinity,
            color: AppColors.kRose,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 4),
            child: Text(
              'Track global shipping vessels, customs clearance documentation, and acknowledge cargo deliveries.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.9)),
            ),
          ),

          // Orders lists
          Expanded(
            child: state.orders.isEmpty
                ? const Center(
                    child: Text('No international cargoes found.', style: TextStyle(color: AppColors.kTextSecondary)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.orders.length,
                    itemBuilder: (context, index) {
                      final cargo = state.orders[index];
                      final isCompleted = cargo.status == 'Delivered';
                      final double usdVal = cargo.totalPrice / 118.5; // conversion approximation

                      return StaggerList(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AgriCard(
                            accentColor: AppColors.kRose,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(cargo.productName, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                                        Text('Supplier Exporter: ${cargo.sellerName} 🇧🇩', style: AppTextStyles.bodySmall),
                                      ],
                                    ),
                                    StatusChip(status: cargo.status),
                                  ],
                                ),
                                const Divider(height: 20, color: AppColors.kBorder),

                                // Sea Route tracking stepper
                                Text(
                                  'Global Marine Shipping Pipeline',
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kRose),
                                ),
                                const SizedBox(height: 12),
                                _buildCargoProgress(cargo.status),
                                const Divider(height: 24, color: AppColors.kBorder),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Cargo Value (FOB BDT)', style: AppTextStyles.bodySmall),
                                        Text(
                                          Formatters.formatUSD(usdVal),
                                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kRose),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('Quantity', style: AppTextStyles.bodySmall),
                                        Text(
                                          '${cargo.quantity.toStringAsFixed(0)} ${cargo.unit}',
                                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                if (!isCompleted) ...[
                                  const SizedBox(height: 16),
                                  AgriButton(
                                    label: 'Acknowledge Port Delivery',
                                    icon: Icons.anchor,
                                    backgroundColor: AppColors.kRose,
                                    onPressed: () {
                                      // Update importer state order status to 'Delivered'
                                      ref.read(importerProvider.notifier).updateOrderStatus(cargo.id, 'Delivered');

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Vessel cargo acknowledged at port! Funds released from escrow.'),
                                          backgroundColor: AppColors.kGreen,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCargoProgress(String status) {
    final stages = ['Sourcing', 'Dhaka Port', 'Sea Transit', 'Arrived'];
    int activeIdx = 0;
    if (status == 'Confirmed') activeIdx = 1;
    if (status == 'Packed') activeIdx = 2;
    if (status == 'Delivered') activeIdx = 3;

    return Row(
      children: List.generate(stages.length, (idx) {
        final isCompleted = idx <= activeIdx;
        final isLast = idx == stages.length - 1;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.kRose : AppColors.kBorder,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 10)
                    : Text('${idx + 1}', style: const TextStyle(fontSize: 8, color: AppColors.kTextSecondary)),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stages[idx],
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 9,
                        fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                        color: isCompleted ? AppColors.kRose : AppColors.kTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (!isLast) ...[
                const SizedBox(width: 4),
                Container(
                  width: 8,
                  height: 2,
                  color: isCompleted ? AppColors.kRose : AppColors.kBorder,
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
