import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/connect_provider.dart';
import '../../../data/models/connect_profile_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/connect_profile_card.dart';
import '../../../shared/animations/stagger_list.dart';

class ExporterConnectScreen extends ConsumerStatefulWidget {
  const ExporterConnectScreen({super.key});

  @override
  ConsumerState<ExporterConnectScreen> createState() => _ExporterConnectScreenState();
}

class _ExporterConnectScreenState extends ConsumerState<ExporterConnectScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final connectState = ref.watch(connectProvider);

    // Filter Importer Profiles
    final importers = connectState.importers.where((profile) {
      return profile.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (profile.country?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          profile.products.any((p) => p.toLowerCase().contains(_searchQuery.toLowerCase()));
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Global Buyer Desk', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kPurple,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Banner instruction
          Container(
            width: double.infinity,
            color: AppColors.kPurple,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 4),
            child: Text(
              'Bid for active global sourcing contracts. Establish direct export channels with international importers.',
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
                hintText: 'Search international importers by country, crop...',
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

          // Importers List
          Expanded(
            child: importers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.public_off_outlined, size: 48, color: AppColors.kTextMuted),
                        SizedBox(height: 12),
                        Text('No international importers match search.', style: TextStyle(color: AppColors.kTextSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: importers.length,
                    itemBuilder: (context, index) {
                      final profile = importers[index];
                      return StaggerList(
                        index: index,
                        child: ConnectProfileCard(
                          profile: profile,
                          roleColor: AppColors.kRose, // Rose represents Importer Role
                          ctaLabel: 'Submit FOB Offer',
                          onRequest: () {
                            ref.read(connectProvider.notifier).sendRequest(profile.id, 'importer');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Export CIF proposal submitted to ${profile.name}!'),
                                backgroundColor: AppColors.kGreen,
                              ),
                            );
                          },
                          onViewProfile: () => _showImporterDetailSheet(context, profile),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showImporterDetailSheet(BuildContext context, ConnectProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.kSurface,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.kBorder, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name, style: AppTextStyles.h2.copyWith(fontSize: 22)),
                        Text('Verified Global Importer ${profile.countryFlag ?? ""}', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.kRoseLight, borderRadius: BorderRadius.circular(8)),
                    child: Text('RANK #${profile.rank}', style: AppTextStyles.uppercaseBadge.copyWith(color: AppColors.kRose)),
                  ),
                ],
              ),
              const Divider(height: 24),
              const SizedBox(height: 8),

              // Specifications list
              _buildSpecRow(Icons.location_city, 'Base Port', '${profile.city}, ${profile.country ?? ""}'),
              const SizedBox(height: 12),
              _buildSpecRow(Icons.shopping_basket_outlined, 'Target Procurement Items', profile.products.join(', ')),
              const SizedBox(height: 12),
              _buildSpecRow(Icons.payments_outlined, 'Target Value Budget', '${profile.avgOrderValue} per cargo'),
              const SizedBox(height: 12),
              _buildSpecRow(Icons.history_toggle_off, 'Supply Chain Terms', 'CIF (Cost, Insurance & Freight) or FOB (Free On Board)'),
              const SizedBox(height: 24),

              Text('Sourcing Contract Details', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Interested in contract pricing for large bulk supplies of potatoes and rice from Bangladesh. Requires SGS third-party crop inspection reports at load port and Phytosanitary clearance pre-cleared before cargo release.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
              ),
              const SizedBox(height: 28),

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
                      child: Text('Close Sourcing Desk', style: TextStyle(color: AppColors.kTextSecondary)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpecRow(IconData icon, String label, String val) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.kRose, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
              Text(val, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}
