import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/smart_bulb_painter.dart';
import '../device_setup_provider.dart';
import '../../../services/ble_provisioning_service.dart';

/// ──────────────────────────────────────────────────────────────────────────────
/// AddDeviceScreen — unified multi-step flow:
///   Tab 1 (Nearby Devices):
///     1. scanning       → empty radar (0–10 s)
///     2. devicesFound   → radar + device images around it (10–15 s)
///   Tab 2 (Add Manual):
///     3. manualGrid     → device categories + grid of devices
///     4. singleDevice   → single device preview + "Connect" button
///     5. connecting     → progress ring around device (3 s animation)
///     6. connected      → success check + two bottom buttons
/// ──────────────────────────────────────────────────────────────────────────────

enum _FlowStep {
  scanning,
  devicesFound,
  manualGrid,
  singleDevice,
  wifiProvision,
  connecting,
  connected,
  failure,
}

/// Device model for the manual grid
class _DeviceInfo {
  final String name;
  final String imagePath;
  final String category;
  final BluetoothDevice? bleDevice;
  final String? mqttTopic;
  final bool isAlreadyOnline;

  const _DeviceInfo({
    required this.name,
    required this.imagePath,
    required this.category,
    this.bleDevice,
    this.mqttTopic,
    this.isAlreadyOnline = false,
  });
}

class _ScannedProvisionPayload {
  final String raw;
  final String deviceId;
  final String model;
  final String displayName;
  final String topicPrefix;
  final String? ssidHint;
  final String? pop;

  const _ScannedProvisionPayload({
    required this.raw,
    required this.deviceId,
    required this.model,
    required this.displayName,
    required this.topicPrefix,
    this.ssidHint,
    this.pop,
  });

  factory _ScannedProvisionPayload.fromRaw(String rawValue) {
    final raw = rawValue.trim();
    final parsed = <String, String>{};

    if (raw.startsWith('{') && raw.endsWith('}')) {
      try {
        final json = jsonDecode(raw);
        if (json is Map) {
          for (final entry in json.entries) {
            parsed[entry.key.toString().toLowerCase()] =
                entry.value?.toString() ?? '';
          }
        }
      } catch (_) {
        // Fallback to next parser.
      }
    }

    if (parsed.isEmpty) {
      final uri = Uri.tryParse(raw);
      if (uri != null && uri.queryParameters.isNotEmpty) {
        for (final entry in uri.queryParameters.entries) {
          parsed[entry.key.toLowerCase()] = entry.value;
        }
      }
    }

    if (parsed.isEmpty) {
      final pairs = raw.split(RegExp(r'[;|]'));
      for (final pair in pairs) {
        final index = pair.indexOf('=');
        if (index <= 0 || index >= pair.length - 1) continue;
        final key = pair.substring(0, index).trim().toLowerCase();
        final value = pair.substring(index + 1).trim();
        if (key.isNotEmpty && value.isNotEmpty) {
          parsed[key] = value;
        }
      }
    }

    final fallbackId = _fallbackDeviceId(raw);
    final model = _pick(parsed, const ['model', 'chip', 'type'], 'ESP32-C3');
    final deviceId = _pick(parsed, const [
      'deviceid',
      'id',
      'uid',
      'mac',
    ], fallbackId);
    final shortId = deviceId.length > 6
        ? deviceId.substring(deviceId.length - 6)
        : deviceId;
    final displayName = _pick(parsed, const [
      'name',
      'devicename',
      'device_name',
    ], '$model-$shortId');
    final topicPrefix = _pick(parsed, const [
      'topic',
      'topicprefix',
      'topic_prefix',
    ], 'devices/${deviceId.toLowerCase()}');
    final ssidHint = _pick(parsed, const ['ssid', 'wifissid', 'wifi_ssid'], '');
    final pop = _pick(parsed, const ['pop', 'pin', 'pass', 'password'], '');

    return _ScannedProvisionPayload(
      raw: raw,
      deviceId: deviceId,
      model: model,
      displayName: displayName,
      topicPrefix: topicPrefix,
      ssidHint: ssidHint.isEmpty ? null : ssidHint,
      pop: pop.isEmpty ? null : pop,
    );
  }

  static String _pick(
    Map<String, String> map,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return fallback;
  }

  static String _fallbackDeviceId(String raw) {
    final code = raw.codeUnits.fold<int>(
      0,
      (acc, item) => (acc + item) % 999999,
    );
    return 'ESP${code.toString().padLeft(6, '0')}';
  }
}

