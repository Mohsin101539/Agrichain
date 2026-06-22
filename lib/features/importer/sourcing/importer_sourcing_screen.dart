import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/importer_provider.dart';
import '../../../providers/exporter_provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/exporter_order_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/animations/stagger_list.dart';

class ImporterSourcingScreen extends ConsumerStatefulWidget {
  const ImporterSourcingScreen({super.key});

  @override
  ConsumerState<ImporterSourcingScreen> createState() => _ImporterSourcingScreenState();
}

class _ImporterSourcingScreenState extends ConsumerState<ImporterSourcingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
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
    final importerState = ref.watch(importerProvider);
    final exporterState = ref.watch(exporterProvider);

    // Hardcoded list of premium export-quality crops from Bangladesh
    final List<Map<String, dynamic>> exportCrops = [
      {
        'id': 'EXP-C101',
        'name': 'Chinigura Rice (Premium)',
        'category': 'Grain',
        'priceUSDPerTon': 820,
        'moqTons': 5.0,
        'image': 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=500&auto=format&fit=crop',
        'grade': 'A+',
      },
      {
        'id': 'EXP-C102',
        'name': 'Himsagar Mango (Export Grade)',
        'category': 'Fruit',
        'priceUSDPerTon': 1450,
        'moqTons': 2.0,
        'image': 'https://images.unsplash.com/photo-1553279768-865429fa0078?w=500&auto=format&fit=crop',
        'grade': 'A',
      },
      {
        'id': 'EXP-C103',
        'name': 'Fresh Organic Ginger',
        'category': 'Spice',
        'priceUSDPerTon': 1100,
        'moqTons': 3.0,
        'image': 'https://images.unsplash.com/photo-1618220179428-22790b461013?w=500&auto=format&fit=crop',
        'grade': 'A',
      },
      {
        'id': 'EXP-C104',
        'name': 'Red Potato (Diamond Quality)',
        'category': 'Tuber',
        'priceUSDPerTon': 480,
        'moqTons': 10.0,
        'image': 'https://images.unsplash.com/photo-1596003903067-bf5762ad5c17?w=500&auto=format&fit=crop',
        'grade': 'B+',
      },
    ];

    final filteredCrops = exportCrops.where((c) {
      return c['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Global Sourcing Hub', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kRose,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          labelStyle: AppTextStyles.label.copyWith(fontSize: 13, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Export Catalog', icon: Icon(Icons.public)),
            Tab(text: 'My RFQs', icon: Icon(Icons.request_quote)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Export Catalog
          Column(
            children: [
              // Search field
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search export-quality crops from Bangladesh...',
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
                      borderSide: const BorderSide(color: AppColors.kRose, width: 1.5),
                    ),
                  ),
                ),
              ),

              // Catalog list
              Expanded(
                child: filteredCrops.isEmpty
                    ? const Center(child: Text('No crops match your search'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredCrops.length,
                        itemBuilder: (context, index) {
                          final crop = filteredCrops[index];
                          return StaggerList(
                            index: index,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: AgriCard(
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        crop['image'],
                                        width: 90,
                                        height: 90,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, o, s) => Container(
                                          width: 90,
                                          height: 90,
                                          color: AppColors.kBorder,
                                          child: const Icon(Icons.broken_image, color: AppColors.kTextMuted),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(crop['name'], style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(color: AppColors.kRoseLight, borderRadius: BorderRadius.circular(4)),
                                                child: Text('Grade ${crop['grade']}', style: AppTextStyles.uppercaseBadge.copyWith(fontSize: 8, color: AppColors.kRose)),
                                              )
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text('MOQ: ${crop['moqTons']} Tons • Category: ${crop['category']}', style: AppTextStyles.bodySmall),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${Formatters.formatUSD(crop['priceUSDPerTon'])} / Ton',
                                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.kRose),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => _showBuySheet(context, crop, exporterState.exchangeRateUSD),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.kRose,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                child: const Text('Source', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                              )
                                            ],
                                          )
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              )
            ],
          ),

          // Tab 2: RFQs
          _buildRFQTab(importerState.rfqs),
        ],
      ),
    );
  }

  Widget _buildRFQTab(List<ImporterRFQ> rfqs) {
    return Scaffold(
      backgroundColor: AppColors.kBg,
      body: rfqs.isEmpty
          ? const Center(child: Text('No RFQs created.'))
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
                      accentColor: AppColors.kRose,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(rfq.productName, style: AppTextStyles.h3.copyWith(fontSize: 16)),
                              StatusChip(status: rfq.incoterm),
                            ],
                          ),
                          const Divider(height: 20, color: AppColors.kBorder),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildDetailCol('Exporter', rfq.exporterName),
                              _buildDetailCol('Req Volume', '${rfq.quantity} ${rfq.unit}'),
                              _buildDetailCol('Target CIF', Formatters.formatUSD(rfq.targetPriceUSD)),
                              _buildDetailCol('Port', rfq.deliveryPort),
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
        backgroundColor: AppColors.kRose,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Post Global RFQ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildDetailCol(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
        const SizedBox(height: 2),
        Text(val, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  void _showBuySheet(BuildContext context, Map<String, dynamic> crop, double exchangeRate) {
    final qtyController = TextEditingController(text: crop['moqTons'].toString());
    double selectedQty = crop['moqTons'];
    String incoterm = 'CIF';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final double subtotal = crop['priceUSDPerTon'] * selectedQty;
            final double seaFreight = incoterm == 'CIF' ? (subtotal * 0.08) : 0.0; // 8% freight fee for CIF
            final double totalUSD = subtotal + seaFreight;
            final double totalBDT = totalUSD * exchangeRate;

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
                    Text('Global Import Procurement', style: AppTextStyles.h2.copyWith(fontSize: 20)),
                    Text('${crop['name']} (Grade ${crop['grade']})', style: AppTextStyles.subtitle.copyWith(color: AppColors.kRose)),
                    const Divider(height: 24),

                    // Amount Pick
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Volume Sourced (Tons)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                            Text('Minimum MOQ: ${crop['moqTons']} Tons', style: AppTextStyles.bodySmall),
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
                            decoration: const InputDecoration(suffixText: 'Tons', contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Incoterm drop selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Shipping Terms (Incoterm)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                        DropdownButton<String>(
                          value: incoterm,
                          items: const [
                            DropdownMenuItem(value: 'CIF', child: Text('CIF (Port Jebel Ali)')),
                            DropdownMenuItem(value: 'FOB', child: Text('FOB (Dhaka Port)')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setSheetState(() {
                                incoterm = val;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Price details
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.kBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.kBorder)),
                      child: Column(
                        children: [
                          _buildPriceRow('Crop Subtotal (USD)', Formatters.formatUSD(subtotal)),
                          const SizedBox(height: 6),
                          _buildPriceRow('Ocean Freight & Duty (USD)', Formatters.formatUSD(seaFreight)),
                          const Divider(height: 16),
                          _buildPriceRow('Cargo Value (USD)', Formatters.formatUSD(totalUSD), isBold: true, textColor: AppColors.kRose),
                          const SizedBox(height: 4),
                          _buildPriceRow('Equivalent BDT (৳)', Formatters.formatBDT(totalBDT), isBold: false, textColor: AppColors.kTextSecondary),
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
                            label: 'Confirm Cargo Order',
                            backgroundColor: AppColors.kRose,
                            onPressed: selectedQty < crop['moqTons']
                                ? null
                                : () {
                                    final randomId = 'ORD-${Random().nextInt(8000) + 1000}';
                                    
                                    // 1. Order representing Importer Purchase
                                    final newOrder = OrderModel(
                                      id: randomId,
                                      date: DateTime.now(),
                                      buyerName: 'Gulf Agri Sourcing',
                                      buyerRole: 'importer',
                                      sellerName: 'Jahan Export Corp',
                                      sellerRole: 'exporter',
                                      productName: crop['name'],
                                      quantity: selectedQty,
                                      unit: 'tons',
                                      totalPrice: totalBDT, // standard ledger values are in BDT
                                      status: 'Pending',
                                      portalType: 'exporter_sale',
                                    );

                                    ref.read(importerProvider.notifier).placeImporterOrder(newOrder);

                                    // 2. Insert shipment pipeline into Exporter states
                                    final newShipment = ExporterOrder(
                                      id: 'EXP-${Random().nextInt(800) + 100}',
                                      destination: 'United Arab Emirates',
                                      destinationFlag: '🇦🇪',
                                      product: crop['name'],
                                      supplier: 'Rahman Traders', // simulated bulk sourcing
                                      valueUSD: totalUSD,
                                      status: 'Sourcing',
                                      invoiceCompleted: false,
                                      blCompleted: false,
                                      cooCompleted: false,
                                      phytoCompleted: false,
                                    );

                                    ref.read(exporterProvider.notifier).addShipment(newShipment);

                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('International cargo purchase placed! ID: $randomId'),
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
                Text('Request Global Cargo Bid', style: AppTextStyles.h2.copyWith(fontSize: 20)),
                Text('Sourcing FOB/CIF quotes from Bangladeshi exporters', style: AppTextStyles.bodySmall),
                const Divider(height: 24),

                Text('Crop Name Required', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(hintText: 'e.g. Chinigura Rice Premium'),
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
                            decoration: const InputDecoration(hintText: 'e.g. 15'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Target Budget (USD)', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          TextField(
                            controller: budgetController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: 'e.g. 12000'),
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
                        label: 'Submit Global RFQ',
                        backgroundColor: AppColors.kRose,
                        onPressed: () {
                          final double? qty = double.tryParse(qtyController.text);
                          final double? budget = double.tryParse(budgetController.text);

                          if (nameController.text.isNotEmpty && qty != null && budget != null) {
                            final newRFQ = ImporterRFQ(
                              id: 'IRQ-${Random().nextInt(800) + 100}',
                              productName: nameController.text,
                              exporterName: 'Jahan Export Corp',
                              quantity: qty,
                              unit: 'tons',
                              incoterm: 'CIF',
                              targetPriceUSD: budget,
                              deliveryPort: 'Port of London',
                              requestedDate: DateTime.now().add(const Duration(days: 10)),
                            );

                            ref.read(importerProvider.notifier).submitRFQ(newRFQ);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Global RFQ posted! Exporters notified.'),
                                backgroundColor: AppColors.kRose,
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
