import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../account/screens/account_screen.dart';
import '../../auth/auth_provider.dart';
import '../../auth/screens/get_started_screen.dart';
import '../../device_control/screens/cctv_control_screen.dart';
import '../../device_control/screens/led_control_screen.dart';
import '../../device_control/screens/speaker_control_screen.dart';
import '../../device_setup/screens/add_device_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../smart/screens/smart_screen.dart';
import 'package:provider/provider.dart';
import '../../../services/mdns_service.dart';
import '../widgets/voice_control_screen.dart';
import '../dashboard_provider.dart';
import '../widgets/weather_card.dart';

enum _QuickMenuAction { addDevice, scan, voice }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _provider = DashboardProvider.instance;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Use mDNS discovery if MdnsService is available via Provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final mdnsService = Provider.of<MdnsService>(context, listen: false);
        _provider.connectMqtt(mdnsService: mdnsService);
      }
    });
  }

  @override
  void dispose() {
    _provider.disconnect();
    super.dispose();
  }

  Future<void> _logout() async {
    await AuthProvider.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const GetStartedScreen()),
      (route) => false,
    );
  }

  void _openAddDevice() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddDeviceScreen()));
  }

  void _openScan() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddDeviceScreen(openScannerOnStart: true),
      ),
    );
  }

  void _openVoiceControl() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const VoiceControlScreen()));
  }

  Future<void> _openQuickMenu() async {
    final action = await showGeneralDialog<_QuickMenuAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Quick actions',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) {
        return _QuickActionMenuOverlay(
          onClose: () => Navigator.of(context).pop(),
          onAddDevice: () =>
              Navigator.of(context).pop(_QuickMenuAction.addDevice),
          onScan: () => Navigator.of(context).pop(_QuickMenuAction.scan),
          onVoice: () => Navigator.of(context).pop(_QuickMenuAction.voice),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );

    if (!mounted || action == null) return;
    switch (action) {
      case _QuickMenuAction.addDevice:
        _openAddDevice();
        break;
      case _QuickMenuAction.scan:
        _openScan();
        break;
      case _QuickMenuAction.voice:
        _openVoiceControl();
        break;
    }
  }

  Widget _buildCurrentTab() {
    switch (_selectedIndex) {
      case 1:
        return const SmartScreen();
      case 2:
        return const ReportsScreen();
      case 3:
        return AccountScreen(onLogout: _logout);
      default:
        return _HomeTab(onAddDevice: _openAddDevice);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentTab(),
      floatingActionButton: _selectedIndex == 0
          ? _HomeQuickActions(
              onPlusTap: _openQuickMenu,
              onVoiceTap: _openVoiceControl,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textTertiary,
        selectedLabelStyle: AppTextStyles.caption.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: AppTextStyles.caption.copyWith(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt_outlined),
            label: 'Smart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insert_chart_outlined),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final VoidCallback onAddDevice;

  const _HomeTab({required this.onAddDevice});

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  int _selectedRoom = 1;

  final List<_DashboardDevice> _devices = [
    const _DashboardDevice(
      name: 'Smart Lamp',
      room: 'Living Room',
      imagePath: 'assets/images/smart_lamp_white.png',
      protocol: 'Wi-Fi',
      type: _DashboardDeviceType.lamp,
      isOn: true,
    ),
    const _DashboardDevice(
      name: 'Smart V1 CCTV',
      room: 'Living Room',
      imagePath: 'assets/images/smart_v1_cctv.png',
      protocol: 'Wi-Fi',
      type: _DashboardDeviceType.cctv,
      isOn: true,
      livePreview: true,
    ),
    const _DashboardDevice(
      name: 'Stereo Speaker',
      room: 'Living Room',
      imagePath: 'assets/images/smart_speaker.png',
      protocol: 'Bluetooth',
      type: _DashboardDeviceType.speaker,
      isOn: true,
    ),
    const _DashboardDevice(
      name: 'Router',
      room: 'Living Room',
      imagePath: 'assets/images/smart_router.png',
      protocol: 'Wi-Fi',
      type: _DashboardDeviceType.other,
      isOn: true,
    ),
    const _DashboardDevice(
      name: 'Air Conditioner',
      room: 'Bedroom',
      imagePath: 'assets/images/smart_lamp_white.png',
      protocol: 'Bluetooth',
      type: _DashboardDeviceType.other,
      isOn: true,
    ),
    const _DashboardDevice(
      name: 'Smart Webcam',
      room: 'Bedroom',
      imagePath: 'assets/images/smart_webcam.png',
      protocol: 'Wi-Fi',
      type: _DashboardDeviceType.cctv,
      isOn: false,
    ),
    const _DashboardDevice(
      name: 'Smart V2 CCTV',
      room: 'Living Room',
      imagePath: 'assets/images/smart_v2_cctv.png',
      protocol: 'Wi-Fi',
      type: _DashboardDeviceType.cctv,
      isOn: false,
    ),
    const _DashboardDevice(
      name: 'Smart V3 CCTV',
      room: 'Bedroom',
      imagePath: 'assets/images/cctv_camera.png',
      protocol: 'Wi-Fi',
      type: _DashboardDeviceType.cctv,
      isOn: false,
    ),
  ];

  static const _roomLabels = ['All Rooms (37)', 'Living Room (8)', 'Bedroom'];

  @override
  void initState() {
    super.initState();
    // Initialize Smart Lamp state from MQTT if available
    final index = _devices.indexWhere((d) => d.name == 'Smart Lamp');
    if (index >= 0) {
      _devices[index] = _devices[index].copyWith(
        isOn: DashboardProvider.instance.mqttService.relayState.value,
      );
    }
  }

  List<_DashboardDevice> get _filteredDevices {
    if (_selectedRoom == 0) return _devices;
    final room = _selectedRoom == 1 ? 'Living Room' : 'Bedroom';
    return _devices.where((device) => device.room == room).toList();
  }

  void _toggleDevice(String name, bool value) {
    if (name == 'Smart Lamp') {
      DashboardProvider.instance.toggleRelay(value);
      // No need to call setState here for Smart Lamp as ValueListenableBuilder will handle it
      return;
    }

    final index = _devices.indexWhere((d) => d.name == name);
    if (index < 0) return;
    setState(() {
      _devices[index] = _devices[index].copyWith(isOn: value);
    });
  }

  Future<void> _openDeviceControl(_DashboardDevice device) async {
    switch (device.type) {
      case _DashboardDeviceType.lamp:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LedControlScreen(
              initialState: device.isOn,
              onToggle: (value) => _toggleDevice(device.name, value),
              deviceName: device.name,
              roomName: device.room,
              deviceImagePath: device.imagePath,
              initialTab: 0,
            ),
          ),
        );
        break;
      case _DashboardDeviceType.cctv:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CctvControlScreen(
              deviceName: device.name,
              roomName: device.room,
              deviceImagePath: device.imagePath,
            ),
          ),
        );
        break;
      case _DashboardDeviceType.speaker:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SpeakerControlScreen(
              deviceName: device.name,
              roomName: device.room,
              deviceImagePath: device.imagePath,
            ),
          ),
        );
        break;
      case _DashboardDeviceType.other:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LedControlScreen(
              initialState: device.isOn,
              onToggle: (value) => _toggleDevice(device.name, value),
              deviceName: device.name,
              roomName: device.room,
              deviceImagePath: device.imagePath,
              initialTab: 0,
            ),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          190,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Text(
                  'My Home',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
                Spacer(),
                _CircleHeaderIcon(
                  icon: Icons.smart_toy_outlined,
                  iconColor: AppColors.primary,
                ),
                SizedBox(width: 10),
                _NotificationHeaderIcon(),
              ],
            ),
            const SizedBox(height: AppSpacing.md + 2),
            const WeatherCard(),
            const SizedBox(height: AppSpacing.md + 4),
            const Row(
              children: [
                Expanded(
                  child: _HomeCategoryCard(
                    bgColor: Color(0xFFF7F4E8),
                    iconColor: Color(0xFFFFA300),
                    icon: Icons.lightbulb_outline,
                    title: 'Lightning',
                    subtitle: '12 lights',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _HomeCategoryCard(
                    bgColor: Color(0xFFF1EFF9),
                    iconColor: Color(0xFF9C27B0),
                    icon: Icons.videocam_outlined,
                    title: 'Cameras',
                    subtitle: '8 cameras',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _HomeCategoryCard(
                    bgColor: Color(0xFFF8EEEE),
                    iconColor: Color(0xFFFF6A3D),
                    icon: Icons.electrical_services_outlined,
                    title: 'Electrical',
                    subtitle: '6 devices',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Text(
                  'All Devices',
                  style: AppTextStyles.heading2.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.more_vert,
                  color: AppColors.textPrimary.withAlpha(200),
                  size: AppDimensions.iconLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_roomLabels.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index < _roomLabels.length - 1 ? 12 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedRoom = index),
                      child: _RoomChip(
                        label: _roomLabels[index],
                        active: _selectedRoom == index,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredDevices.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.86,
              ),
              itemBuilder: (context, index) {
                final device = _filteredDevices[index];
                if (device.name == 'Smart Lamp') {
                  return ValueListenableBuilder<bool>(
                    valueListenable:
                        DashboardProvider.instance.mqttService.isConnected,
                    builder: (context, isConnected, child) {
                      return ValueListenableBuilder<bool>(
                        valueListenable:
                            DashboardProvider.instance.mqttService.relayState,
                        builder: (context, isOn, child) {
                          return _HomeDeviceCard(
                            device: device.copyWith(isOn: isOn),
                            isConnected: isConnected,
                            onToggle: (value) => _toggleDevice(device.name, value),
                            onTap: () => _openDeviceControl(
                                device.copyWith(isOn: isOn)),
                          );
                        },
                      );
                    },
                  );
                }

                return _HomeDeviceCard(
                  device: device,
                  onToggle: (value) => _toggleDevice(device.name, value),
                  onTap: () => _openDeviceControl(device),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

enum _DashboardDeviceType { lamp, cctv, speaker, other }

class _DashboardDevice {
  final String name;
  final String room;
  final String imagePath;
  final String protocol;
  final _DashboardDeviceType type;
  final bool isOn;
  final bool livePreview;

  const _DashboardDevice({
    required this.name,
    required this.room,
    required this.imagePath,
    required this.protocol,
    required this.type,
    required this.isOn,
    this.livePreview = false,
  });

  _DashboardDevice copyWith({bool? isOn}) {
    return _DashboardDevice(
      name: name,
      room: room,
      imagePath: imagePath,
      protocol: protocol,
      type: type,
      isOn: isOn ?? this.isOn,
      livePreview: livePreview,
    );
  }
}

class _HomeCategoryCard extends StatelessWidget {
  final Color bgColor;
  final Color iconColor;
  final IconData icon;
  final String title;
  final String subtitle;

  const _HomeCategoryCard({
    required this.bgColor,
    required this.iconColor,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 136,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 30),
          const Spacer(),
          Text(
            title,
            style: AppTextStyles.heading3.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeDeviceCard extends StatelessWidget {
  final _DashboardDevice device;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final bool isConnected;

  const _HomeDeviceCard({
    required this.device,
    required this.onToggle,
    required this.onTap,
    this.isConnected = true, // Default to true for non-MQTT devices
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(color: const Color(0xFFF0F1F5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppDimensions.radiusMedium),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: device.livePreview
                            ? Image.network(
                                'https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1200&q=80',
                                fit: BoxFit.cover,
                                errorBuilder: (_, error, stackTrace) =>
                                    _ImageFallback(device: device),
                              )
                            : _ImageFallback(device: device),
                      ),
                      if (device.livePreview)
                        Positioned(
                          left: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(165),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: Color(0xFFFF6B6B),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Live',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: GestureDetector(
                          onTap: () => onToggle(!device.isOn),
                          child: _CardPowerToggle(isOn: device.isOn),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heading3.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F7FA),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            device.protocol == 'Bluetooth'
                                ? Icons.bluetooth_rounded
                                : Icons.wifi_rounded,
                            size: 12,
                            color: isConnected
                                ? const Color(0xFF4CAF50) // Green when connected
                                : const Color(0xFFA4A7B1), // Default gray
                          ),
                          const SizedBox(width: 5),
                          Text(
                            device.protocol,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: const Color(0xFFA4A7B1),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final _DashboardDevice device;

  const _ImageFallback({required this.device});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF7F8FC),
      alignment: Alignment.center,
      child: Image.asset(
        device.imagePath,
        fit: BoxFit.contain,
        width: 96,
        height: 96,
        errorBuilder: (_, error, stackTrace) => const Icon(
          Icons.devices_other,
          size: 56,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }
}

class _CardPowerToggle extends StatelessWidget {
  final bool isOn;

  const _CardPowerToggle({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 66,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isOn ? AppColors.primary : const Color(0xFFE2E4EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 180),
        alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _RoomChip extends StatelessWidget {
  final String label;
  final bool active;

  const _RoomChip({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.border,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _CircleHeaderIcon extends StatelessWidget {
  final IconData icon;
  final Color iconColor;

  const _CircleHeaderIcon({required this.icon, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, color: iconColor, size: 24),
    );
  }
}

class _NotificationHeaderIcon extends StatelessWidget {
  const _NotificationHeaderIcon();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textPrimary,
            size: 24,
          ),
        ),
        Positioned(
          right: 4,
          top: 6,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFFF5A5F),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeQuickActions extends StatelessWidget {
  final VoidCallback onPlusTap;
  final VoidCallback onVoiceTap;

  const _HomeQuickActions({required this.onPlusTap, required this.onVoiceTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RoundActionButton(
          size: 54,
          background: const Color(0xFFE9ECF8),
          icon: Icons.mic_none_rounded,
          iconColor: AppColors.primary,
          onTap: onVoiceTap,
        ),
        const SizedBox(width: 14),
        _RoundActionButton(
          size: 60,
          background: AppColors.primary,
          icon: Icons.add,
          iconColor: Colors.white,
          onTap: onPlusTap,
        ),
      ],
    );
  }
}

class _QuickActionMenuOverlay extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onAddDevice;
  final VoidCallback onScan;
  final VoidCallback onVoice;

  const _QuickActionMenuOverlay({
    required this.onClose,
    required this.onAddDevice,
    required this.onScan,
    required this.onVoice,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(color: const Color(0x730E1525)),
              ),
            ),
          ),
          Positioned(
            right: AppSpacing.screenPadding,
            bottom: 118,
            child: _QuickMenuBubble(onAddDevice: onAddDevice, onScan: onScan),
          ),
          Positioned(
            right: AppSpacing.screenPadding,
            bottom: 20,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RoundActionButton(
                  size: 54,
                  background: const Color(0xFFE9ECF8),
                  icon: Icons.mic_none_rounded,
                  iconColor: AppColors.primary,
                  onTap: onVoice,
                ),
                const SizedBox(width: 14),
                _RoundActionButton(
                  size: 60,
                  background: AppColors.primary,
                  icon: Icons.close_rounded,
                  iconColor: Colors.white,
                  onTap: onClose,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMenuBubble extends StatelessWidget {
  final VoidCallback onAddDevice;
  final VoidCallback onScan;

  const _QuickMenuBubble({required this.onAddDevice, required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 292,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(26),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _QuickMenuItem(
                icon: Icons.add_box_outlined,
                label: 'Add Device',
                onTap: onAddDevice,
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
              _QuickMenuItem(
                icon: Icons.crop_free_rounded,
                label: 'Scan',
                onTap: onScan,
              ),
            ],
          ),
        ),
        Positioned(
          right: 20,
          bottom: -9,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(16),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textPrimary, size: 28),
              const SizedBox(width: 18),
              Text(
                label,
                style: AppTextStyles.heading3.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  final double size;
  final Color background;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _RoundActionButton({
    required this.size,
    required this.background,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor, size: 28),
        ),
      ),
    );
  }
}
