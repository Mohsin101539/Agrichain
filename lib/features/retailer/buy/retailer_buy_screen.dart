import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/retailer_provider.dart';
import '../../../providers/farmer_provider.dart';
import '../../../data/models/farmer_product_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/mock/mock_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/widgets/market_price_ticker.dart';
import '../../../shared/animations/stagger_list.dart';

class RetailerBuyScreen extends ConsumerStatefulWidget {
  const RetailerBuyScreen({super.key});

  @override
  ConsumerState<RetailerBuyScreen> createState() => _RetailerBuyScreenState();
}

class _RetailerBuyScreenState extends ConsumerState<RetailerBuyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _categoryFilter = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final retailerState = ref.watch(retailerProvider);
    final farmerState = ref.watch(farmerProvider);

    // Filter farmer products
    final activeCrops = farmerState.products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _categoryFilter == 'All' || p.category == _categoryFilter;
      final matchesStatus = p.status == 'Active' && p.quantity > 0;
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              // Dynamic Market price scroll bar at top
              SliverToBoxAdapter(
                child: MarketPriceTicker(prices: MockData.marketPrices),
              ),
              SliverAppBar(
                title: Text('Crop Marketplace', style: AppTextStyles.h2.copyWith(color: AppColors.kTextPrimary)),
                backgroundColor: AppColors.kSurface,
                pinned: true,
                floating: true,
                elevation: 0.5,
                bottom: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.kBlue,
                  labelColor: AppColors.kBlue,
                  unselectedLabelColor: AppColors.kTextSecondary,
                  labelStyle: AppTextStyles.label.copyWith(fontSize: 13, fontWeight: FontWeight.bold),
                  tabs: const [
                    Tab(text: 'Farmer Catalog', icon: Icon(Icons.storefront_outlined)),
                    Tab(text: 'Retailer RFQs', icon: Icon(Icons.request_quote_outlined)),
                  ],
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Catalog
              _buildCatalogView(activeCrops),

              // Tab 2: RFQs
              _buildRFQView(retailerState.rfqs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogView(List<FarmerProduct> crops) {
    return Column(
      children: [
        // Category filters & Search input
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search farm fresh crops...',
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

              // Categories row
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ['All', 'Vegetables', 'Grain', 'Tuber'].map((cat) {
                    final isSelected = _categoryFilter == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _categoryFilter = cat;
                            });
                          }
                        },
                        selectedColor: AppColors.kBlue.withOpacity(0.15),
                        backgroundColor: AppColors.kSurface,
                        labelStyle: AppTextStyles.label.copyWith(
                          color: isSelected ? AppColors.kBlue : AppColors.kTextSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? AppColors.kBlue : AppColors.kBorder,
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

        // Grid of crops
        Expanded(
          child: crops.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.spa_outlined, size: 48, color: AppColors.kTextMuted),
                      SizedBox(height: 12),
                      Text('No fresh crops matching selected filters', style: TextStyle(color: AppColors.kTextSecondary)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: crops.length,
                  itemBuilder: (context, index) {
                    final crop = crops[index];
                    return StaggerList(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AgriCard(
                          child: Row(
                            children: [
                              // Crop Image with ClipRRect
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  crop.imageUrl,
                                  width: 90,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, o, s) => Container(
                                    width: 90,
                                    height: 90,
                                    color: AppColors.kBorder,
                                    child: const Icon(Icons.image_not_supported, color: AppColors.kTextMuted),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Crop Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          crop.name,
                                          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.kBlueLight,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            'Grade ${crop.grade}',
                                            style: AppTextStyles.uppercaseBadge.copyWith(
                                              color: AppColors.kBlue,
                                              fontSize: 9,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Harvested: ${Formatters.formatDate(crop.harvestDate)}',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '৳${crop.price.toStringAsFixed(0)} / ${crop.unit}',
                                              style: AppTextStyles.bodyMedium.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.kGreen,
                                              ),
                                            ),
                                            Text(
                                              'Available: ${crop.quantity.toStringAsFixed(0)} ${crop.unit}',
                                              style: AppTextStyles.bodySmall,
                                            ),
                                          ],
                                        ),
                                        ElevatedButton(
                                          onPressed: () => _showBuySheet(context, crop),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.kBlue,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text('Buy Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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
    );
  }

  Widget _buildRFQView(List<RetailerRFQ> rfqs) {
    return Scaffold(
      backgroundColor: AppColors.kBg,
      body: rfqs.isEmpty
          ? const Center(
              child: Text('No RFQs created yet.', style: TextStyle(color: AppColors.kTextSecondary)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rfqs.length,
              itemBuilder: (context, index) {
                final rfq = rfqs[index];
                return StaggerList(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AgriCard(
                      accentColor: AppColors.kAmber,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(rfq.productName, style: AppTextStyles.h3.copyWith(fontSize: 16)),
                              const StatusChip(status: 'Open RFQ'),
                            ],
                          ),
                          const Divider(height: 20, color: AppColors.kBorder),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildRFQDetailColumn('Req Quantity', '${rfq.quantity} ${rfq.unit}'),
                              _buildRFQDetailColumn('Budget Target', Formatters.formatBDT(rfq.budget)),
                              _buildRFQDetailColumn('Delivery By', Formatters.formatDate(rfq.deliveryDate)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRFQSheet(context),
        backgroundColor: AppColors.kBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Post New RFQ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildRFQDetailColumn(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
        const SizedBox(height: 2),
        Text(val, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showBuySheet(BuildContext context, FarmerProduct crop) {
    final qtyController = TextEditingController(text: '10');
    double selectedQty = 10;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final double subtotal = crop.price * selectedQty;
            final double logisticsFee = subtotal * 0.03; // 3% escrow/transportation fee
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
                    Text('B2B Crop Purchase', style: AppTextStyles.h2.copyWith(fontSize: 20)),
                    Text('${crop.name} (Grade ${crop.grade})', style: AppTextStyles.subtitle.copyWith(color: AppColors.kBlue)),
                    const Divider(height: 24),
                    const SizedBox(height: 8),

                    // Amount Picker
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Enter Purchase Qty (${crop.unit})', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                            Text('Max available: ${crop.quantity.toStringAsFixed(0)} ${crop.unit}', style: AppTextStyles.bodySmall),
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
                            decoration: InputDecoration(
                              suffixText: crop.unit,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
                          _buildPriceRow('Crop Price (${crop.price.toStringAsFixed(0)}/kg)', Formatters.formatBDT(subtotal)),
                          const SizedBox(height: 6),
                          _buildPriceRow('Logistics Escrow (3%)', Formatters.formatBDT(logisticsFee)),
                          const Divider(height: 16),
                          _buildPriceRow(
                            'Grand Total',
                            Formatters.formatBDT(total),
                            isBold: true,
                            textColor: AppColors.kGreen,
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
                            label: 'Confirm B2B Buy',
                            backgroundColor: AppColors.kBlue,
                            onPressed: (selectedQty <= 0 || selectedQty > crop.quantity)
                                ? null
                                : () {
                                    final randomId = 'ORD-${Random().nextInt(8000) + 1000}';
                                    final newOrder = OrderModel(
                                      id: randomId,
                                      date: DateTime.now(),
                                      buyerName: 'Rahman Traders',
                                      buyerRole: 'retailer',
                                      sellerName: 'Karim\'s Farm', // Default simulated farmer
                                      sellerRole: 'farmer',
                                      productName: crop.name,
                                      quantity: selectedQty,
                                      unit: crop.unit,
                                      totalPrice: total,
                                      status: 'Pending',
                                      portalType: 'farmer_sale',
                                    );

                                    // 1. Add order to Retailer Purchases
                                    ref.read(retailerProvider.notifier).buyFromFarmer(newOrder);

                                    // 2. Add order to Farmer Sales
                                    ref.read(farmerProvider.notifier).addOrder(newOrder);

                                    // 3. Deduct stock from Farmer
                                    final updatedCrop = crop.copyWith(
                                      quantity: crop.quantity - selectedQty,
                                      status: crop.quantity - selectedQty <= 0 ? 'Sold Out' : crop.status,
                                    );
                                    ref.read(farmerProvider.notifier).updateProduct(updatedCrop);

                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('B2B Purchase placed! Order ID: $randomId'),
                                        backgroundColor: AppColors.kGreen,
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

  void _showAddRFQSheet(BuildContext context) {
    final nameController = TextEditingController();
    final qtyController = TextEditingController();
    final budgetController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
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
                Text('Create Request for Quotation', style: AppTextStyles.h2.copyWith(fontSize: 20)),
                Text('Sourcing direct quotes from farmers', style: AppTextStyles.bodySmall),
                const Divider(height: 24),

                Text('Crop Name Required', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(hintText: 'e.g. Fresh Red Onion'),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Quantity (Tons)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: 'e.g. 5'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Budget (BDT)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: budgetController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: 'e.g. 150000'),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                        label: 'Submit RFQ',
                        backgroundColor: AppColors.kBlue,
                        onPressed: () {
                          final double? qty = double.tryParse(qtyController.text);
                          final double? budget = double.tryParse(budgetController.text);

                          if (nameController.text.isNotEmpty && qty != null && budget != null) {
                            final newRFQ = RetailerRFQ(
                              id: 'RFQ-${Random().nextInt(800) + 100}',
                              productName: nameController.text,
                              quantity: qty,
                              unit: 'tons',
                              budget: budget,
                              deliveryDate: DateTime.now().add(const Duration(days: 7)),
                            );

                            ref.read(retailerProvider.notifier).addRFQ(newRFQ);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Request for Quotation posted! Farmers notified.'),
                                backgroundColor: AppColors.kBlue,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill out all fields correctly.'),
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
