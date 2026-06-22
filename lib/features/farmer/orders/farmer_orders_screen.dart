import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/farmer_provider.dart';
import '../../../data/models/order_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/agri_app_bar.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/agri_card.dart';
import '../../../shared/animations/stagger_list.dart';

class FarmerOrdersScreen extends ConsumerWidget {
  const FarmerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(farmerProvider);
    final notifier = ref.read(farmerProvider.notifier);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.kBg,
        appBar: const AgriAppBar(
          title: 'Sales Orders',
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppColors.kGreen,
            indicatorColor: AppColors.kGreen,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Confirmed'),
              Tab(text: 'Packed'),
              Tab(text: 'Delivered'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOrderList(context, state.orders.where((o) => o.status == 'Pending').toList(), notifier),
            _buildOrderList(context, state.orders.where((o) => o.status == 'Confirmed').toList(), notifier),
            _buildOrderList(context, state.orders.where((o) => o.status == 'Packed').toList(), notifier),
            _buildOrderList(context, state.orders.where((o) => o.status == 'Delivered').toList(), notifier),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(BuildContext context, List<OrderModel> list, FarmerNotifier notifier) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          'No orders in this category.',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.kTextSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final order = list[index];

        return StaggerList(
          index: index,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: AgriCard(
              onTap: () => _showOrderDetailBottomSheet(context, order, notifier),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.id,
                        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        Formatters.formatDate(order.date),
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Buyer: ${order.buyerName}',
                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.kBlueLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          order.buyerRole.toUpperCase(),
                          style: AppTextStyles.uppercaseBadge.copyWith(color: AppColors.kBlue, fontSize: 8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${order.productName} • ${order.quantity} ${order.unit}',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.kTextSecondary),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Formatters.formatBDT(order.totalPrice),
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.kGreen,
                        ),
                      ),
                      StatusChip(status: order.status),
                    ],
                  ),
                  if (order.status == 'Pending' || order.status == 'Confirmed' || order.status == 'Packed') ...[
                    const SizedBox(height: 12),
                    const Divider(color: AppColors.kBorder, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (order.status == 'Pending') ...[
                          OutlinedButton(
                            onPressed: () => notifier.rejectOrder(order.id),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.kRose),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text('Reject', style: TextStyle(color: AppColors.kRose)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => notifier.acceptOrder(order.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.kGreen,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Accept', style: TextStyle(color: Colors.white)),
                          ),
                        ] else ...[
                          ElevatedButton(
                            onPressed: () => notifier.advanceOrderStatus(order.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.kGreen,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text(
                              order.status == 'Confirmed' ? 'Mark Packed' : 'Mark Delivered',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showOrderDetailBottomSheet(BuildContext context, OrderModel order, FarmerNotifier notifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.kSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.kBorder, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Order Details', style: AppTextStyles.h2),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Order ID: ${order.id}', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                  StatusChip(status: order.status),
                ],
              ),
              const SizedBox(height: 16),
              Text('Timeline', style: AppTextStyles.subtitle.copyWith(fontSize: 14)),
              const SizedBox(height: 12),
              _buildTimelineStepper(order.status),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.kGreen),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Close', style: TextStyle(color: AppColors.kGreen)),
                    ),
                  ),
                  if (order.status != 'Delivered' && order.status != 'Cancelled') ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (order.status == 'Pending') {
                            notifier.acceptOrder(order.id);
                          } else {
                            notifier.advanceOrderStatus(order.id);
                          }
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.kGreen,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          order.status == 'Pending'
                              ? 'Accept Order'
                              : order.status == 'Confirmed'
                                  ? 'Mark Packed'
                                  : 'Mark Delivered',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ]
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineStepper(String activeStatus) {
    final steps = ['Confirmed', 'Packed', 'Delivered'];
    int activeIndex = -1;
    if (activeStatus == 'Confirmed') activeIndex = 0;
    if (activeStatus == 'Packed') activeIndex = 1;
    if (activeStatus == 'Delivered') activeIndex = 2;

    return Column(
      children: List.generate(steps.length, (index) {
        final bool isPassed = index <= activeIndex;
        final bool isCurrent = index == activeIndex;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isPassed ? AppColors.kGreen : Colors.white,
                    border: Border.all(
                      color: isPassed ? Colors.transparent : AppColors.kBorder,
                      width: 2,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: isPassed
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
                if (index < steps.length - 1)
                  Container(
                    width: 2,
                    height: 24,
                    color: index < activeIndex ? AppColors.kGreen : AppColors.kBorder,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 2.0),
              child: Text(
                steps[index],
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  color: isPassed ? AppColors.kTextPrimary : AppColors.kTextMuted,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
