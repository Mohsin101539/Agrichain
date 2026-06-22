import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/connect_profile_model.dart';
import '../data/mock/mock_connect_data.dart';

class ConnectState {
  final List<ConnectProfile> retailers;
  final List<ConnectProfile> exporters;
  final List<ConnectProfile> importers;

  ConnectState({
    required this.retailers,
    required this.exporters,
    required this.importers,
  });

  ConnectState copyWith({
    List<ConnectProfile>? retailers,
    List<ConnectProfile>? exporters,
    List<ConnectProfile>? importers,
  }) {
    return ConnectState(
      retailers: retailers ?? this.retailers,
      exporters: exporters ?? this.exporters,
      importers: importers ?? this.importers,
    );
  }
}

class ConnectNotifier extends StateNotifier<ConnectState> {
  ConnectNotifier()
      : super(ConnectState(
          retailers: MockConnectData.retailerProfiles,
          exporters: MockConnectData.exporterProfiles,
          importers: MockConnectData.importerProfiles,
        ));

  void sendRequest(String id, String role) {
    if (role == 'retailer') {
      state = state.copyWith(
        retailers: state.retailers.map((profile) {
          if (profile.id == id) {
            return profile.copyWith(requestSent: true);
          }
          return profile;
        }).toList(),
      );
    } else if (role == 'exporter') {
      state = state.copyWith(
        exporters: state.exporters.map((profile) {
          if (profile.id == id) {
            return profile.copyWith(requestSent: true);
          }
          return profile;
        }).toList(),
      );
    } else if (role == 'importer') {
      state = state.copyWith(
        importers: state.importers.map((profile) {
          if (profile.id == id) {
            return profile.copyWith(requestSent: true);
          }
          return profile;
        }).toList(),
      );
    }
  }
}

final connectProvider = StateNotifierProvider<ConnectNotifier, ConnectState>((ref) {
  return ConnectNotifier();
});
