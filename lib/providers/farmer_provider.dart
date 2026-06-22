import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/farmer_product_model.dart';
import '../data/models/order_model.dart';
import '../data/mock/mock_data.dart';

class FarmerState {
  final List<FarmerProduct> products;
  final List<OrderModel> orders;

  FarmerState({
    required this.products,
    required this.orders,
  });

  FarmerState copyWith({
    List<FarmerProduct>? products,
    List<OrderModel>? orders,
  }) {
    return FarmerState(
      products: products ?? this.products,
      orders: orders ?? this.orders,
    );
  }

  double get totalEarned => orders
      .where((o) => o.status == 'Delivered')
      .fold(0.0, (sum, o) => sum + o.totalPrice);

  double get pendingEarned => orders
      .where((o) => o.status == 'Confirmed' || o.status == 'Pending' || o.status == 'Packed')
      .fold(0.0, (sum, o) => sum + o.totalPrice);

  double get thisMonthEarned => orders
      .where((o) =>
          o.status == 'Delivered' &&
          o.date.month == DateTime.now().month &&
          o.date.year == DateTime.now().year)
      .fold(0.0, (sum, o) => sum + o.totalPrice);
}

class FarmerNotifier extends StateNotifier<FarmerState> {
  FarmerNotifier()
      : super(FarmerState(
          products: MockData.farmerProducts,
          orders: MockData.orders.where((o) => o.sellerRole == 'farmer').toList(),
        ));

  void addProduct(FarmerProduct product) {
    state = state.copyWith(products: [product, ...state.products]);
  }

  void addOrder(OrderModel order) {
    state = state.copyWith(orders: [order, ...state.orders]);
  }

  void updateProduct(FarmerProduct updated) {
    state = state.copyWith(
      products: state.products.map((p) => p.id == updated.id ? updated : p).toList(),
    );
  }

  void deleteProduct(String id) {
    state = state.copyWith(
      products: state.products.where((p) => p.id != id).toList(),
    );
  }

  void acceptOrder(String id) {
    state = state.copyWith(
      orders: state.orders.map((o) {
        if (o.id == id) {
          return o.copyWith(status: 'Confirmed');
        }
        return o;
      }).toList(),
    );
  }

  void rejectOrder(String id) {
    state = state.copyWith(
      orders: state.orders.map((o) {
        if (o.id == id) {
          return o.copyWith(status: 'Cancelled');
        }
        return o;
      }).toList(),
    );
  }

  void advanceOrderStatus(String id) {
    state = state.copyWith(
      orders: state.orders.map((o) {
        if (o.id == id) {
          String nextStatus = o.status;
          if (o.status == 'Confirmed') {
            nextStatus = 'Packed';
          } else if (o.status == 'Packed') {
            nextStatus = 'Delivered';
          }
          return o.copyWith(status: nextStatus);
        }
        return o;
      }).toList(),
    );
  }
}

final farmerProvider = StateNotifierProvider<FarmerNotifier, FarmerState>((ref) {
  return FarmerNotifier();
});
