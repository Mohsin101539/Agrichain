import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/admin_user_model.dart';
import '../../../providers/admin_provider.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_button.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _searchQuery = '';
  String _roleFilter = 'All';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);
    final users = adminState.users;

    // Filtered users list
    final filteredUsers = users.where((u) {
      final matchesSearch = u.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.phone.contains(_searchQuery) ||
          u.id.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesRole = _roleFilter == 'All' || u.role.toLowerCase() == _roleFilter.toLowerCase();
      final matchesStatus = _statusFilter == 'All' || u.status.toLowerCase() == _statusFilter.toLowerCase();
      return matchesSearch && matchesRole && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.kBg,
      appBar: const AgriAppBar(
        title: 'KYC Node Registry',
        subtitle: 'Security & Verification',
      ),
      body: Column(
        children: [
          // Filter Panel
          Container(
            color: AppColors.kSurface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Search bar
                TextField(
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by node name, ID, phone...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.kTextSecondary),
                    filled: true,
                    fillColor: AppColors.kBg,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Horizontal Filters
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildFilterChip('All', _roleFilter, (val) {
                        setState(() => _roleFilter = val);
                      }),
                      _buildFilterChip('Farmer', _roleFilter, (val) {
                        setState(() => _roleFilter = val);
                      }),
                      _buildFilterChip('Retailer', _roleFilter, (val) {
                        setState(() => _roleFilter = val);
                      }),
                      _buildFilterChip('Exporter', _roleFilter, (val) {
                        setState(() => _roleFilter = val);
                      }),
                      _buildFilterChip('Importer', _roleFilter, (val) {
                        setState(() => _roleFilter = val);
                      }),
                      const VerticalDivider(width: 16, thickness: 1, indent: 6, endIndent: 6),
                      _buildFilterChip('All Status', _statusFilter == 'All' ? 'All Status' : _statusFilter, (val) {
                        setState(() => _statusFilter = val == 'All Status' ? 'All' : val);
                      }, options: ['All Status', 'Verified', 'Pending', 'Suspended']),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // User registry list
          Expanded(
            child: filteredUsers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 48, color: AppColors.kTextMuted),
                        const SizedBox(height: 8),
                        Text(
                          'No registered nodes found',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredUsers.length,
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return _buildUserCard(user)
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

  Widget _buildFilterChip(String label, String currentSelected, Function(String) onSelected, {List<String>? options}) {
    final bool isSelected = currentSelected.toLowerCase() == label.toLowerCase();
    
    if (options != null) {
      return Container(
        margin: const EdgeInsets.only(right: 8),
        child: PopupMenuButton<String>(
          onSelected: onSelected,
          itemBuilder: (context) {
            return options.map((opt) {
              return PopupMenuItem<String>(
                value: opt,
                child: Text(opt, style: AppTextStyles.bodyMedium),
              );
            }).toList();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: currentSelected != 'All' ? AppColors.kAmberLight : AppColors.kBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: currentSelected != 'All' ? AppColors.kAmber : AppColors.kBorder,
              ),
            ),
            child: Row(
              children: [
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    color: currentSelected != 'All' ? AppColors.kAmber : AppColors.kTextSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_drop_down,
                  size: 16,
                  color: currentSelected != 'All' ? AppColors.kAmber : AppColors.kTextSecondary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => onSelected(label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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

  Widget _buildUserCard(AdminUser user) {
    final roleColor = AppColors.getPrimaryForRole(user.role);
    final roleBg = AppColors.getLightForRole(user.role);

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
            onTap: () => _showKYCDetailsBottomSheet(user),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Role badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: roleBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: AppTextStyles.label.copyWith(
                            color: roleColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      // Status Chip
                      StatusChip(status: user.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 14, color: AppColors.kTextSecondary),
                      const SizedBox(width: 4),
                      Text(
                        user.phone,
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary),
                      ),
                      const Spacer(),
                      Text(
                        'ID: ${user.id}',
                        style: AppTextStyles.label.copyWith(color: AppColors.kTextMuted),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Joined: ${user.joinedDate.day}/${user.joinedDate.month}/${user.joinedDate.year}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextMuted),
                      ),
                      Text(
                        '${user.ordersCount} Trades Completed',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.kTextSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (user.status == 'Pending') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              ref.read(adminProvider.notifier).suspendUser(user.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Suspended ${user.name}')),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.kRose,
                              side: const BorderSide(color: AppColors.kRose),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: const Text('Reject & Suspend'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              ref.read(adminProvider.notifier).verifyUser(user.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Verified ${user.name} successfully!')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.kGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            child: const Text('Approve KYC'),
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

  void _showKYCDetailsBottomSheet(AdminUser user) {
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
              // Pull Bar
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
                        user.name,
                        style: AppTextStyles.h2.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Registry Node ID: ${user.id}',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextMuted),
                      ),
                    ],
                  ),
                  StatusChip(status: user.status),
                ],
              ),
              const Divider(height: 32),

              Text(
                'Submitted KYC Dossier',
                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              _buildDossierItem(
                Icons.badge_outlined,
                'National ID Card (NID)',
                'nid_scan_bd_front_back.pdf',
                'VERIFIED HASH: SHA-256',
                AppColors.kGreen,
              ),
              _buildDossierItem(
                Icons.assignment_outlined,
                'Agricultural Trade License',
                'trade_license_2025_bd.pdf',
                user.status == 'Pending' ? 'PENDING VERIFICATION' : 'VERIFIED DOCUMENT',
                user.status == 'Pending' ? AppColors.kAmber : AppColors.kGreen,
              ),
              _buildDossierItem(
                Icons.account_balance_outlined,
                'Sonali Bank Accounts',
                'AC No. 1208-***-***-209',
                'ROUTING NO: 200260123',
                AppColors.kGreen,
              ),

              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: AgriButton(
                      label: 'Close Dossier',
                      onPressed: () => Navigator.pop(context),
                      backgroundColor: AppColors.kTextSecondary,
                    ),
                  ),
                  if (user.status == 'Pending') ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: AgriButton(
                        label: 'Approve Node',
                        onPressed: () {
                          ref.read(adminProvider.notifier).verifyUser(user.id);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Verified ${user.name} successfully!')),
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

  Widget _buildDossierItem(IconData icon, String title, String filename, String statusText, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.kBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.kBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.kTextSecondary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  filename,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.check_circle, color: statusColor, size: 16),
              const SizedBox(height: 2),
              Text(
                statusText,
                style: AppTextStyles.label.copyWith(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
