class OrderModel {
  final String id;
  final DateTime date;
  final String buyerName;
  final String buyerRole; // farmer, retailer, exporter, importer
  final String sellerName;
  final String sellerRole;
  final String productName;
  final double quantity;
  final String unit;
  final double totalPrice;
  final String status; // Pending, Confirmed, Packed, Delivered, Cancelled
  final String? portalType; // 'farmer_sale' | 'retailer_purchase' | 'retailer_sale' etc

  OrderModel({
    required this.id,
    required this.date,
    required this.buyerName,
    required this.buyerRole,
    required this.sellerName,
    required this.sellerRole,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.totalPrice,
    required this.status,
    this.portalType,
  });

  OrderModel copyWith({
    String? id,
    DateTime? date,
    String? buyerName,
    String? buyerRole,
    String? sellerName,
    String? sellerRole,
    String? productName,
    double? quantity,
    String? unit,
    double? totalPrice,
    String? status,
    String? portalType,
  }) {
    return OrderModel(
      id: id ?? this.id,
      date: date ?? this.date,
      buyerName: buyerName ?? this.buyerName,
      buyerRole: buyerRole ?? this.buyerRole,
      sellerName: sellerName ?? this.sellerName,
      sellerRole: sellerRole ?? this.sellerRole,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      portalType: portalType ?? this.portalType,
    );
  }
}
