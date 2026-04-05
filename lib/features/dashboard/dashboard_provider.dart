import '../../../services/mqtt_service.dart';
import '../../../services/mdns_service.dart';
import '../../../core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

/// Business logic for dashboard operations.
///
/// Manages MQTT connection and device control logic.
class DashboardProvider {
  DashboardProvider._();

  static final DashboardProvider instance = DashboardProvider._();

  final MqttService _mqttService = MqttService();

  MqttService get mqttService => _mqttService;

  /// Connect to MQTT broker using mDNS discovery with fallback.
  Future<void> connectMqtt({MdnsService? mdnsService}) async {
    String server = AppConstants.mqttBrokerAddress;

    if (mdnsService != null) {
      debugPrint('DashboardProvider: Attempting mDNS discovery for ${AppConstants.mqttBrokerHostname}...');
      final resolvedIp = await mdnsService.resolveHostname(AppConstants.mqttBrokerHostname);
      if (resolvedIp != null) {
        debugPrint('DashboardProvider: mDNS Discovery success -> $resolvedIp');
        server = resolvedIp;
      } else {
        debugPrint('DashboardProvider: mDNS Discovery failed, using fallback: $server');
      }
    }

    await _mqttService.connect(server);
  }

  /// Toggle relay state.
  void toggleRelay(bool newState) {
    _mqttService.toggleRelay(newState);
  }

  /// Disconnect from MQTT broker.
  void disconnect() {
    _mqttService.client.disconnect();
  }
}
