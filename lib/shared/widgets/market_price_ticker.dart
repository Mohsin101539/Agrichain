import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/models/market_price_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class MarketPriceTicker extends StatefulWidget {
  final List<MarketPrice> prices;

  const MarketPriceTicker({super.key, required this.prices});

  @override
  State<MarketPriceTicker> createState() => _MarketPriceTickerState();
}

class _MarketPriceTickerState extends State<MarketPriceTicker> {
  late final ScrollController _scrollController;
  Timer? _timer;
  double _scrollSpeed = 0.5;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    // Stagger start to ensure layout is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() {
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted || !_scrollController.hasClients) return;

      final double maxScroll = _scrollController.position.maxScrollExtent;
      final double currentScroll = _scrollController.offset;

      if (currentScroll >= maxScroll) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(currentScroll + _scrollSpeed);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Multiply the list to simulate infinity
    final duplicatedPrices = [
      ...widget.prices,
      ...widget.prices,
      ...widget.prices,
      ...widget.prices,
      ...widget.prices,
    ];

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.kGreenLight.withOpacity(0.5),
        border: const Border.symmetric(
          horizontal: BorderSide(color: AppColors.kBorder, width: 1),
        ),
      ),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(), // Scroll managed by timer
        itemCount: duplicatedPrices.length,
        itemBuilder: (context, index) {
          final item = duplicatedPrices[index];
          final bool isUp = item.trend == 'up';
          final bool isDown = item.trend == 'down';

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Row(
              children: [
                Text(
                  item.cropName,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.kTextPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '৳${item.price.toStringAsFixed(0)}/${item.unit}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.kGreen,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  isUp
                      ? Icons.arrow_upward
                      : isDown
                          ? Icons.arrow_downward
                          : Icons.trending_flat,
                  color: isUp
                      ? AppColors.kGreen
                      : isDown
                          ? AppColors.kRose
                          : AppColors.kTextSecondary,
                  size: 14,
                ),
                if (item.demandStatus == 'High Demand') ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.kRoseLight,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'HIGH DEMAND',
                      style: AppTextStyles.uppercaseBadge.copyWith(
                        color: AppColors.kRose,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
