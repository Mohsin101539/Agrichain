
class FarmerProduct {
  final String id;
  final String name;
  final String category;
  final double price; // per unit
  final String unit; // kg, maund, ton
  final String grade; // A, B, C
  final String status; // Active, Sold Out
  final double quantity;
  final DateTime harvestDate;
  final String imageUrl;

  FarmerProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    required this.grade,
    required this.status,
    required this.quantity,
    required this.harvestDate,
    required this.imageUrl,
  });

  FarmerProduct copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    String? unit,
    String? grade,
    String? status,
    double? quantity,
    DateTime? harvestDate,
    String? imageUrl,
  }) {
    return FarmerProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      grade: grade ?? this.grade,
      status: status ?? this.status,
      quantity: quantity ?? this.quantity,
      harvestDate: harvestDate ?? this.harvestDate,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
