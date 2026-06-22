class ExporterOrder {
  final String id;
  final String destination;
  final String destinationFlag;
  final String product;
  final String supplier;
  final double valueUSD;
  final String status; // 'Sourcing' | 'Packing' | 'Customs' | 'Shipping' | 'Delivered'
  
  // Document checklists
  final bool invoiceCompleted;
  final bool blCompleted; // Bill of Lading
  final bool cooCompleted; // Certificate of Origin
  final bool phytoCompleted; // Phytosanitary Certificate

  ExporterOrder({
    required this.id,
    required this.destination,
    required this.destinationFlag,
    required this.product,
    required this.supplier,
    required this.valueUSD,
    required this.status,
    required this.invoiceCompleted,
    required this.blCompleted,
    required this.cooCompleted,
    required this.phytoCompleted,
  });

  ExporterOrder copyWith({
    String? id,
    String? destination,
    String? destinationFlag,
    String? product,
    String? supplier,
    double? valueUSD,
    String? status,
    bool? invoiceCompleted,
    bool? blCompleted,
    bool? cooCompleted,
    bool? phytoCompleted,
  }) {
    return ExporterOrder(
      id: id ?? this.id,
      destination: destination ?? this.destination,
      destinationFlag: destinationFlag ?? this.destinationFlag,
      product: product ?? this.product,
      supplier: supplier ?? this.supplier,
      valueUSD: valueUSD ?? this.valueUSD,
      status: status ?? this.status,
      invoiceCompleted: invoiceCompleted ?? this.invoiceCompleted,
      blCompleted: blCompleted ?? this.blCompleted,
      cooCompleted: cooCompleted ?? this.cooCompleted,
      phytoCompleted: phytoCompleted ?? this.phytoCompleted,
    );
  }
}
