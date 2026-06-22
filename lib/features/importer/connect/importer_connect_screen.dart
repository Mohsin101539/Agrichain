import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/connect_provider.dart';
import '../../../data/models/connect_profile_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/connect_profile_card.dart';
import '../../../shared/animations/stagger_list.dart';

class ImporterConnectScreen extends ConsumerStatefulWidget {
  const ImporterConnectScreen({super.key});

  @override
  ConsumerState<ImporterConnectScreen> createState() => _ImporterConnectScreenState();
}

class _ImporterConnectScreenState extends ConsumerState<ImporterConnectScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final connectState = ref.watch(connectProvider);

    // Filter Exporter Profiles
    final exporters = connectState.exporters.where((profile) {
      return profile.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (profile.city.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          (profile.exportDestinations?.any((d) => d.toLowerCase().contains(_searchQuery.toLowerCase())) ?? false);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: AppBar(
        title: Text('Exporter Registry', style: AppTextStyles.h2.copyWith(color: Colors.white)),
        backgroundColor: AppColors.kRose,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Banner instruction
          Container(
            width: double.infinity,
            color: AppColors.kRose,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 4),
            child: Text(
              'Connect directly with certified bulk exporters in Bangladesh. Establish direct cargo routing channels.',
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
                hintText: 'Search exporters by name, ports, or certification...',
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

          // Exporters List
          Expanded(
            child: exporters.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.link_off_outlined, size: 48, color: AppColors.kTextMuted),
                        SizedBox(height: 12),
                        Text('No exporters found.', style: TextStyle(color: AppColors.kTextSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: exporters.length,
                    itemBuilder: (context, index) {
                      final profile = exporters[index];
                      return StaggerList(
                        index: index,
                        child: ConnectProfileCard(
                          profile: profile,
                          roleColor: AppColors.kPurple, // Purple represents Exporter Role
                          ctaLabel: 'Establish Contract',
                          onRequest: () {
                            ref.read(connectProvider.notifier).sendRequest(profile.id, 'exporter');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('B2B Trade contract request sent to ${profile.name}!'),
                                backgroundColor: AppColors.kGreen,
                              ),
                            );
                          },
                          onViewProfile: () => _showExporterDetailSheet(context, profile),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showExporterDetailSheet(BuildContext context, ConnectProfile profile) {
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
                        Text('Verified Exporter • Port of Chittagong', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.kPurpleLight, borderRadius: BorderRadius.circular(8)),
                    child: Text('RANK #${profile.rank}', style: AppTextStyles.uppercaseBadge.copyWith(color: AppColors.kPurple)),
                  ),
                ],
              ),
              const Divider(height: 24),
              const SizedBox(height: 8),

              // Specifications list
              _buildExporterSpecRow(Icons.location_city, 'Dhaka Office', '${profile.city}, Bangladesh'),
              const SizedBox(height: 12),
              _buildExporterSpecRow(
                Icons.public,
                'Primary Export Regions',
                profile.exportDestinations?.join(', ') ?? 'Global',
              ),
              const SizedBox(height: 12),
              _buildExporterSpecRow(Icons.scale, 'Annual Capacity', '15,000+ Metric Tons'),
              const SizedBox(height: 12),
              _buildExporterSpecRow(Icons.security, 'Certifications', 'Phytosanitary Clearance, ISO 22000, GAP'),
              const SizedBox(height: 24),

              Text('B2B Trade Capability Statement', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                'Equipped with modern temperature-controlled cold storages in Tejgaon and Chittagong Port area. Actively seeking contract vegetable and grain retailers for steady procurement queues with 15-day payment cycles.',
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
                      child: Text('Close Desk', style: TextStyle(color: AppColors.kTextSecondary)),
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

  Widget _buildExporterSpecRow(IconData icon, String label, String val) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.kPurple, size: 20),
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
