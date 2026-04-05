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

  /// Connect to MQTT broker using mDNS discovery with 5 retries and final static IP fallback.
  Future<void> connectMqtt({MdnsService? mdnsService}) async {
    String? resolvedIp;
    if (mdnsService != null) {
      debugPrint('DashboardProvider: Initial mDNS discovery for ${AppConstants.mqttBrokerHostname}...');
      resolvedIp = await mdnsService.resolveHostname(AppConstants.mqttBrokerHostname);
    }

    String initialTarget = resolvedIp ?? AppConstants.mqttBrokerAddress;
    const int maxRetries = 3; // Reduced for speed
    
    debugPrint('DashboardProvider: Starting fast connection sequence to $initialTarget...');

    for (int i = 1; i <= maxRetries; i++) {
      debugPrint('DashboardProvider: MQTT Connection attempt $i/$maxRetries...');
      await _mqttService.connect(initialTarget);
      
      if (_mqttService.isConnected.value) {
        debugPrint('DashboardProvider: MQTT Connected successfully on attempt $i!');
        return;
      }
      
      if (i < maxRetries) {
        debugPrint('DashboardProvider: Attempt $i failed. Retrying in 1 second...');
        await Future.delayed(const Duration(seconds: 1));
        
        // Quick mDNS check on each retry
        if (mdnsService != null) {
          final retryIp = await mdnsService.resolveHostname(AppConstants.mqttBrokerHostname);
          if (retryIp != null) initialTarget = retryIp;
        }
      }
    }

    // Final Fallback Strategy
    debugPrint('DashboardProvider: Fallback to STATIC IP: ${AppConstants.mqttBrokerStaticIp}');
    await _mqttService.connect(AppConstants.mqttBrokerStaticIp).timeout(
      const Duration(seconds: 5),
      onTimeout: () => null,
    );
    
    if (_mqttService.isConnected.value) {
      debugPrint('DashboardProvider: MQTT Connected via Static IP Fallback.');
    } else {
      debugPrint('DashboardProvider: CRITICAL - All connection strategies failed.');
    }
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
