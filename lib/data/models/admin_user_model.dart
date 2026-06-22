class AdminUser {
  final String id;
  final String name;
  final String role; // Farmer, Retailer, Exporter, Importer
  final String phone;
  final DateTime joinedDate;
  final int ordersCount;
  final String status; // 'Verified' | 'Pending' | 'Suspended'

  AdminUser({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.joinedDate,
    required this.ordersCount,
    required this.status,
  });

  AdminUser copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    DateTime? joinedDate,
    int? ordersCount,
    String? status,
  }) {
    return AdminUser(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      joinedDate: joinedDate ?? this.joinedDate,
      ordersCount: ordersCount ?? this.ordersCount,
      status: status ?? this.status,
    );
  }
}
