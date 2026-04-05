import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import 'package:esp_provisioning_ble/src/protos/generated/session.pb.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BleTransport — Implements ProvTransport using flutter_blue_plus.
//
// esp_provisioning_ble 1.0.0 only ships the abstract ProvTransport class;
// the concrete BLE transport must be supplied by the app.  Each ESP32
// provisioning characteristic lives under a single GATT service whose UUID
// starts with "021a9004".  Endpoints ("prov-session", "prov-scan", etc.) are
// mapped to characteristic indices within that service.
// ─────────────────────────────────────────────────────────────────────────────

class BleTransport implements ProvTransport {
  final BluetoothDevice _device;
  List<BluetoothCharacteristic> _characteristics = [];
  bool _connected = false;

  /// Endpoint-name → characteristic-UUID suffix mapping.
  /// These match the default ESP-IDF protocomm BLE transport.
  static const _endpointMap = <String, String>{
    'prov-session': '0002',
    'prov-scan':    '0003',
    'prov-config':  '0004',
    'proto-ver':    '0001',
    'custom-data':  '0005',
  };

  /// Mapping endpoint names to the custom strings used by the firmware
  static const _firmwareEndpointNameMap = <String, String>{
    'custom-data': 'broker-uri',
  };

  BleTransport(this._device);

  @override
  Future<bool> connect() async {
    try {
      await _device.connect(autoConnect: false);
      final services = await _device.discoverServices();

      // Find the provisioning service (UUID prefix 021a9004)
      for (final svc in services) {
        if (svc.uuid.toString().toLowerCase().startsWith('021a9004')) {
          _characteristics = svc.characteristics;
          break;
        }
      }

      // Fallback: if the standard prefix is not found, try to use the first
      // service that has ≥ 3 characteristics (heuristic for custom UUIDs).
      if (_characteristics.isEmpty) {
        for (final svc in services) {
          if (svc.characteristics.length >= 3) {
            _characteristics = svc.characteristics;
            break;
          }
        }
      }

      _connected = _characteristics.isNotEmpty;
      return _connected;
    } catch (e) {
      debugPrint('BleTransport.connect error: $e');
      _connected = false;
      return false;
    }
  }

  @override
  Future<bool> checkConnect() async => _connected;

  @override
  Future<bool> disconnect() async {
    try {
      await _device.disconnect();
    } catch (_) {}
    _connected = false;
    return true;
  }

  @override
  Future<Uint8List> sendReceive(String epName, Uint8List data) async {
    final suffix = _endpointMap[epName];
    BluetoothCharacteristic? target;

    if (suffix != null) {
      target = _characteristics.cast<BluetoothCharacteristic?>().firstWhere(
        (c) => c!.uuid.toString().toLowerCase().endsWith(suffix),
        orElse: () => null,
      );
    }

    // Fallback: match by endpoint index order if UUID suffix didn't match
    target ??= _characteristicByIndex(epName);

    if (target == null) {
      throw Exception('BleTransport: characteristic not found for "$epName"');
    }

    // Write request
    await target.write(data, withoutResponse: false);

    // Read response
    final response = await target.read();
    return Uint8List.fromList(response);
  }

