import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/dispute_model.dart';
import '../../../providers/admin_provider.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';

class AdminDisputesScreen extends ConsumerStatefulWidget {
  const AdminDisputesScreen({super.key});

  @override
  ConsumerState<AdminDisputesScreen> createState() => _AdminDisputesScreenState();
}

class _AdminDisputesScreenState extends ConsumerState<AdminDisputesScreen> {
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);
    final disputes = adminState.disputes;

    final filteredDisputes = disputes.where((d) {
      if (_statusFilter == 'All') return true;
      if (_statusFilter == 'Open') return d.status == 'Open' || d.status == 'Under Review';
      return d.status.toLowerCase() == _statusFilter.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'Escrow Settlement Desk',
        subtitle: 'Dispute Arbitration',
      ),
      body: Column(
        children: [
          // Filter Panel
          Container(
            color: AppColors.kSurface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildFilterButton('All Disputes', _statusFilter == 'All', () {
                    setState(() => _statusFilter = 'All');
                  }),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFilterButton('Active', _statusFilter == 'Open', () {
                    setState(() => _statusFilter = 'Open');
                  }),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFilterButton('Resolved', _statusFilter == 'Resolved', () {
                    setState(() => _statusFilter = 'Resolved');
                  }),
                ),
              ],
            ),
          ),

          // Disputes list
          Expanded(
            child: filteredDisputes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.gavel_outlined, size: 48, color: AppColors.kTextMuted),
                        const SizedBox(height: 8),
                        Text(
                          'No disputes found',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredDisputes.length,
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final dispute = filteredDisputes[index];
                      return _buildDisputeCard(dispute)
                          .animate()
                          .fade(delay: (index * 50).ms, duration: 300.ms)
                          .slideY(begin: 0.05, end: 0);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.kAmber : AppColors.kBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.kAmber : AppColors.kBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: isSelected ? Colors.white : AppColors.kTextSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDisputeCard(Dispute dispute) {
    final bool isActive = dispute.status != 'Resolved';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.kSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
        border: Border.all(color: AppColors.kBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showDisputeArbitrationBottomSheet(dispute),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: dispute.type == 'Quality' ? AppColors.kRoseLight : AppColors.kBlueLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${dispute.type.toUpperCase()} DISPUTE',
                          style: AppTextStyles.label.copyWith(
                            color: dispute.type == 'Quality' ? AppColors.kRose : AppColors.kBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      StatusChip(status: dispute.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    dispute.product,
                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Buyer: ${dispute.buyerName}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${dispute.buyerRole.toUpperCase()})',
                        style: AppTextStyles.label.copyWith(fontSize: 9, color: AppColors.kTextMuted),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'Seller: ${dispute.sellerName}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${dispute.sellerRole.toUpperCase()})',
                        style: AppTextStyles.label.copyWith(fontSize: 9, color: AppColors.kTextMuted),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Opened: ${dispute.dateOpened.day}/${dispute.dateOpened.month}/${dispute.dateOpened.year}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextMuted),
                      ),
                      Text(
                        Formatters.formatBDT(dispute.value),
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.kRose,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (isActive) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              ref.read(adminProvider.notifier).resolveDispute(dispute.id, 'Refunded to Buyer');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Refunded escrow of ${Formatters.formatBDT(dispute.value)} to ${dispute.buyerName}')),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.kRose,
                              side: const BorderSide(color: AppColors.kRose),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: const Text('Refund Buyer'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              ref.read(adminProvider.notifier).resolveDispute(dispute.id, 'Released to Seller');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Released escrow of ${Formatters.formatBDT(dispute.value)} to ${dispute.sellerName}')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.kGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: const Text('Release to Seller'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDisputeArbitrationBottomSheet(Dispute dispute) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.kSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.kBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Escrow Arbitration Desk',
                        style: AppTextStyles.h2.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Dispute Case ID: ${dispute.id}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextMuted),
                      ),
                    ],
                  ),
                  StatusChip(status: dispute.status),
                ],
              ),
              const Divider(height: 24),

              Text(
                'Arbitration Details',
                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              _buildDetailRow('Product', dispute.product),
              _buildDetailRow('Disputed Amount', Formatters.formatBDT(dispute.value), valueColor: AppColors.kRose),
              _buildDetailRow('Dispute Category', dispute.type),
              _buildDetailRow('Buyer Claimant', '${dispute.buyerName} (${dispute.buyerRole.toUpperCase()})'),
              _buildDetailRow('Seller Defendant', '${dispute.sellerName} (${dispute.sellerRole.toUpperCase()})'),

              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.kBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.kBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arbitration Claims Log:',
                      style: AppTextStyles.label.copyWith(color: AppColors.kTextPrimary, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• BUYER: "The shipment of ${dispute.product} was received with significant water damage, spoiling more than 60% of the consignment."\n'
                      '• SELLER: "The items were perfectly packed and handed over to logistics. The logistics handler is responsible, or buyer stored them incorrectly at port."',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary, height: 1.4),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: AgriButton(
                      label: 'Close desk',
                      onPressed: () => Navigator.pop(context),
                      backgroundColor: AppColors.kTextSecondary,
                    ),
                  ),
                  if (dispute.status != 'Resolved') ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: AgriButton(
                        label: 'Refund Buyer',
                        onPressed: () {
                          ref.read(adminProvider.notifier).resolveDispute(dispute.id, 'Refunded to Buyer');
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Refunded escrow of ${Formatters.formatBDT(dispute.value)} to ${dispute.buyerName}')),
                          );
                        },
                        backgroundColor: AppColors.kRose,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AgriButton(
                        label: 'Pay Seller',
                        onPressed: () {
                          ref.read(adminProvider.notifier).resolveDispute(dispute.id, 'Released to Seller');
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Released escrow of ${Formatters.formatBDT(dispute.value)} to ${dispute.sellerName}')),
                          );
                        },
                        backgroundColor: AppColors.kGreen,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
          ),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: valueColor ?? AppColors.kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
