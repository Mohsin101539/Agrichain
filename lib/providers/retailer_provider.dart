import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/retailer_stock_model.dart';
import '../data/models/order_model.dart';
import '../data/mock/mock_data.dart';

class RetailerRFQ {
  final String id;
  final String productName;
  final double quantity;
  final String unit;
  final double budget;
  final DateTime deliveryDate;

  RetailerRFQ({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.budget,
    required this.deliveryDate,
  });
}

class RetailerState {
  final List<RetailerStock> inventory;
  final List<OrderModel> purchaseOrders;
  final List<OrderModel> salesOrders;
  final List<RetailerRFQ> rfqs;

  RetailerState({
    required this.inventory,
    required this.purchaseOrders,
    required this.salesOrders,
    required this.rfqs,
  });

  RetailerState copyWith({
    List<RetailerStock>? inventory,
    List<OrderModel>? purchaseOrders,
    List<OrderModel>? salesOrders,
    List<RetailerRFQ>? rfqs,
  }) {
    return RetailerState(
      inventory: inventory ?? this.inventory,
      purchaseOrders: purchaseOrders ?? this.purchaseOrders,
      salesOrders: salesOrders ?? this.salesOrders,
      rfqs: rfqs ?? this.rfqs,
    );
  }

  double get totalStockValue => inventory.fold(0.0, (sum, item) => sum + (item.totalQty * item.pricePerKg));
  int get activeSuppliersCount => purchaseOrders.map((o) => o.sellerName).toSet().length;
  double get totalSalesRevenue => salesOrders.where((o) => o.status == 'Delivered').fold(0.0, (sum, o) => sum + o.totalPrice);
}

class RetailerNotifier extends StateNotifier<RetailerState> {
  RetailerNotifier()
      : super(RetailerState(
          inventory: MockData.retailerStock,
          purchaseOrders: MockData.orders.where((o) => o.buyerRole == 'retailer').toList(),
          salesOrders: MockData.orders.where((o) => o.sellerRole == 'retailer').toList(),
          rfqs: [
            RetailerRFQ(
              id: 'RFQ-701',
              productName: 'Fresh Tomato',
              quantity: 2.5,
              unit: 'tons',
              budget: 100000,
              deliveryDate: DateTime.now().add(const Duration(days: 7)),
            ),
          ],
        ));

  void adjustStock(String id, double newAvailable, double newTotal) {
    state = state.copyWith(
      inventory: state.inventory.map((item) {
        if (item.id == id) {
          String newStatus = 'Good';
          if (newAvailable <= 20) {
            newStatus = 'Critical';
          } else if (newAvailable <= 100) {
            newStatus = 'Low';
          }
          return item.copyWith(
            availableQty: newAvailable,
            totalQty: newTotal,
            status: newStatus,
          );
        }
        return item;
      }).toList(),
    );
  }

  void addRFQ(RetailerRFQ rfq) {
    state = state.copyWith(rfqs: [rfq, ...state.rfqs]);
  }

  void buyFromFarmer(OrderModel order) {
    state = state.copyWith(
      purchaseOrders: [order, ...state.purchaseOrders],
    );
  }

  void receiveExporterOrder(OrderModel order) {
    state = state.copyWith(
      salesOrders: [order, ...state.salesOrders],
    );
  }

  void updateSalesOrderStatus(String id, String newStatus) {
    state = state.copyWith(
      salesOrders: state.salesOrders.map((o) {
        if (o.id == id) {
          return o.copyWith(status: newStatus);
        }
        return o;
      }).toList(),
    );
  }
}

final retailerProvider = StateNotifierProvider<RetailerNotifier, RetailerState>((ref) {
  return RetailerNotifier();
});
