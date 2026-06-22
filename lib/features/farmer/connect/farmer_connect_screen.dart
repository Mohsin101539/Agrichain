import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/connect_provider.dart';
import '../../../data/models/connect_profile_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/connect_profile_card.dart';
import '../../../shared/animations/stagger_list.dart';

class FarmerConnectScreen extends ConsumerStatefulWidget {
  const FarmerConnectScreen({super.key});

  @override
  ConsumerState<FarmerConnectScreen> createState() => _FarmerConnectScreenState();
}

class _FarmerConnectScreenState extends ConsumerState<FarmerConnectScreen> {
  String _searchQuery = '';
  String _activeFilter = 'All';

  List<ConnectProfile> _getFilteredRetailers(List<ConnectProfile> profiles) {
    List<ConnectProfile> filtered = profiles;

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((p) =>
              p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.products.any((prod) => prod.toLowerCase().contains(_searchQuery.toLowerCase())))
          .toList();
    }

    // Apply chips filter
    if (_activeFilter == 'Verified') {
      filtered = filtered.where((p) => p.isVerified).toList();
    } else if (_activeFilter == 'Near You') {
      filtered = filtered.where((p) => p.city == 'Dhaka' || p.city == 'Jessore').toList();
    } else if (_activeFilter == 'High Volume') {
      filtered = filtered.where((p) => p.totalOrders >= 25).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final connectState = ref.watch(connectProvider);
    final filteredRetailers = _getFilteredRetailers(connectState.retailers);

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'Connect with Retailers',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subheading + Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top retailers actively sourcing your crops',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Search retailers by name or crop...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.kTextSecondary),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.kBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.kBlue),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Filter chips
          Container(
            height: 40,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('Verified'),
                _buildFilterChip('Near You'),
                _buildFilterChip('High Volume'),
              ],
            ),
          ),

          // Retailers List
          Expanded(
            child: filteredRetailers.isEmpty
                ? Center(
                    child: Text(
                      'No matching retailers found.',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredRetailers.length,
                    itemBuilder: (context, index) {
                      final retailer = filteredRetailers[index];

                      return StaggerList(
                        index: index,
                        child: ConnectProfileCard(
                          profile: retailer,
                          roleColor: AppColors.kBlue, // Retailers color is Blue
                          ctaLabel: 'Send Request',
                          onRequest: () {
                            ref.read(connectProvider.notifier).sendRequest(retailer.id, 'retailer');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Request sent to ${retailer.name}!'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          onViewProfile: () => _showRetailerProfileBottomSheet(context, retailer),
                        ),
                      );
                    },
                  ),
          ),
        ],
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
          color: isSelected ? AppColors.kBlue : AppColors.kSurface,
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
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  void _showRetailerProfileBottomSheet(BuildContext context, ConnectProfile retailer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          maxChildSize: 0.8,
          minChildSize: 0.4,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.kSurface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(24),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: AppColors.kBorder, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Business overview
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.kBlue,
                        child: Text(
                          retailer.name.substring(0, 2).toUpperCase(),
                          style: AppTextStyles.h2.copyWith(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    retailer.name,
                                    style: AppTextStyles.h2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (retailer.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified, color: AppColors.kBlue, size: 20),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '📍 Warehouse: Tejgaon Industrial Area, ${retailer.city}',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.kBorder),
                  const SizedBox(height: 16),

                  // Metrics block
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricBox('⭐ ${retailer.rating} Rating', 'Trust Score'),
                      _buildMetricBox('📦 ${retailer.totalOrders} trades', 'Trades Completed'),
                      _buildMetricBox(retailer.avgOrderValue, 'Avg Trade Value'),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Sourced Crops
                  Text(
                    'Crops Sourced',
                    style: AppTextStyles.subtitle.copyWith(color: AppColors.kTextPrimary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: retailer.products.map((p) {
                      return Chip(
                        label: Text(p),
                        backgroundColor: AppColors.kBlueLight,
                        labelStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.kBlue, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                        side: BorderSide.none,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Call to actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Calling Rahman Traders...')),
                            );
                          },
                          icon: const Icon(Icons.phone, color: AppColors.kBlue),
                          label: Text('Call', style: TextStyle(color: AppColors.kBlue, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.kBlue),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Chat system starting...')),
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                          label: const Text('Start Chat', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.kBlue,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMetricBox(String val, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.kBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(val, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.label.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