  /// Fallback mapping: endpoint name → list index
  BluetoothCharacteristic? _characteristicByIndex(String epName) {
    const order = ['proto-ver', 'prov-session', 'prov-scan', 'prov-config', 'custom-data'];
    final idx = order.indexOf(epName);
    if (idx >= 0 && idx < _characteristics.length) {
      return _characteristics[idx];
    }
    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────

/// Custom Security0 implementation since the package 1.0.0 is missing it.
/// Security 0 means no encryption/PoP.
class Security0 implements ProvSecurity {
  @override
  Future<Uint8List> decrypt(Uint8List data) async => data;

  @override
  Future<Uint8List> encrypt(Uint8List data) async => data;

  @override
  Future<SessionData?> securitySession(SessionData responseData) async => null;
}

enum ProvisioningStatus {
  idle,
  searching,
  connecting,
  establishingSession,
  sendingConfig,
  applyingConfig,
  verifying,
  success,
  failure
}

class BleProvisioningService extends ChangeNotifier {
  ProvisioningStatus _status = ProvisioningStatus.idle;
  String? _errorMessage;
  List<ScanResult> _scanResults = [];
  
  ProvisioningStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<ScanResult> get scanResults => _scanResults;

  final String servicePrefix = "PROV_THIEN";
  final String popCode = "123456";

  /// Scans for BLE devices with the prefix "PROV_THIEN"
  Future<void> startScan() async {
    _status = ProvisioningStatus.searching;
    _errorMessage = null;
    _scanResults = [];
    notifyListeners();

    try {
      // Start scanning
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
      
      final subscription = FlutterBluePlus.scanResults.listen((results) {
        _scanResults = results.where((r) {
          final name = r.device.platformName.isNotEmpty ? r.device.platformName : r.advertisementData.localName;
          return name.startsWith(servicePrefix);
        }).toList();
        notifyListeners();
      });

      await Future.delayed(const Duration(seconds: 10));
      await FlutterBluePlus.stopScan();
      subscription.cancel();
      
      if (_status == ProvisioningStatus.searching) {
        _status = ProvisioningStatus.idle;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      _status = ProvisioningStatus.failure;
      notifyListeners();
    }
  }

  /// Full provisioning flow for a selected device
  Future<void> provisionDevice({
    required BluetoothDevice device,
    required String ssid,
    required String password,
    String? brokerUri,
    String? pop,
  }) async {
    _status = ProvisioningStatus.connecting;
    _errorMessage = null;
    notifyListeners();

    EspProv? prov;

    try {
      // 1. Ensure clean state - disconnect if already connected to clear stale sessions
      try {
        await device.disconnect();
        // Short pause to let ESP32 reset its BLE state machine
        await Future.delayed(const Duration(milliseconds: 500));
      } catch (_) {}

      // 2. Create transport and connect
      final transport = BleTransport(device);
      final didConnect = await transport.connect();
      if (!didConnect) {
        throw Exception("Failed to connect to BLE device");
      }

      // 3. Initialize ESP Provisioner with dynamic PoP
      final finalPop = pop ?? popCode;
      debugPrint('BleProvisioningService: Starting session with PoP: $finalPop');

      prov = EspProv(
        transport: transport,
        security: Security0(),
      );

      // 4. Establish Session
      _status = ProvisioningStatus.establishingSession;
      notifyListeners();
      
      final sessionStatus = await prov.establishSession();
      if (sessionStatus != EstablishSessionStatus.connected) {
        throw Exception("Failed to establish secure session: $sessionStatus. Check PoP code.");
      }

      // 4. Send Custom Broker URI (Optional but used in your firmware)
      if (brokerUri != null) {
        _status = ProvisioningStatus.sendingConfig;
        notifyListeners();
        // Use sendReceiveCustomData — the v1.0.0 API
        await prov.sendReceiveCustomData(
          Uint8List.fromList(utf8.encode(brokerUri)),
        );
      }

      // 5. Send Wi-Fi Config
      _status = ProvisioningStatus.sendingConfig;
      notifyListeners();
      await prov.sendWifiConfig(ssid: ssid, password: password);

      // 6. Apply Config
      _status = ProvisioningStatus.applyingConfig;
      notifyListeners();
      await prov.applyWifiConfig();

      // 7. Verify Status
      _status = ProvisioningStatus.verifying;
      notifyListeners();
      
      // Wait for device to connect to Wi-Fi
      bool connected = false;
      for (int i = 0; i < 5; i++) {
        await Future.delayed(const Duration(seconds: 3));
        final wifiStatus = await prov.getStatus();
        if (wifiStatus.state == WifiConnectionState.Connected) {
          connected = true;
          break;
        }
      }

      if (connected) {
        _status = ProvisioningStatus.success;
      } else {
        throw Exception("Device applied config but failed to connect (Check credentials)");
      }

    } catch (e) {
      _errorMessage = e.toString();
      _status = ProvisioningStatus.failure;
    } finally {
      // Dispose the provisioner (disconnects transport)
      try { await prov?.dispose(); } catch (_) {}
      notifyListeners();
    }
  }

  void reset() {
    _status = ProvisioningStatus.idle;
    _errorMessage = null;
    _scanResults = [];
    notifyListeners();
  }
}
