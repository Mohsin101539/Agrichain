class ConnectProfile {
  final int rank;
  final String id;
  final String name;
  final String city;
  final String? country;
  final String? countryFlag;
  final double rating;
  final int totalOrders;
  final bool isVerified;
  final List<String> products;
  final String avgOrderValue;
  final String? currency;
  final List<String>? exportDestinations;
  final String role; // 'retailer' | 'exporter' | 'importer'
  final bool requestSent;

  ConnectProfile({
    required this.rank,
    required this.id,
    required this.name,
    required this.city,
    this.country,
    this.countryFlag,
    required this.rating,
    required this.totalOrders,
    required this.isVerified,
    required this.products,
    required this.avgOrderValue,
    this.currency,
    this.exportDestinations,
    required this.role,
    this.requestSent = false,
  });

  ConnectProfile copyWith({
    int? rank,
    String? id,
    String? name,
    String? city,
    String? country,
    String? countryFlag,
    double? rating,
    int? totalOrders,
    bool? isVerified,
    List<String>? products,
    String? avgOrderValue,
    String? currency,
    List<String>? exportDestinations,
    String? role,
    bool? requestSent,
  }) {
    return ConnectProfile(
      rank: rank ?? this.rank,
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      country: country ?? this.country,
      countryFlag: countryFlag ?? this.countryFlag,
      rating: rating ?? this.rating,
      totalOrders: totalOrders ?? this.totalOrders,
      isVerified: isVerified ?? this.isVerified,
      products: products ?? this.products,
      avgOrderValue: avgOrderValue ?? this.avgOrderValue,
      currency: currency ?? this.currency,
      exportDestinations: exportDestinations ?? this.exportDestinations,
      role: role ?? this.role,
      requestSent: requestSent ?? this.requestSent,
    );
  }
}
