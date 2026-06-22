import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/exporter_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';

class ExporterFinanceScreen extends ConsumerWidget {
  const ExporterFinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(exporterProvider);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Financial Ledger', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // P&L Overview Card
              AgriCard(
                accentColor: AppColors.kGreen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NET TRADING PROFIT (EST)',
                      style: AppTextStyles.label.copyWith(color: AppColors.kTextSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.formatBDT(state.netProfitBDT),
                      style: AppTextStyles.h1.copyWith(color: AppColors.kGreen, fontSize: 26),
                    ),
                    const Divider(height: 24, color: AppColors.kBorder),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSummaryColumn('Wholesale Sourcing', Formatters.formatBDT(state.totalProcurementCost), isNegative: true),
                        _buildSummaryColumn('Export FOB BDT', Formatters.formatBDT(state.totalRevenueBDT)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSummaryColumn('Port Freight Costs (15%)', Formatters.formatBDT(state.totalFreightCostBDT), isNegative: true),
                        _buildSummaryColumn('Govt Cash Incentives (10%)', Formatters.formatBDT(state.exportIncentiveBDT)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Bangladesh Cash Incentive Program Panel
              Text('Govt Cash Incentive Desk', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 6),
              Text('Bangladesh Bank provides 10% direct cash incentives for local agricultural export settlements.', style: AppTextStyles.bodySmall),
              const SizedBox(height: 12),
              
              AgriCard(
                accentColor: AppColors.kAmber,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Incentive Earnings', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                        Text(Formatters.formatBDT(state.exportIncentiveBDT), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kAmber)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (state.exportIncentiveBDT / 500000).clamp(0.0, 1.0), // Scale relative to 5 Lakh target
                        backgroundColor: AppColors.kBorder,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.kAmber),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Eligibility Threshold: ৳5,00,000', style: AppTextStyles.bodySmall),
                        Text('Progress: ${(state.exportIncentiveBDT / 500000 * 100).toStringAsFixed(0)}%', style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Transaction Ledger Table
              Text('Recent Financial Cash Flows', style: AppTextStyles.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 12),

              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Sourcing Payments
                  ...state.procurements.map((order) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: _buildTransactionRow(
                        'Procurement: ${order.productName}',
                        'To: ${order.sellerName}',
                        Formatters.formatBDT(order.totalPrice),
                        true,
                        order.status,
                      ),
                    );
                  }),
                  // Export Payments
                  ...state.shipments.where((s) => s.status == 'Delivered' || s.status == 'Shipping').map((shipment) {
                    final bdtValue = shipment.valueUSD * state.exchangeRateUSD;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: _buildTransactionRow(
                        'Export FOB: ${shipment.product}',
                        'To: ${shipment.destination}',
                        Formatters.formatBDT(bdtValue),
                        false,
                        shipment.status == 'Delivered' ? 'Settled' : 'In Transit',
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryColumn(String label, String value, {bool isNegative = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          '${isNegative ? "-" : "+"}$value',
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: isNegative ? AppColors.kRose : AppColors.kTextPrimary,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionRow(String title, String subtitle, String amount, bool isNegative, String status) {
    return AgriCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                Text(subtitle, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isNegative ? "-" : "+"}$amount',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isNegative ? AppColors.kRose : AppColors.kGreen,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: status == 'Delivered' || status == 'Settled' ? AppColors.kGreenLight : AppColors.kAmberLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: AppTextStyles.uppercaseBadge.copyWith(
                    fontSize: 8,
                    color: status == 'Delivered' || status == 'Settled' ? AppColors.kGreen : AppColors.kAmber,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
