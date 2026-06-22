import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/exporter_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/animations/stagger_list.dart';

class ExporterExportOpsScreen extends ConsumerWidget {
  const ExporterExportOpsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(exporterProvider);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Export Ops Terminal', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kPurple,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header info banner
          Container(
            width: double.infinity,
            color: AppColors.kPurple,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 4),
            child: Text(
              'Manage documentation checklists and cargo clearance stages for international shipments.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.9)),
            ),
          ),

          // Shipments list
          Expanded(
            child: state.shipments.isEmpty
                ? const Center(
                    child: Text('No active cargo shipments found.', style: TextStyle(color: AppColors.kTextSecondary)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.shipments.length,
                    itemBuilder: (context, index) {
                      final shipment = state.shipments[index];
                      final isCompleted = shipment.status == 'Delivered';

                      return StaggerList(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AgriCard(
                            accentColor: AppColors.kPurple,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Flag, country and status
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
                                const SizedBox(height: 6),
                                Text(
                                  'Cargo ID: ${shipment.id} • ${shipment.product}',
                                  style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text('Supplier: ${shipment.supplier}', style: AppTextStyles.bodySmall),
                                const Divider(height: 24, color: AppColors.kBorder),

                                // Document Checklist
                                Text(
                                  'Export Documentation Checklist',
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kPurple),
                                ),
                                const SizedBox(height: 8),
                                _buildDocCheckbox(
                                  context,
                                  ref,
                                  shipment.id,
                                  'Commercial Invoice',
                                  shipment.invoiceCompleted,
                                  'invoice',
                                  isCompleted,
                                ),
                                _buildDocCheckbox(
                                  context,
                                  ref,
                                  shipment.id,
                                  'Phytosanitary Health Certificate',
                                  shipment.phytoCompleted,
                                  'phyto',
                                  isCompleted,
                                ),
                                _buildDocCheckbox(
                                  context,
                                  ref,
                                  shipment.id,
                                  'Bill of Lading (Port Freight B/L)',
                                  shipment.blCompleted,
                                  'bl',
                                  isCompleted,
                                ),
                                _buildDocCheckbox(
                                  context,
                                  ref,
                                  shipment.id,
                                  'Certificate of Origin (EPB Dhaka)',
                                  shipment.cooCompleted,
                                  'coo',
                                  isCompleted,
                                ),
                                const Divider(height: 24, color: AppColors.kBorder),

                                // Value & Next Step Button
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('FOB Valuation', style: AppTextStyles.bodySmall),
                                        Text(
                                          Formatters.formatUSD(shipment.valueUSD),
                                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kPurple),
                                        ),
                                      ],
                                    ),
                                    if (!isCompleted) ...[
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          ref.read(exporterProvider.notifier).advanceShipment(shipment.id);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Shipment advanced! New Status: ${_getNextStatus(shipment.status)}'),
                                              backgroundColor: AppColors.kPurple,
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.kPurple,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        icon: const Icon(Icons.arrow_upward, size: 16),
                                        label: Text(_getNextStepLabel(shipment.status), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      ),
                                    ] else ...[
                                      Row(
                                        children: [
                                          const Icon(Icons.check_circle, color: AppColors.kGreen, size: 18),
                                          const SizedBox(width: 4),
                                          Text('Delivered & Settled', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kGreen, fontWeight: FontWeight.bold)),
                                        ],
                                      )
                                    ],
                                  ],
                                ),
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

  Widget _buildDocCheckbox(
    BuildContext context,
    WidgetRef ref,
    String shipmentId,
    String label,
    bool isCompleted,
    String docType,
    bool disabled,
  ) {
    return InkWell(
      onTap: disabled
          ? null
          : () {
              ref.read(exporterProvider.notifier).toggleDocument(shipmentId, docType);
            },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Icon(
              isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
              color: isCompleted ? AppColors.kGreen : AppColors.kTextSecondary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isCompleted ? AppColors.kTextPrimary : AppColors.kTextSecondary,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getNextStatus(String status) {
    if (status == 'Sourcing') return 'Packing';
    if (status == 'Packing') return 'Customs';
    if (status == 'Customs') return 'Shipping';
    if (status == 'Shipping') return 'Delivered';
    return 'Delivered';
  }

  String _getNextStepLabel(String status) {
    if (status == 'Sourcing') return 'Start Packing';
    if (status == 'Packing') return 'Submit Customs';
    if (status == 'Customs') return 'Load & Ship Cargo';
    if (status == 'Shipping') return 'Mark as Delivered';
    return 'Delivered';
  }
}
