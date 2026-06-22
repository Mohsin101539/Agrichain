import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/exporter_provider.dart';
import '../../../providers/retailer_provider.dart';
import '../../../data/models/retailer_stock_model.dart';
import '../../../data/models/order_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/animations/stagger_list.dart';

class ExporterProcurementScreen extends ConsumerStatefulWidget {
  const ExporterProcurementScreen({super.key});

  @override
  ConsumerState<ExporterProcurementScreen> createState() => _ExporterProcurementScreenState();
}

class _ExporterProcurementScreenState extends ConsumerState<ExporterProcurementScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final retailerState = ref.watch(retailerProvider);

    // Filter retailer warehouse inventory
    final availableStocks = retailerState.inventory.where((item) {
      final matchesSearch = item.productName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.sourceFarm.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesQty = item.availableQty > 0;
      return matchesSearch && matchesQty;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('B2B Sourcing Desk', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kPurple,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Sub-Header instruction
          Container(
            width: double.infinity,
            color: AppColors.kPurple,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 4),
            child: Text(
              'Browse bulk listings pre-packaged by verified domestic retailers. Secure cargo contracts directly.',
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.9)),
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search wholesale stock by crop or retailer...',
                prefixIcon: const Icon(Icons.search, color: AppColors.kTextSecondary),
                filled: true,
                fillColor: AppColors.kSurface,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.kBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.kPurple, width: 1.5),
                ),
              ),
            ),
          ),

          // Catalog List
          Expanded(
            child: availableStocks.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.kTextMuted),
                        SizedBox(height: 12),
                        Text('No wholesale stocks currently available.', style: TextStyle(color: AppColors.kTextSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: availableStocks.length,
                    itemBuilder: (context, index) {
                      final item = availableStocks[index];
                      return StaggerList(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AgriCard(
                            accentColor: AppColors.kPurple,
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
                                          Text(item.productName, style: AppTextStyles.h3.copyWith(fontSize: 16)),
                                          Text('Supplier: Rahman Traders', style: AppTextStyles.bodySmall),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.kPurpleLight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'EXPORT READY',
                                        style: AppTextStyles.uppercaseBadge.copyWith(
                                          color: AppColors.kPurple,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 20, color: AppColors.kBorder),
                                
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Bulk Price', style: AppTextStyles.bodySmall),
                                        Text(
                                          '৳${item.pricePerKg.toStringAsFixed(0)} / kg',
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.kPurple,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('Wholesale Supply', style: AppTextStyles.bodySmall),
                                        Text(
                                          '${item.availableQty.toStringAsFixed(0)} kg available',
                                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                AgriButton(
                                  label: 'Procure Export Cargo',
                                  icon: Icons.shopping_bag_outlined,
                                  backgroundColor: AppColors.kPurple,
                                  onPressed: () => _showProcureSheet(context, item),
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

  void _showProcureSheet(BuildContext context, RetailerStock stock) {
    final qtyController = TextEditingController(text: '100');
    double selectedQty = 100;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final double subtotal = stock.pricePerKg * selectedQty;
            final double logisticsFee = subtotal * 0.04; // 4% port clearing and B2B escrow logistics fee
            final double total = subtotal + logisticsFee;

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.kSurface,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                ),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.kBorder, borderRadius: BorderRadius.circular(2))),
                    ),
                    const SizedBox(height: 16),
                    Text('Procure Wholesale Cargo', style: AppTextStyles.h2.copyWith(fontSize: 20)),
                    Text(stock.productName, style: AppTextStyles.subtitle.copyWith(color: AppColors.kPurple)),
                    const Divider(height: 24),

                    // Amount Picker
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Procurement Quantity (kg)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                            Text('Maximum: ${stock.availableQty.toStringAsFixed(0)} kg', style: AppTextStyles.bodySmall),
                          ],
                        ),
                        SizedBox(
                          width: 120,
                          child: TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            onChanged: (val) {
                              final parsed = double.tryParse(val) ?? 0.0;
                              setSheetState(() {
                                selectedQty = parsed;
                              });
                            },
                            decoration: const InputDecoration(
                              suffixText: 'kg',
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Pricing breakdown
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.kBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.kBorder),
                      ),
                      child: Column(
                        children: [
                          _buildPriceRow('Wholesale Price (${stock.pricePerKg.toStringAsFixed(0)}/kg)', Formatters.formatBDT(subtotal)),
                          const SizedBox(height: 6),
                          _buildPriceRow('Clearing & Insurance (4%)', Formatters.formatBDT(logisticsFee)),
                          const Divider(height: 16),
                          _buildPriceRow(
                            'Cargo Value',
                            Formatters.formatBDT(total),
                            isBold: true,
                            textColor: AppColors.kPurple,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              side: const BorderSide(color: AppColors.kBorder),
                            ),
                            child: Text('Cancel', style: TextStyle(color: AppColors.kTextSecondary)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AgriButton(
                            label: 'Procure Bulk',
                            backgroundColor: AppColors.kPurple,
                            onPressed: (selectedQty <= 0 || selectedQty > stock.availableQty)
                                ? null
                                : () {
                                    final randomId = 'ORD-${Random().nextInt(8000) + 1000}';
                                    final newOrder = OrderModel(
                                      id: randomId,
                                      date: DateTime.now(),
                                      buyerName: 'Jahan Export Corp',
                                      buyerRole: 'exporter',
                                      sellerName: 'Rahman Traders',
                                      sellerRole: 'retailer',
                                      productName: stock.productName,
                                      quantity: selectedQty,
                                      unit: 'kg',
                                      totalPrice: total,
                                      status: 'Pending',
                                      portalType: 'retailer_sale',
                                    );

                                    // 1. Add order to Exporter Procurements
                                    ref.read(exporterProvider.notifier).addProcurement(newOrder);

                                    // 2. Add order to Retailer Sales
                                    ref.read(retailerProvider.notifier).receiveExporterOrder(newOrder);

                                    // 3. Deduct stock from Retailer
                                    ref.read(retailerProvider.notifier).adjustStock(
                                          stock.id,
                                          stock.availableQty - selectedQty,
                                          stock.totalQty,
                                        );

                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Wholesale contract signed! ID: $randomId'),
                                        backgroundColor: AppColors.kPurple,
                                      ),
                                    );
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPriceRow(String label, String val, {bool isBold = false, Color? textColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppColors.kTextPrimary : AppColors.kTextSecondary,
          ),
        ),
        Text(
          val,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: textColor ?? AppColors.kTextPrimary,
          ),
        ),
      ],
    );
  }
}
