class Dispute {
  final String id;
  final String type; // Quality, Delivery, Quantity
  final String status; // 'Open' | 'Under Review' | 'Resolved'
  final String buyerName;
  final String buyerRole;
  final String sellerName;
  final String sellerRole;
  final String product;
  final double value;
  final DateTime dateOpened;

  Dispute({
    required this.id,
    required this.type,
    required this.status,
    required this.buyerName,
    required this.buyerRole,
    required this.sellerName,
    required this.sellerRole,
    required this.product,
    required this.value,
    required this.dateOpened,
  });

  Dispute copyWith({
    String? id,
    String? type,
    String? status,
    String? buyerName,
    String? buyerRole,
    String? sellerName,
    String? sellerRole,
    String? product,
    double? value,
    DateTime? dateOpened,
  }) {
    return Dispute(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      buyerName: buyerName ?? this.buyerName,
      buyerRole: buyerRole ?? this.buyerRole,
      sellerName: sellerName ?? this.sellerName,
      sellerRole: sellerRole ?? this.sellerRole,
      product: product ?? this.product,
      value: value ?? this.value,
      dateOpened: dateOpened ?? this.dateOpened,
    );
  }
}
