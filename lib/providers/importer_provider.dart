import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/order_model.dart';
import '../data/mock/mock_data.dart';

class ImporterRFQ {
  final String id;
  final String productName;
  final String exporterName;
  final double quantity;
  final String unit;
  final String incoterm; // FOB, CIF
  final double targetPriceUSD;
  final String deliveryPort;
  final DateTime requestedDate;

  ImporterRFQ({
    required this.id,
    required this.productName,
    required this.exporterName,
    required this.quantity,
    required this.unit,
    required this.incoterm,
    required this.targetPriceUSD,
    required this.deliveryPort,
    required this.requestedDate,
  });
}

class ImporterState {
  final List<OrderModel> orders;
  final List<ImporterRFQ> rfqs;

  ImporterState({
    required this.orders,
    required this.rfqs,
  });

  ImporterState copyWith({
    List<OrderModel>? orders,
    List<ImporterRFQ>? rfqs,
  }) {
    return ImporterState(
      orders: orders ?? this.orders,
      rfqs: rfqs ?? this.rfqs,
    );
  }

  double get totalSpentUSD => orders
      .where((o) => o.status == 'Delivered')
      .fold(0.0, (sum, o) => sum + (o.totalPrice / 118.5)); // Convert BDT to USD approximately
}

class ImporterNotifier extends StateNotifier<ImporterState> {
  ImporterNotifier()
      : super(ImporterState(
          orders: MockData.orders.where((o) => o.buyerRole == 'importer').toList(),
          rfqs: [
            ImporterRFQ(
              id: 'IRQ-501',
              productName: 'Chinigura Rice (Premium)',
              exporterName: 'BD Export Ltd',
              quantity: 10,
              unit: 'tons',
              incoterm: 'CIF',
              targetPriceUSD: 12000,
              deliveryPort: 'Port of London',
              requestedDate: DateTime.now().subtract(const Duration(days: 3)),
            ),
          ],
        ));

  void submitRFQ(ImporterRFQ rfq) {
    state = state.copyWith(rfqs: [rfq, ...state.rfqs]);
  }

  void placeImporterOrder(OrderModel order) {
    state = state.copyWith(orders: [order, ...state.orders]);
  }

  void updateOrderStatus(String id, String newStatus) {
    state = state.copyWith(
      orders: state.orders.map((o) {
        if (o.id == id) {
          return o.copyWith(status: newStatus);
        }
        return o;
      }).toList(),
    );
  }
}

final importerProvider = StateNotifierProvider<ImporterNotifier, ImporterState>((ref) {
  return ImporterNotifier();
});
