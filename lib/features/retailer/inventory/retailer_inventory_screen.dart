import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/retailer_provider.dart';
import '../../../data/models/retailer_stock_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/animations/stagger_list.dart';

class RetailerInventoryScreen extends ConsumerStatefulWidget {
  const RetailerInventoryScreen({super.key});

  @override
  ConsumerState<RetailerInventoryScreen> createState() => _RetailerInventoryScreenState();
}

class _RetailerInventoryScreenState extends ConsumerState<RetailerInventoryScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(retailerProvider);

    // Apply Search and Status filter
    final filteredInventory = state.inventory.where((item) {
      final matchesSearch = item.productName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.sourceFarm.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesStatus = _statusFilter == 'All' || item.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

    // Summary calculations
    final double totalAvailableKg = state.inventory.fold(0.0, (sum, item) => sum + item.availableQty);
    final int lowStockCount = state.inventory.where((item) => item.status == 'Low' || item.status == 'Critical').length;
    final int healthyStockCount = state.inventory.where((item) => item.status == 'Good').length;

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Inventory Hub', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kBlue,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Total Stock Value: ${Formatters.formatBDT(state.totalStockValue)}'),
                  backgroundColor: AppColors.kBlue,
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Sub-Header Metrics Card
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.kBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24, top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickMetric('Total Qty', '${totalAvailableKg.toStringAsFixed(0)} kg', Icons.scale_outlined),
                _buildQuickMetric('Healthy Items', '$healthyStockCount', Icons.check_circle_outline),
                _buildQuickMetric('Alerts', '$lowStockCount', Icons.warning_amber_outlined, isCritical: lowStockCount > 0),
              ],
            ),
          ),

          // Filters and Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Input Field
                TextField(
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search stock crop or farm source...',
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
                      borderSide: const BorderSide(color: AppColors.kBlue, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Horizontal Filters
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Good', 'Low', 'Critical'].map((status) {
                      final isSelected = _statusFilter == status;
                      Color filterColor = AppColors.kBlue;
                      if (status == 'Critical') filterColor = AppColors.kRose;
                      if (status == 'Low') filterColor = AppColors.kAmber;
                      if (status == 'Good') filterColor = AppColors.kGreen;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(status),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _statusFilter = status;
                              });
                            }
                          },
                          selectedColor: filterColor.withOpacity(0.15),
                          backgroundColor: AppColors.kSurface,
                          labelStyle: AppTextStyles.label.copyWith(
                            color: isSelected ? filterColor : AppColors.kTextSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: isSelected ? filterColor : AppColors.kBorder,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Inventory List View
          Expanded(
            child: filteredInventory.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.kTextMuted),
                        SizedBox(height: 12),
                        Text('No matching items in warehouse', style: TextStyle(color: AppColors.kTextSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredInventory.length,
                    itemBuilder: (context, index) {
                      final item = filteredInventory[index];
                      final expiryDays = item.expiryDate.difference(DateTime.now()).inDays;
                      final capacityRatio = item.availableQty / (item.totalQty == 0 ? 1 : item.totalQty);

                      return StaggerList(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: AgriCard(
                            accentColor: item.status == 'Good'
                                ? AppColors.kGreen
                                : item.status == 'Low'
                                    ? AppColors.kAmber
                                    : AppColors.kRose,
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
                                          Text(
                                            item.productName,
                                            style: AppTextStyles.h3.copyWith(fontSize: 16),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Source: ${item.sourceFarm}',
                                            style: AppTextStyles.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusChip(status: item.status),
                                  ],
                                ),
                                const Divider(height: 24, color: AppColors.kBorder),
                                
                                // Progress Bar for Stock Volume
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Available Stock', style: AppTextStyles.bodySmall),
                                    Text(
                                      '${item.availableQty.toStringAsFixed(0)} / ${item.totalQty.toStringAsFixed(0)} kg',
                                      style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: capacityRatio.clamp(0.0, 1.0),
                                    backgroundColor: AppColors.kBorder,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      item.status == 'Good'
                                          ? AppColors.kGreen
                                          : item.status == 'Low'
                                              ? AppColors.kAmber
                                              : AppColors.kRose,
                                    ),
                                    minHeight: 8,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Lower Stats Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Stock Value', style: AppTextStyles.bodySmall),
                                        Text(
                                          Formatters.formatBDT(item.availableQty * item.pricePerKg),
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.kBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('Shelf Life', style: AppTextStyles.bodySmall),
                                        Text(
                                          expiryDays <= 0
                                              ? 'Expired'
                                              : '$expiryDays Days left',
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: expiryDays <= 3 ? AppColors.kRose : AppColors.kTextPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Action Button
                                AgriButton(
                                  label: 'Adjust Inventory',
                                  icon: Icons.edit_note,
                                  backgroundColor: AppColors.kBlue,
                                  onPressed: () => _showAdjustStockSheet(context, item),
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

  Widget _buildQuickMetric(String label, String value, IconData icon, {bool isCritical = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isCritical ? AppColors.kRoseLight : Colors.white.withOpacity(0.8), size: 20),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.bodyLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.7), fontSize: 11)),
      ],
    );
  }

  void _showAdjustStockSheet(BuildContext context, RetailerStock item) {
    final availableController = TextEditingController(text: item.availableQty.toStringAsFixed(0));
    final totalController = TextEditingController(text: item.totalQty.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.kSurface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.all(24.0),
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
                const SizedBox(height: 16),
                Text(
                  'Adjust Stock Level',
                  style: AppTextStyles.h2.copyWith(fontSize: 20),
                ),
                Text(
                  item.productName,
                  style: AppTextStyles.subtitle.copyWith(color: AppColors.kBlue),
                ),
                const Divider(height: 24),
                const SizedBox(height: 8),

                // Available Qty
                Text('Available Stock (kg)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: availableController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 500',
                    suffixText: 'kg',
                  ),
                ),
                const SizedBox(height: 16),

                // Total Qty
                Text('Total Capacity (kg)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: totalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 1000',
                    suffixText: 'kg',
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: const BorderSide(color: AppColors.kBorder),
                        ),
                        child: Text('Cancel', style: TextStyle(color: AppColors.kTextSecondary)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AgriButton(
                        label: 'Save Changes',
                        backgroundColor: AppColors.kBlue,
                        onPressed: () {
                          final double? available = double.tryParse(availableController.text);
                          final double? total = double.tryParse(totalController.text);
                          if (available != null && total != null && available <= total) {
                            ref.read(retailerProvider.notifier).adjustStock(
                                  item.id,
                                  available,
                                  total,
                                );
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Stock levels adjusted successfully!'),
                                backgroundColor: AppColors.kBlue,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter valid quantities (Available <= Total).'),
                                backgroundColor: AppColors.kRose,
                              ),
                            );
                          }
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
  }
}
