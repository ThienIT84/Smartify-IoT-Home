import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../services/mqtt_service.dart';
import '../../services/ble_provisioning_service.dart';
import '../../services/mdns_service.dart';

enum ScanState { idle, scanning, done }

class DeviceSetupProvider extends ChangeNotifier {
  final MqttService mqttService;
  final BleProvisioningService bleService;
  final MdnsService mdnsService;

  ScanState scanState = ScanState.idle;
  Set<String> discoveredTopics = {};
  String? error;
  String? discoveredIp;
  bool isDiscoveringIp = false;

  DeviceSetupProvider({
    required this.mqttService,
    required this.bleService,
    required this.mdnsService,
  });

  /// Starts a 10-second MQTT wildcard scan for nearby devices already on network.
  Future<void> startMqttScan() async {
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

  /// Starts both BLE and MQTT scans to find new and already-online devices.
  Future<void> startFullScan() async {
    error = null;
    notifyListeners();
    
    // Run both in parallel
    await Future.wait([
      startBleScan(),
      startMqttScan(),
    ]);
  }

  /// Starts a BLE scan for devices in provisioning mode (PROV_THIEN).
  Future<void> startBleScan() async {
    error = null;
    await bleService.startScan();
    if (bleService.status == ProvisioningStatus.failure) {
      error = bleService.errorMessage;
    }
    notifyListeners();
  }

  /// Completes provisioning and then discovers the device on the local network.
  Future<void> provisionDevice({
    required BluetoothDevice device,
    required String ssid,
    required String password,
    String? brokerUri,
    String? pop,
  }) async {
    discoveredIp = null;
    isDiscoveringIp = false;
    error = null;

    // 1. BLE Provisioning
    await bleService.provisionDevice(
      device: device,
      ssid: ssid,
      password: password,
      brokerUri: brokerUri,
      pop: pop,
    );
    
    if (bleService.status == ProvisioningStatus.failure) {
      error = bleService.errorMessage;
      notifyListeners();
      return;
    }

    // 2. SUCCESS: Now try to find the device on the local network (mDNS)
    if (bleService.status == ProvisioningStatus.success) {
      isDiscoveringIp = true;
      notifyListeners();

      // Retry mechanism: Try to resolve hostname up to 3 times with an interval
      // The ESP32 hostname is set to "esp32-pzem" in relay_pzem_wifi_main.c
      int retries = 3;
      while (retries > 0) {
        debugPrint('DeviceSetupProvider: Resolving mDNS (Attempts left: $retries)...');
        final ip = await mdnsService.resolveHostname('esp32-pzem');
        
        if (ip != null) {
          discoveredIp = ip;
          debugPrint('DeviceSetupProvider: Successfully discovered device IP: $ip');
          break;
        }

        retries--;
        if (retries > 0) {
          // Wait 2 seconds before retrying to give ESP32 time to initialize
          await Future.delayed(const Duration(seconds: 2));
        }
      }

      if (discoveredIp == null) {
        debugPrint('DeviceSetupProvider: mDNS discovery failed after all retries.');
        // We don't mark as error because provisioning was success, 
        // just IP wasn't found immediately.
      }
      
      isDiscoveringIp = false;
      notifyListeners();
    }
  }

  void reset() {
    scanState = ScanState.idle;
    discoveredTopics = {};
    error = null;
    discoveredIp = null;
    isDiscoveringIp = false;
    bleService.reset();
    notifyListeners();
  }

  /// Parses "home/room/device" → display name like "Living Room · Relay"
  static String topicToDisplayName(String topic) {
    if (topic.startsWith('esp32c3/')) {
      final parts = topic.split('/');
      return 'Smartify · ${_capitalize(parts[1])}';
    }
    
    final parts = topic.split('/');
    if (parts.length < 3) return topic;
    final room = parts[1].replaceAll('_', ' ');
    final device = parts[2].replaceAll('_', ' ');
    return '${_capitalize(room)} · ${_capitalize(device)}';
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
