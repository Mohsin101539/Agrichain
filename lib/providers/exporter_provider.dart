import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/exporter_order_model.dart';
import '../data/models/order_model.dart';
import '../data/mock/mock_data.dart';

class ExporterState {
  final List<ExporterOrder> shipments;
  final List<OrderModel> procurements;
  final double exchangeRateUSD; // 1 USD in BDT
  final double exchangeRateEUR;
  final double exchangeRateGBP;

  ExporterState({
    required this.shipments,
    required this.procurements,
    required this.exchangeRateUSD,
    required this.exchangeRateEUR,
    required this.exchangeRateGBP,
  });

  ExporterState copyWith({
    List<ExporterOrder>? shipments,
    List<OrderModel>? procurements,
    double? exchangeRateUSD,
    double? exchangeRateEUR,
    double? exchangeRateGBP,
  }) {
    return ExporterState(
      shipments: shipments ?? this.shipments,
      procurements: procurements ?? this.procurements,
      exchangeRateUSD: exchangeRateUSD ?? this.exchangeRateUSD,
      exchangeRateEUR: exchangeRateEUR ?? this.exchangeRateEUR,
      exchangeRateGBP: exchangeRateGBP ?? this.exchangeRateGBP,
    );
  }

  // Financial calculations
  double get totalProcurementCost => procurements.fold(0.0, (sum, o) => sum + o.totalPrice);
  
  double get totalRevenueUSD => shipments
      .where((s) => s.status == 'Delivered' || s.status == 'Shipping')
      .fold(0.0, (sum, s) => sum + s.valueUSD);

  double get totalRevenueBDT => totalRevenueUSD * exchangeRateUSD;

  // Let's assume logistics cost is 15% of revenue, and incentive is 10%
  double get totalFreightCostBDT => totalRevenueBDT * 0.15;
  double get exportIncentiveBDT => totalRevenueBDT * 0.10;
  
  double get netProfitBDT => totalRevenueBDT - totalProcurementCost - totalFreightCostBDT + exportIncentiveBDT;
}

class ExporterNotifier extends StateNotifier<ExporterState> {
  ExporterNotifier()
      : super(ExporterState(
          shipments: MockData.exporterOrders,
          procurements: MockData.orders.where((o) => o.buyerRole == 'exporter').toList(),
          exchangeRateUSD: 118.5,
          exchangeRateEUR: 128.2,
          exchangeRateGBP: 151.4,
        ));

  void toggleDocument(String id, String docType) {
    state = state.copyWith(
      shipments: state.shipments.map((s) {
        if (s.id == id) {
          switch (docType) {
            case 'invoice':
              return s.copyWith(invoiceCompleted: !s.invoiceCompleted);
            case 'bl':
              return s.copyWith(blCompleted: !s.blCompleted);
            case 'coo':
              return s.copyWith(cooCompleted: !s.cooCompleted);
            case 'phyto':
              return s.copyWith(phytoCompleted: !s.phytoCompleted);
          }
        }
        return s;
      }).toList(),
    );
  }

  void advanceShipment(String id) {
    state = state.copyWith(
      shipments: state.shipments.map((s) {
        if (s.id == id) {
          String nextStatus = s.status;
          if (s.status == 'Sourcing') {
            nextStatus = 'Packing';
          } else if (s.status == 'Packing') {
            nextStatus = 'Customs';
          } else if (s.status == 'Customs') {
            nextStatus = 'Shipping';
          } else if (s.status == 'Shipping') {
            nextStatus = 'Delivered';
          }
          return s.copyWith(status: nextStatus);
        }
        return s;
      }).toList(),
    );
  }

  void addProcurement(OrderModel order) {
    state = state.copyWith(
      procurements: [order, ...state.procurements],
    );
  }

  void addShipment(ExporterOrder shipment) {
    state = state.copyWith(
      shipments: [shipment, ...state.shipments],
    );
  }
}

final exporterProvider = StateNotifierProvider<ExporterNotifier, ExporterState>((ref) {
  return ExporterNotifier();
});
