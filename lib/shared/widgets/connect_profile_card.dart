import 'package:flutter/material.dart';
import '../../data/models/connect_profile_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'agri_card.dart';

class ConnectProfileCard extends StatelessWidget {
  final ConnectProfile profile;
  final Color roleColor;
  final String ctaLabel;
  final VoidCallback onRequest;
  final VoidCallback onViewProfile;

  const ConnectProfileCard({
    super.key,
    required this.profile,
    required this.roleColor,
    required this.ctaLabel,
    required this.onRequest,
    required this.onViewProfile,
  });

  Color _getRankColor() {
    switch (profile.rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return roleColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Top Picks get a subtle gradient background
    final bool isTopPick = profile.rank <= 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isTopPick
            ? LinearGradient(
                colors: [
                  AppColors.kSurface,
                  roleColor.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
      ),
      child: AgriCard(
        accentColor: isTopPick ? _getRankColor() : null,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rank Badge
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _getRankColor(),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '#${profile.rank}',
                    style: AppTextStyles.uppercaseBadge.copyWith(
                      color: profile.rank <= 3 ? Colors.black : Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Business Avatar
                CircleAvatar(
                  radius: 20,
                  backgroundColor: roleColor,
                  child: Text(
                    profile.name.substring(0, 2).toUpperCase(),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Center Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              profile.name,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (profile.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              color: AppColors.kBlue,
                              size: 16,
                            ),
                          ],
                          if (profile.countryFlag != null) ...[
                            const SizedBox(width: 4),
                            Text(
                              profile.countryFlag!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: AppColors.kTextSecondary,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            profile.country != null
                                ? '${profile.city}, ${profile.country}'
                                : profile.city,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.role == 'importer'
                            ? 'Looking for: ${profile.products.join(", ")}'
                            : profile.role == 'exporter'
                                ? 'Destinations: ${profile.exportDestinations?.join(", ") ?? "Global"}'
                                : 'Sourcing: ${profile.products.join(", ")}',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          color: AppColors.kTextSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Right Column Stats
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 14,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          profile.rating.toString(),
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.totalOrders} trades',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.avgOrderValue,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: roleColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.kBorder, height: 1),
            const SizedBox(height: 12),

            // Actions Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onViewProfile,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: roleColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'View Profile',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: roleColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: profile.requestSent ? null : onRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: profile.requestSent ? AppColors.kGreen : roleColor,
                      disabledBackgroundColor: AppColors.kGreenLight,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      profile.requestSent ? 'Request Sent ✓' : ctaLabel,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: profile.requestSent ? AppColors.kGreen : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