class AddDeviceScreen extends StatefulWidget {
  final bool openScannerOnStart;

  const AddDeviceScreen({super.key, this.openScannerOnStart = false});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen>
    with TickerProviderStateMixin {
  static const _savedSsidsKey = 'device_setup_recent_ssids';

  _FlowStep _step = _FlowStep.scanning;

  /// 0 = Nearby Devices, 1 = Add Manual
  int _tabIndex = 0;

  /// Selected category in manual grid
  int _selectedCategory = 0;

  /// Selected device name for connection flow
  String _selectedDeviceName = '';
  String _selectedDeviceImage = '';
  String _connectingLabel = 'Connecting...';
  String _connectingDetail = 'Please keep your device close to your phone.';
  bool _connectingFromProvision = false;
  
  BluetoothDevice? _selectedBleDevice;

  _ScannedProvisionPayload? _scannedPayload;

  final TextEditingController _ssidCtrl = TextEditingController();
  final TextEditingController _wifiPasswordCtrl = TextEditingController();
  bool _obscureWifiPassword = true;
  bool _rememberNetwork = true;
  List<String> _recentSsids = const [];
  bool _scannerOpening = false;

  late final AnimationController _progressCtrl;
  late final AnimationController _pulseCtrl;

  static const _categories = ['Popular', 'Lightning', 'All'];

  static const _allDevices = <_DeviceInfo>[
    _DeviceInfo(
      name: 'Smart Lamp (PZEM)',
      imagePath: 'assets/images/smart_lamp_white.png',
      category: 'Popular',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _startInitialScan();
    _loadSavedSsids();

    if (widget.openScannerOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _openScanner();
        }
      });
    }
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _pulseCtrl.dispose();
    _ssidCtrl.dispose();
    _wifiPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _startInitialScan() async {
    final setupProvider = context.read<DeviceSetupProvider>();
    await setupProvider.startFullScan();
    if (mounted && _step == _FlowStep.scanning) {
      setState(() => _step = _FlowStep.devicesFound);
    }
  }

