import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../providers/farmer_provider.dart';
import '../../../data/models/farmer_product_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';
import '../../../shared/animations/stagger_list.dart';

class FarmerProductsScreen extends ConsumerStatefulWidget {
  const FarmerProductsScreen({super.key});

  @override
  ConsumerState<FarmerProductsScreen> createState() => _FarmerProductsScreenState();
}

class _FarmerProductsScreenState extends ConsumerState<FarmerProductsScreen> {
  String _activeFilter = 'All';

  List<FarmerProduct> _getFilteredProducts(List<FarmerProduct> products) {
    if (_activeFilter == 'All') return products;
    if (_activeFilter == 'Active') return products.where((p) => p.status == 'Active').toList();
    if (_activeFilter == 'Sold Out') return products.where((p) => p.status == 'Sold Out').toList();
    if (_activeFilter == 'Grade A') return products.where((p) => p.grade == 'A').toList();
    if (_activeFilter == 'Grade B') return products.where((p) => p.grade == 'B').toList();
    return products;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(farmerProvider);

    final filteredProducts = _getFilteredProducts(state.products);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AgriAppBar(
        title: 'My Listings',
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppColors.kGreen),
            onPressed: () => _showAddProductBottomSheet(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Row
          Container(
            height: 48,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('Active'),
                _buildFilterChip('Sold Out'),
                _buildFilterChip('Grade A'),
                _buildFilterChip('Grade B'),
              ],
            ),
          ),

          // Grid View
          Expanded(
            child: filteredProducts.isEmpty
                ? Center(
                    child: Text(
                      'No products matching this filter.',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];

                      return StaggerList(
                        index: index,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.kSurface,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x06000000),
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image + Grade badge
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                    child: Image.network(
                                      product.imageUrl,
                                      height: 110,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        height: 110,
                                        color: AppColors.kGreenLight,
                                        child: Icon(Icons.broken_image, color: AppColors.kGreen),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: product.grade == 'A'
                                            ? AppColors.kGreen
                                            : product.grade == 'B'
                                                ? AppColors.kAmber
                                                : AppColors.kRose,
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      child: Text(
                                        'GRADE ${product.grade}',
                                        style: AppTextStyles.uppercaseBadge.copyWith(
                                          color: Colors.white,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Info content
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.category.toUpperCase(),
                                      style: AppTextStyles.label.copyWith(
                                        color: AppColors.kTextMuted,
                                        fontSize: 9,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      product.name,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '৳${product.price.toStringAsFixed(0)}/${product.unit}',
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            color: AppColors.kGreen,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Qty: ${product.quantity}',
                                          style: AppTextStyles.bodySmall,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        StatusChip(status: product.status),
                                        Row(
                                          children: [
                                            IconButton(
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.kTextSecondary),
                                              onPressed: () {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Edit feature mocked.')),
                                                );
                                              },
                                            ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.kRose),
                                              onPressed: () {
                                                ref.read(farmerProvider.notifier).deleteProduct(product.id);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Deleted ${product.name}')),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductBottomSheet(context),
        backgroundColor: AppColors.kGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterChip(String filter) {
    final bool isSelected = _activeFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = filter;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.kGreen : AppColors.kSurface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.kBorder,
          ),
        ),
        child: Center(
          child: Text(
            filter,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isSelected ? Colors.white : AppColors.kTextSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  void _showAddProductBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.kSurface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(20),
              child: _AddProductForm(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
}

class _AddProductForm extends ConsumerStatefulWidget {
  final ScrollController scrollController;

  const _AddProductForm({required this.scrollController});

  @override
  ConsumerState<_AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends ConsumerState<_AddProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController();

  String _category = 'Vegetables';
  String _unit = 'kg';
  String _grade = 'A';
  DateTime _harvestDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newProduct = FarmerProduct(
        id: 'P-${100 + ref.read(farmerProvider).products.length + 1}',
        name: _nameController.text,
        category: _category,
        price: double.parse(_priceController.text),
        unit: _unit,
        grade: _grade,
        status: 'Active',
        quantity: double.parse(_qtyController.text),
        harvestDate: _harvestDate,
        imageUrl: 'https://images.unsplash.com/photo-1595855759920-86582396756a?w=500&auto=format&fit=crop',
      );

      ref.read(farmerProvider.notifier).addProduct(newProduct);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully listed ${newProduct.name}!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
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
            'Add New Product',
            style: AppTextStyles.h2,
          ),
          const SizedBox(height: 16),

          // Name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Product Name', hintText: 'e.g. Red Chilli'),
            validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
          ),
          const SizedBox(height: 16),

          // Category
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: ['Vegetables', 'Grain', 'Tuber', 'Fish', 'Fruit']
                .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _category = val);
            },
          ),
          const SizedBox(height: 16),

          // Qty & Unit
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _qtyController,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || double.tryParse(value) == null ? 'Enter valid number' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: ['kg', 'maund', 'ton', 'piece']
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _unit = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Price
          TextFormField(
            controller: _priceController,
            decoration: InputDecoration(
              labelText: 'Price (৳) per $_unit',
            ),
            keyboardType: TextInputType.number,
            validator: (value) => value == null || double.tryParse(value) == null ? 'Enter valid price' : null,
          ),
          const SizedBox(height: 16),

          // Grade (Segmented)
          Text('Grade', style: AppTextStyles.subtitle.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: ['A', 'B', 'C'].map((g) {
              final bool isSel = _grade == g;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _grade = g),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.kGreen : AppColors.kBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isSel ? Colors.transparent : AppColors.kBorder),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Grade $g',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isSel ? Colors.white : AppColors.kTextPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Date Picker
          ListTile(
            title: Text('Harvest Date: ${DateFormat('dd MMM yyyy').format(_harvestDate)}'),
            trailing: const Icon(Icons.calendar_month, color: AppColors.kGreen),
            tileColor: AppColors.kBg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _harvestDate,
                firstDate: DateTime(2025),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null) {
                setState(() => _harvestDate = picked);
              }
            },
          ),
          const SizedBox(height: 24),

          AgriButton(
            label: 'Submit Listing',
            backgroundColor: AppColors.kGreen,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
