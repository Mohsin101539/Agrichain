class MarketPrice {
  final String cropName;
  final double price; // per unit
  final String unit; // kg, maund, ton
  final String trend; // 'up' | 'down' | 'stable'
  final String demandStatus; // 'High Demand' | 'Stable' | 'Low'
  final List<double> sparklineData;

  MarketPrice({
    required this.cropName,
    required this.price,
    required this.unit,
    required this.trend,
    required this.demandStatus,
    required this.sparklineData,
  });
}