  Future<void> _loadSavedSsids() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_savedSsidsKey) ?? <String>[];
    if (!mounted) return;
    setState(() => _recentSsids = list);
  }

  Future<void> _saveSsid(String ssid) async {
    if (!_rememberNetwork) return;
    final normalized = ssid.trim();
    if (normalized.isEmpty) return;

    final deduped = <String>[
      normalized,
      ..._recentSsids.where((s) => s != normalized),
    ];
    final bounded = deduped.take(5).toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedSsidsKey, bounded);

    if (!mounted) return;
    setState(() => _recentSsids = bounded);
  }

  void _switchTab(int index) {
    setState(() {
      _tabIndex = index;
      if (index == 0) {
        if (_step == _FlowStep.manualGrid || _step == _FlowStep.singleDevice) {
          _step = _FlowStep.scanning;
          if (!_pulseCtrl.isAnimating) _pulseCtrl.repeat();
          _startInitialScan();
        }
      } else {
        _step = _FlowStep.manualGrid;
      }
    });
  }

  void _selectDevice(_DeviceInfo device) {
    setState(() {
      _selectedDeviceName = device.name;
      _selectedDeviceImage = device.imagePath;
      _selectedBleDevice = device.bleDevice;
      
      if (device.isAlreadyOnline) {
        // Device is already on network, go straight to success animation
        _startConnect();
      } else {
        // Needs Wi-Fi setup
        _step = device.bleDevice != null ? _FlowStep.wifiProvision : _FlowStep.singleDevice;
      }
    });
  }

  Future<void> _startConnect() async {
    _connectingFromProvision = false;
    _connectingLabel = 'Connecting...';
    _connectingDetail = 'Pairing with $_selectedDeviceName.';
    setState(() => _step = _FlowStep.connecting);
    _progressCtrl.forward(from: 0);
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) setState(() => _step = _FlowStep.connected);
  }

  Future<void> _openScanner() async {
    if (_scannerOpening) return;
    _scannerOpening = true;

    final rawValue = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _QrCameraScanScreen()),
    );

    _scannerOpening = false;
    if (!mounted || rawValue == null || rawValue.trim().isEmpty) return;

    final payload = _ScannedProvisionPayload.fromRaw(rawValue);
    final image = _imageForDeviceModel(payload.model);

    setState(() {
      _tabIndex = 0;
      _scannedPayload = payload;
      _selectedDeviceName = payload.displayName;
      _selectedDeviceImage = image;
      _step = _FlowStep.wifiProvision;
      if (payload.ssidHint != null && payload.ssidHint!.trim().isNotEmpty) {
        _ssidCtrl.text = payload.ssidHint!.trim();
      }
    });
  }

  Future<void> _startWifiProvisioning() async {
    final ssid = _ssidCtrl.text.trim();
    final password = _wifiPasswordCtrl.text.trim();

    if (ssid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your Wi-Fi SSID.')),
      );
      return;
    }

    final setupProvider = context.read<DeviceSetupProvider>();
    final bleService = context.read<BleProvisioningService>();
    
    // Find device if it was from scan
    BluetoothDevice? deviceToProvision = _selectedBleDevice;
    if (deviceToProvision == null) {
      final results = bleService.scanResults;
      if (results.isNotEmpty) {
        // 1. Try to find match based on deviceId from QR
        if (_scannedPayload != null) {
          final targetId = _scannedPayload!.deviceId.toLowerCase();
          for (final r in results) {
            final devId = r.device.remoteId.str.toLowerCase();
            final localName = r.advertisementData.localName.toLowerCase();
            if (devId.contains(targetId) || localName.contains(targetId)) {
              deviceToProvision = r.device;
              break;
            }
          }
        }
        
        // 2. Fallback: If still null, just pick the first "PROV_" device
        if (deviceToProvision == null) {
          try {
            deviceToProvision = results.firstWhere(
              (r) => r.advertisementData.localName.startsWith('PROV_')
            ).device;
          } catch (_) {
            // Last resort: just pick the first available if uniquely identifying isn't possible
            deviceToProvision = results.first.device;
          }
        }
      }
    }

    if (deviceToProvision == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No BLE device selected for provisioning.')),
      );
       return;
    }

    _connectingFromProvision = true;
    setState(() {
      _connectingLabel = 'Configuring Device...';
      _connectingDetail = 'Sending Wi-Fi credentials to $_selectedDeviceName.';
      _step = _FlowStep.connecting;
    });
    _progressCtrl.repeat();

    await setupProvider.provisionDevice(
      device: deviceToProvision!,
      ssid: ssid,
      password: password,
      pop: _scannedPayload?.pop,
      brokerUri: _scannedPayload?.topicPrefix != null
          ? _scannedPayload!.topicPrefix
          : null,
    );

    if (!mounted) return;

    if (bleService.status == ProvisioningStatus.success) {
      await _saveSsid(ssid);
      
      // Wait for IP Discovery
      int timeout = 0;
      while (setupProvider.isDiscoveringIp && timeout < 20) {
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 500));
        timeout++;
      }
      
      if (mounted) setState(() => _step = _FlowStep.connected);
    } else {
      if (mounted) setState(() => _step = _FlowStep.failure);
    }
  }

  String _imageForDeviceModel(String model) {
    // We only care about the Smart Lamp / PZEM device in this project.
    return 'assets/images/smart_lamp_white.png';
  }

  /// Whether to show the AppBar (hidden on connected screen)
  bool get _showAppBar => _step != _FlowStep.connected && _step != _FlowStep.failure;

  /// Whether AppBar uses three-dot menu (for single device / connecting views)
  bool get _useMenu =>
      _step == _FlowStep.singleDevice || _step == _FlowStep.connecting;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _showAppBar
          ? AppBar(
              elevation: 0,
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              leading: GestureDetector(
                onTap: () {
                  if (_step == _FlowStep.singleDevice) {
                    setState(() => _step = _FlowStep.manualGrid);
                    return;
                  }
                  if (_step == _FlowStep.wifiProvision) {
                    setState(() => _step = _FlowStep.devicesFound);
                    return;
                  }
                  if (_step == _FlowStep.connecting) {
                    _progressCtrl.stop();
                    setState(
                      () => _step = _connectingFromProvision
                          ? _FlowStep.wifiProvision
                          : _FlowStep.manualGrid,
                    );
                    return;
                  }
                  Navigator.of(context).pop();
                },
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              ),
              title: const Text('Add Device', style: AppTextStyles.heading3),
              centerTitle: true,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.md),
                  child: _useMenu
                      ? const Icon(
                          Icons.more_vert,
                          color: AppColors.textPrimary,
                          size: AppDimensions.iconMedium,
                        )
                      : IconButton(
                          tooltip: 'Scan QR',
                          splashRadius: 20,
                          onPressed: _openScanner,
                          icon: const Icon(
                            Icons.qr_code_scanner_rounded,
                            color: AppColors.textPrimary,
                            size: 24,
                          ),
                        ),
                ),
              ],
            )
          : null,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final setupProvider = context.watch<DeviceSetupProvider>();
    final bleResults = context.watch<BleProvisioningService>().scanResults;
    final mqttTopics = setupProvider.discoveredTopics;

    // 1. Map BLE results (Needs provisioning)
    final nearbyDevices = bleResults.map((r) => _DeviceInfo(
      name: r.advertisementData.localName.isEmpty ? 'Smart Lamp (Provision)' : r.advertisementData.localName,
      imagePath: 'assets/images/smart_lamp_white.png',
      category: 'Nearby',
      bleDevice: r.device,
    )).toList();

    // 2. Map MQTT results (Already on network)
    for (final topic in mqttTopics) {
      final name = DeviceSetupProvider.topicToDisplayName(topic);
      nearbyDevices.add(_DeviceInfo(
        name: name,
        imagePath: 'assets/images/smart_lamp_white.png',
        category: 'Online',
        mqttTopic: topic,
        isAlreadyOnline: true,
      ));
    }

    switch (_step) {
      case _FlowStep.scanning:
        return _ScanningView(
          key: const ValueKey('scanning'),
          pulseCtrl: _pulseCtrl,
          showDevices: false,
          tabIndex: _tabIndex,
          onTabChanged: _switchTab,
          onScanQr: _openScanner,
          discoveredDevices: nearbyDevices,
          onDeviceTap: _selectDevice,
        );
      case _FlowStep.devicesFound:
        return _ScanningView(
          key: const ValueKey('devicesFound'),
          pulseCtrl: _pulseCtrl,
          showDevices: nearbyDevices.isNotEmpty,
          tabIndex: _tabIndex,
          onTabChanged: _switchTab,
          onScanQr: _openScanner,
          discoveredDevices: nearbyDevices,
          onDeviceTap: _selectDevice,
        );
      case _FlowStep.manualGrid:
        return _ManualGridView(
          key: const ValueKey('manualGrid'),
          tabIndex: _tabIndex,
          onTabChanged: _switchTab,
          categories: _categories,
          allDevices: _allDevices,
          selectedCategory: _selectedCategory,
          onCategoryChanged: (i) => setState(() => _selectedCategory = i),
          onDeviceTap: _selectDevice,
        );
      case _FlowStep.singleDevice:
        return _SingleDeviceView(
          key: const ValueKey('singleDevice'),
          deviceName: _selectedDeviceName,
          deviceImage: _selectedDeviceImage,
          onConnect: _startConnect,
        );
      case _FlowStep.wifiProvision:
        return _WifiProvisionView(
          key: const ValueKey('wifiProvision'),
          payload: _scannedPayload,
          ssidController: _ssidCtrl,
          passwordController: _wifiPasswordCtrl,
          obscurePassword: _obscureWifiPassword,
          rememberNetwork: _rememberNetwork,
          recentSsids: _recentSsids,
          onToggleObscurePassword: () {
            setState(() => _obscureWifiPassword = !_obscureWifiPassword);
          },
          onRememberChanged: (v) => setState(() => _rememberNetwork = v),
          onSsidChipTap: (ssid) => setState(() => _ssidCtrl.text = ssid),
          onRescanQr: _openScanner,
          onSubmit: _startWifiProvisioning,
        );
      case _FlowStep.connecting:
        return _ConnectingView(
          key: const ValueKey('connecting'),
          deviceName: _selectedDeviceName,
          deviceImage: _selectedDeviceImage,
          progressCtrl: _progressCtrl,
          statusLabel:
              context.read<DeviceSetupProvider>().isDiscoveringIp
                  ? 'Discovering on network...'
                  : _connectingLabel,
          statusDetail:
              context.read<DeviceSetupProvider>().isDiscoveringIp
                  ? 'Searching for $_selectedDeviceName on your local network.'
                  : _connectingDetail,
        );
      case _FlowStep.connected:
        return _ConnectedView(
          key: const ValueKey('connected'),
          deviceName: _selectedDeviceName,
          deviceImage: _selectedDeviceImage,
          ipAddress: context.read<DeviceSetupProvider>().discoveredIp,
          onGoHome: () => Navigator.of(context).popUntil((r) => r.isFirst),
          onControl: () => Navigator.of(context).popUntil((r) => r.isFirst),
        );
      case _FlowStep.failure:
        return _FailureView(
          onRetry: _startWifiProvisioning,
          onScanQr: _openScanner,
          errorMessage: context.read<DeviceSetupProvider>().error ?? 'Provisioning failed.',
        );
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

/// Pill-style tab header with interactive Nearby / Add Manual toggle
class _TabHeader extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const _TabHeader({required this.selectedIndex, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        0,
      ),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F3F8),
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        ),
        child: Row(
          children: [
            _TabItem(
              label: 'Nearby Devices',
              isSelected: selectedIndex == 0,
              onTap: () => onTabChanged(0),
            ),
            _TabItem(
              label: 'Add Manual',
              isSelected: selectedIndex == 1,
              onTap: () => onTabChanged(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Wifi + Bluetooth hint pill
class _ConnectionHintPill extends StatelessWidget {
  const _ConnectionHintPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FB),
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HintIcon(icon: Icons.wifi),
          const SizedBox(width: 6),
          _HintIcon(icon: Icons.bluetooth),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'Turn on your Wifi & Bluetooth to connect',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _HintIcon extends StatelessWidget {
  final IconData icon;
  const _HintIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 14, color: Colors.white),
    );
  }
}

/// Footer "Can't find..." + "Learn more"
class _FooterHelp extends StatelessWidget {
  final String question;
  const _FooterHelp({this.question = "Can't find your devices?"});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          question,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () {},
          child: Text(
            'Learn more',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Device image from asset
class _DeviceImage extends StatelessWidget {
  final String imagePath;
  final double size;
  const _DeviceImage({required this.imagePath, this.size = 220});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Image.asset(
          imagePath,
          fit: BoxFit.contain,
          errorBuilder: (_, error, stackTrace) => Icon(
            Icons.devices_other,
            size: size * 0.5,
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 1 & 2: SCANNING / DEVICES FOUND (radar view)
// ═══════════════════════════════════════════════════════════════════════════════

class _ScanningView extends StatelessWidget {
  final AnimationController pulseCtrl;
  final bool showDevices;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onScanQr;
  final List<_DeviceInfo> discoveredDevices;
  final ValueChanged<_DeviceInfo> onDeviceTap;

  const _ScanningView({
    super.key,
    required this.pulseCtrl,
    required this.showDevices,
    required this.tabIndex,
    required this.onTabChanged,
    required this.onScanQr,
    required this.discoveredDevices,
    required this.onDeviceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TabHeader(selectedIndex: tabIndex, onTabChanged: onTabChanged),
        const SizedBox(height: AppSpacing.lg),

        // Title
        Text(
          discoveredDevices.isEmpty 
              ? 'Looking for nearby devices...' 
              : '${discoveredDevices.length} devices found nearby',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading2.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 14),
        const _ConnectionHintPill(),
        const SizedBox(height: AppSpacing.md),

        // Radar area
        Expanded(
          child: _RadarArea(
            showDevices: showDevices, 
            pulseCtrl: pulseCtrl,
            discoveredDevices: discoveredDevices,
            onDeviceTap: onDeviceTap,
          ),
        ),

        // Connect to All button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            0,
            AppSpacing.screenPadding,
            AppSpacing.md,
          ),
          child: SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: onScanQr,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Scan QR to Add Device',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),

        const _FooterHelp(),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

/// Radar rings + optional device icons + center avatar
class _RadarArea extends StatelessWidget {
  final bool showDevices;
  final AnimationController pulseCtrl;
  final List<_DeviceInfo> discoveredDevices;
  final ValueChanged<_DeviceInfo> onDeviceTap;

  const _RadarArea({
    required this.showDevices, 
    required this.pulseCtrl,
    required this.discoveredDevices,
    required this.onDeviceTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final radarSize = side * 0.92;

        return Center(
          child: SizedBox(
            width: radarSize,
            height: radarSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Radar rings
                CustomPaint(
                  size: Size.square(radarSize),
                  painter: _RadarRingsPainter(),
                ),

                // Pulse animation
                AnimatedBuilder(
                  animation: pulseCtrl,
                  builder: (_, child) {
                    final pv = pulseCtrl.value;
                    final opacity = (1.0 - pv) * 0.25;
                    final r = radarSize * 0.16 + (radarSize * 0.30 * pv);
                    return Container(
                      width: r * 2,
                      height: r * 2,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withAlpha(
                          (opacity * 255).toInt(),
                        ),
                      ),
                    );
                  },
                ),

                // Device images around radar
                if (showDevices) ..._buildDeviceNodes(radarSize),

                // Center avatar
                _CenterAvatar(size: radarSize * 0.28),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildDeviceNodes(double radarSize) {
    // Distribute devices around the circle
    final count = discoveredDevices.length;
    if (count == 0) return [];

    return discoveredDevices.asMap().entries.map((entry) {
      final index = entry.key;
      final device = entry.value;
      
      // Calculate angle for positioning
      final angle = (index * 2 * math.pi / count) - (math.pi / 2);
      final radius = 0.35; // How far from center
      
      final alignment = Alignment(
        math.cos(angle) * radius * 2, 
        math.sin(angle) * radius * 2,
      );

      return Align(
        alignment: alignment,
        child: GestureDetector(
          onTap: () => onDeviceTap(device),
          child: Container(
            padding: EdgeInsets.all(radarSize * 0.025),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: device.isAlreadyOnline 
                ? Border.all(color: Colors.green, width: 2)
                : null,
              boxShadow: [
                BoxShadow(
                  color: device.isAlreadyOnline 
                    ? Colors.green.withAlpha(30)
                    : Colors.black.withAlpha(15),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              children: [
                SizedBox(
                  width: radarSize * 0.14,
                  height: radarSize * 0.14,
                  child: ClipOval(
                    child: Image.asset(
                      device.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, error, stackTrace) => Icon(
                        Icons.bluetooth_audio_rounded,
                        size: radarSize * 0.10,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                if (device.isAlreadyOnline)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }
}

class _DeviceNodeData {
  final Alignment alignment;
  final String imagePath;
  const _DeviceNodeData({required this.alignment, required this.imagePath});
}

/// Center user avatar
class _CenterAvatar extends StatelessWidget {
  final double size;
  const _CenterAvatar({this.size = 90});

  @override
  Widget build(BuildContext context) {
    const imageUrl =
        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=320&q=80';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5E7EB), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stackTrace) => Container(
            color: const Color(0xFFF1F3F8),
            alignment: Alignment.center,
            child: Icon(
              Icons.person_outline,
              color: AppColors.textSecondary,
              size: size * 0.45,
            ),
          ),
        ),
      ),
    );
  }
}

/// 3 concentric rings
class _RadarRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2 - 8;
    final radii = [maxR * 0.35, maxR * 0.62, maxR * 0.90];

    for (int i = 0; i < radii.length; i++) {
      canvas.drawCircle(
        center,
        radii[i],
        Paint()
          ..color = AppColors.primary.withAlpha(i == 0 ? 90 : 50)
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 0 ? 1.8 : 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 3: MANUAL GRID (Add Manual tab — Image 1)
// ═══════════════════════════════════════════════════════════════════════════════

class _ManualGridView extends StatelessWidget {
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final List<String> categories;
  final List<_DeviceInfo> allDevices;
  final int selectedCategory;
  final ValueChanged<int> onCategoryChanged;
  final ValueChanged<_DeviceInfo> onDeviceTap;

  const _ManualGridView({
    super.key,
    required this.tabIndex,
    required this.onTabChanged,
    required this.categories,
    required this.allDevices,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onDeviceTap,
  });

  @override
  Widget build(BuildContext context) {
    final filteredDevices = allDevices
        .where((d) => d.category == categories[selectedCategory])
        .toList();

    return Column(
      children: [
        _TabHeader(selectedIndex: tabIndex, onTabChanged: onTabChanged),
        const SizedBox(height: AppSpacing.md),

        // Category chips row
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            itemCount: categories.length,
            separatorBuilder: (_, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final isSelected = index == selectedCategory;
              return GestureDetector(
                onTap: () => onCategoryChanged(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    categories[index],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Device grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.82,
            ),
            itemCount: filteredDevices.length,
            itemBuilder: (context, index) {
              final device = filteredDevices[index];
              return _DeviceCard(
                device: device,
                onTap: () => onDeviceTap(device),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Individual device card in the grid
class _DeviceCard extends StatelessWidget {
  final _DeviceInfo device;
  final VoidCallback onTap;

  const _DeviceCard({required this.device, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: ClipOval(
                  child: Image.asset(
                    device.imagePath,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, error, stackTrace) => Icon(
                      Icons.devices_other,
                      size: 60,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            device.name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 4: SINGLE DEVICE PREVIEW (Image 2 — smart lamp connect screen)
// ═══════════════════════════════════════════════════════════════════════════════

class _SingleDeviceView extends StatelessWidget {
  final String deviceName;
  final String deviceImage;
  final VoidCallback onConnect;

  const _SingleDeviceView({
    super.key,
    required this.deviceName,
    required this.deviceImage,
    required this.onConnect,
  });

  /// Check if this is the Smart Lamp device to show yellow illustration
  bool get _isSmartLamp => deviceName.toLowerCase().contains('lamp');

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),

        // Title
        Text(
          'Connect to device',
          style: AppTextStyles.heading2.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 12),
        const _ConnectionHintPill(),
        const SizedBox(height: 20),

        // Instruction text
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            _isSmartLamp
                ? 'Turn on the light and confirm whether the light blinks rapidly.'
                : 'Make sure your device is powered on and ready to connect.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Device name badge with check
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              deviceName,
              style: AppTextStyles.label.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        // Device image — yellow bulb illustration for Smart Lamp
        Expanded(
          child: Center(
            child: _isSmartLamp
                ? Container(
                    width: 260,
                    height: 260,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/smart_lamp_yellow.png',
                          width: 200,
                          height: 200,
                          fit: BoxFit.contain,
                          errorBuilder: (_, error, stackTrace) =>
                              const SmartBulbIllustration(isOn: true, size: 180),
                        ),
                      ),
                    ),
                  )
                : _DeviceImage(imagePath: deviceImage, size: 240),
          ),
        ),

        // Connect button
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding + 40,
            0,
            AppSpacing.screenPadding + 40,
            AppSpacing.md,
          ),
          child: SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: onConnect,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Connect',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),

        const _FooterHelp(question: "Can't connect with your devices?"),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 4.5: WIFI PROVISION (QR + SSID/PASSWORD for ESP32-C3)
// ═══════════════════════════════════════════════════════════════════════════════

class _WifiProvisionView extends StatelessWidget {
  final _ScannedProvisionPayload? payload;
  final TextEditingController ssidController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool rememberNetwork;
  final List<String> recentSsids;
  final VoidCallback onToggleObscurePassword;
  final ValueChanged<bool> onRememberChanged;
  final ValueChanged<String> onSsidChipTap;
  final VoidCallback onRescanQr;
  final VoidCallback onSubmit;

  const _WifiProvisionView({
    super.key,
    required this.payload,
    required this.ssidController,
    required this.passwordController,
    required this.obscurePassword,
    required this.rememberNetwork,
    required this.recentSsids,
    required this.onToggleObscurePassword,
    required this.onRememberChanged,
    required this.onSsidChipTap,
    required this.onRescanQr,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final deviceName = payload?.displayName ?? 'ESP32-C3 Device';
    final deviceId = payload?.deviceId ?? '-';
    final topic = payload?.topicPrefix ?? '-';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Configure Wi-Fi',
                        style: AppTextStyles.heading2.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Scan completed. Enter your home Wi-Fi so we can provision the device.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: onRescanQr,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text(
                    'Rescan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FF),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                border: Border.all(color: const Color(0xFFE7ECFF)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.memory_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deviceName,
                          style: AppTextStyles.label.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Device ID: $deviceId',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Topic: $topic',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAEB),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFFB45309),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Use a 2.4GHz Wi-Fi network. ESP32-C3 typically cannot join 5GHz networks.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: const Color(0xFF92400E),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Wi-Fi name (SSID)',
              style: AppTextStyles.label.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: ssidController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'Enter Wi-Fi SSID',
                prefixIcon: const Icon(Icons.wifi_rounded),
                filled: true,
                fillColor: const Color(0xFFF8F9FC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.3,
                  ),
                ),
              ),
            ),
            if (recentSsids.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: recentSsids
                    .map(
                      (ssid) => GestureDetector(
                        onTap: () => onSsidChipTap(ssid),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF3FF),
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusPill,
                            ),
                            border: Border.all(color: const Color(0xFFDCE5FF)),
                          ),
                          child: Text(
                            ssid,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'Wi-Fi password',
              style: AppTextStyles.label.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: passwordController,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                hintText: 'Enter Wi-Fi password',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: onToggleObscurePassword,
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
                filled: true,
                fillColor: const Color(0xFFF8F9FC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: rememberNetwork,
                  onChanged: (value) => onRememberChanged(value ?? true),
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusSmall,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Remember this network for next setup',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Configure Device',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QrCameraScanScreen extends StatefulWidget {
  const _QrCameraScanScreen();

  @override
  State<_QrCameraScanScreen> createState() => _QrCameraScanScreenState();
}

class _QrCameraScanScreenState extends State<_QrCameraScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _hasResult = false;
  bool _torchEnabled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasResult) return;

    String? rawValue;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        rawValue = value.trim();
        break;
      }
    }

    if (rawValue == null) return;

    _hasResult = true;
    Navigator.of(context).pop(rawValue);
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _torchEnabled = !_torchEnabled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Scan Device QR',
          style: AppTextStyles.heading3.copyWith(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _toggleTorch,
            icon: Icon(
              _torchEnabled ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(controller: _controller, onDetect: _onDetect),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withAlpha(95),
                      Colors.transparent,
                      Colors.black.withAlpha(120),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: CustomPaint(painter: _ScanWindowPainter()),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                0,
                AppSpacing.screenPadding,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Point your camera at the QR code on your ESP32-C3 device.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'After scan, you will enter Wi-Fi credentials for provisioning.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withAlpha(210),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanWindowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const corner = 34.0;
    const stroke = 4.0;

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    // Top-left
    canvas.drawLine(const Offset(0, corner), const Offset(0, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(corner, 0), paint);

    // Top-right
    canvas.drawLine(
      Offset(size.width - corner, 0),
      Offset(size.width, 0),
      paint,
    );
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, corner), paint);

    // Bottom-left
    canvas.drawLine(
      Offset(0, size.height - corner),
      Offset(0, size.height),
      paint,
    );
    canvas.drawLine(Offset(0, size.height), Offset(corner, size.height), paint);

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - corner, size.height),
      Offset(size.width, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height - corner),
      Offset(size.width, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 5: CONNECTING (progress ring — Image 3)
// ═══════════════════════════════════════════════════════════════════════════════

class _ConnectingView extends StatelessWidget {
  final String deviceName;
  final String deviceImage;
  final AnimationController progressCtrl;
  final String statusLabel;
  final String statusDetail;

  const _ConnectingView({
    super.key,
    required this.deviceName,
    required this.deviceImage,
    required this.progressCtrl,
    required this.statusLabel,
    required this.statusDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),

        // Title
        Text(
          'Connect to device',
          style: AppTextStyles.heading2.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 12),
        const _ConnectionHintPill(),
        const SizedBox(height: 14),

        // Device name badge
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              deviceName,
              style: AppTextStyles.label.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.xl),

        // Progress ring with device inside
        Expanded(
          child: Center(
            child: AnimatedBuilder(
              animation: progressCtrl,
              builder: (_, child) {
                final pct = (progressCtrl.value * 100).toInt();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(260, 260),
                            painter: _ProgressRingPainter(
                              progress: progressCtrl.value,
                            ),
                          ),
                          _DeviceImage(imagePath: deviceImage, size: 180),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      statusLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$pct%',
                      style: AppTextStyles.heading1.copyWith(
                        color: AppColors.primary,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 260,
                      child: Text(
                        statusDetail,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        const _FooterHelp(question: "Can't connect with your devices?"),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  _ProgressRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;

    // Track (very light)
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFEEF1FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) => old.progress != progress;
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 6: CONNECTED (success — Image 4)
// ═══════════════════════════════════════════════════════════════════════════════

class _ConnectedView extends StatelessWidget {
  final String deviceName;
  final String deviceImage;
  final String? ipAddress;
  final VoidCallback onGoHome;
  final VoidCallback onControl;

  const _ConnectedView({
    super.key,
    required this.deviceName,
    required this.deviceImage,
    this.ipAddress,
    required this.onGoHome,
    required this.onControl,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Spacer(flex: 2),

          // Success checkmark
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Title
          Text(
            'Connected!',
            style: AppTextStyles.heading1.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'You have connected to $deviceName.',
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),

          if (ipAddress != null) ...[
            const SizedBox(height: 4),
            Text(
              'IP: $ipAddress',
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: AppSpacing.xl),

          // Device image
          _DeviceImage(imagePath: deviceImage, size: 220),

          const Spacer(flex: 3),

          // Divider
          const Divider(height: 1, color: AppColors.border),

          // Bottom action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.buttonHeight,
                    child: OutlinedButton(
                      onPressed: onGoHome,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.border),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                        ),
                      ),
                      child: Text(
                        'Go to Homepage',
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.buttonHeight,
                    child: ElevatedButton(
                      onPressed: onControl,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Control Device',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ERROR / FAILURE VIEW
// ═══════════════════════════════════════════════════════════════════════════════

class _FailureView extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onScanQr;
  final String errorMessage;

  const _FailureView({
    required this.onRetry,
    required this.onScanQr,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFFFEBEE),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: Colors.redAccent,
              size: 64,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Setup Failed',
            style: AppTextStyles.heading2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            errorMessage,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
              ),
              child: const Text('Retry Connection'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: onScanQr,
            child: const Text('Scan QR Code instead'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
