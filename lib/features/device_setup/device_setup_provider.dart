import 'package:flutter/material.dart';
import '../../services/mqtt_service.dart';

enum ScanState { idle, scanning, done }

class DeviceSetupProvider extends ChangeNotifier {
  final MqttService mqttService;

  ScanState scanState = ScanState.idle;
  Set<String> discoveredTopics = {};
  String? error;

  DeviceSetupProvider({required this.mqttService});

  /// Starts a 10-second MQTT wildcard scan for nearby devices.
  Future<void> startScan() async {
    if (!mqttService.isConnected.value) {
      error = 'MQTT not connected. Please connect first.';
      notifyListeners();
      return;
    }

    error = null;
    scanState = ScanState.scanning;
    discoveredTopics = {};
    notifyListeners();

    final results = await mqttService.discoverDevices(
      duration: const Duration(seconds: 10),
    );

    discoveredTopics = results;
    scanState = ScanState.done;
    notifyListeners();
  }

  void reset() {
    scanState = ScanState.idle;
    discoveredTopics = {};
    error = null;
    notifyListeners();
  }

  /// Parses "home/room/device" → display name like "Living Room · Relay"
  static String topicToDisplayName(String topic) {
    final parts = topic.split('/');
    if (parts.length < 3) return topic;
    final room = parts[1].replaceAll('_', ' ');
    final device = parts[2].replaceAll('_', ' ');
    return '${_capitalize(room)} · ${_capitalize(device)}';
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
