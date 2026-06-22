import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/portal_model.dart';
import '../../shared/widgets/agri_card.dart';
import '../../shared/animations/stagger_list.dart';

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final portals = PortalModel.allPortals;

    return Scaffold(
      backgroundColor: AppColors.kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              // Wordmark & Title
              Row(
                children: [
                  const Icon(Icons.agriculture, color: AppColors.kGreen, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    AppConstants.appName,
                    style: AppTextStyles.h2.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.kTextPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Select Your Portal',
                style: AppTextStyles.h1.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose your role in Bangladesh\'s supply chain',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.kTextSecondary,
                ),
              ),
              const SizedBox(height: 28),

              // Vertical list of 5 role cards
              Expanded(
                child: ListView.builder(
                  itemCount: portals.length,
                  itemBuilder: (context, index) {
                    final portal = portals[index];

                    return StaggerList(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: AgriCard(
                          height: 88,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            context.go(portal.dashboardRoute);
                          },
                          child: Row(
                            children: [
                              // Left Emoji Container
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.getLightForRole(portal.title),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  portal.emoji,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Center Title & Description
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      portal.title,
                                      style: AppTextStyles.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.kTextPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      portal.description,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        fontSize: 12,
                                        color: AppColors.kTextSecondary,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              // Right Arrow Icon
                              Icon(
                                Icons.chevron_right,
                                color: portal.color,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom subtle footer
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    AppConstants.copyright,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.kTextMuted,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
