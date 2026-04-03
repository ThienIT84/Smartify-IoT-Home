import '../../../services/mqtt_service.dart';
import '../../../core/constants/app_constants.dart';

/// Business logic for dashboard operations.
///
/// Manages MQTT connection and device control logic.
class DashboardProvider {
  DashboardProvider._();

  static final DashboardProvider instance = DashboardProvider._();

  final MqttService _mqttService = MqttService();

  MqttService get mqttService => _mqttService;

  /// Connect to MQTT broker.
  Future<void> connectMqtt() async {
    await _mqttService.connect(AppConstants.mqttBrokerAddress);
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
