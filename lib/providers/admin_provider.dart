import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/admin_user_model.dart';
import '../data/models/dispute_model.dart';
import '../data/mock/mock_data.dart';

class AdminState {
  final List<AdminUser> users;
  final List<Dispute> disputes;
  final double totalGMV; // BDT
  final double platformCommission; // 5% of GMV

  AdminState({
    required this.users,
    required this.disputes,
    required this.totalGMV,
    required this.platformCommission,
  });

  AdminState copyWith({
    List<AdminUser>? users,
    List<Dispute>? disputes,
    double? totalGMV,
    double? platformCommission,
  }) {
    return AdminState(
      users: users ?? this.users,
      disputes: disputes ?? this.disputes,
      totalGMV: totalGMV ?? this.totalGMV,
      platformCommission: platformCommission ?? this.platformCommission,
    );
  }

  int get totalUsersCount => users.length;
  int get farmersCount => users.where((u) => u.role.toLowerCase() == 'farmer').length;
  int get pendingKYCCount => users.where((u) => u.status == 'Pending').length;
  int get openDisputesCount => disputes.where((d) => d.status == 'Open').length;
}

class AdminNotifier extends StateNotifier<AdminState> {
  AdminNotifier()
      : super(AdminState(
          users: MockData.adminUsers,
          disputes: MockData.disputes,
          totalGMV: 24000000, // ৳2.4 Crore
          platformCommission: 1240000, // ৳12.4 Lakh
        ));

  void verifyUser(String id) {
    state = state.copyWith(
      users: state.users.map((u) {
        if (u.id == id) {
          return u.copyWith(status: 'Verified');
        }
        return u;
      }).toList(),
    );
  }

  void suspendUser(String id) {
    state = state.copyWith(
      users: state.users.map((u) {
        if (u.id == id) {
          return u.copyWith(status: 'Suspended');
        }
        return u;
      }).toList(),
    );
  }

  void resolveDispute(String id, String outcome) {
    state = state.copyWith(
      disputes: state.disputes.map((d) {
        if (d.id == id) {
          return d.copyWith(status: 'Resolved');
        }
        return d;
      }).toList(),
    );
  }
}

final adminProvider = StateNotifierProvider<AdminNotifier, AdminState>((ref) {
  return AdminNotifier();
});
