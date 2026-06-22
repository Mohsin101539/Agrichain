class RetailerStock {
  final String id;
  final String productName;
  final String sourceFarm;
  final double availableQty;
  final double reservedQty;
  final double totalQty;
  final DateTime expiryDate;
  final String status; // 'Good' | 'Low' | 'Critical'
  final double pricePerKg;

  RetailerStock({
    required this.id,
    required this.productName,
    required this.sourceFarm,
    required this.availableQty,
    required this.reservedQty,
    required this.totalQty,
    required this.expiryDate,
    required this.status,
    required this.pricePerKg,
  });

  RetailerStock copyWith({
    String? id,
    String? productName,
    String? sourceFarm,
    double? availableQty,
    double? reservedQty,
    double? totalQty,
    DateTime? expiryDate,
    String? status,
    double? pricePerKg,
  }) {
    return RetailerStock(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      sourceFarm: sourceFarm ?? this.sourceFarm,
      availableQty: availableQty ?? this.availableQty,
      reservedQty: reservedQty ?? this.reservedQty,
      totalQty: totalQty ?? this.totalQty,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      pricePerKg: pricePerKg ?? this.pricePerKg,
    );
  }
}
