import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
import '../../../services/mdns_service.dart';
import '../widgets/voice_control_screen.dart';
import '../dashboard_provider.dart';
import '../widgets/weather_card.dart';
import '../models/dashboard_device.dart';
import '../widgets/home_device_card.dart';
import 'category_devices_screen.dart';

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
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddDeviceScreen()));
  }

  void _openScan() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddDeviceScreen(openScannerOnStart: true)),
    );
  }

  void _openVoiceControl() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VoiceControlScreen()));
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
          onAddDevice: () => Navigator.of(context).pop(_QuickMenuAction.addDevice),
          onScan: () => Navigator.of(context).pop(_QuickMenuAction.scan),
          onVoice: () => Navigator.of(context).pop(_QuickMenuAction.voice),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(opacity: curved, child: child);
      },
    );

    if (!mounted || action == null) return;
    switch (action) {
      case _QuickMenuAction.addDevice: _openAddDevice(); break;
      case _QuickMenuAction.scan: _openScan(); break;
      case _QuickMenuAction.voice: _openVoiceControl(); break;
    }
  }

  Widget _buildCurrentTab() {
    switch (_selectedIndex) {
      case 1: return const SmartScreen();
      case 2: return const ReportsScreen();
      case 3: return AccountScreen(onLogout: _logout);
      default: return _HomeTab(onAddDevice: _openAddDevice);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentTab(),
      floatingActionButton: _selectedIndex == 0
          ? _HomeQuickActions(onPlusTap: _openQuickMenu, onVoiceTap: _openVoiceControl)
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textTertiary,
        selectedLabelStyle: AppTextStyles.caption.copyWith(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle: AppTextStyles.caption.copyWith(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt_outlined), label: 'Smart'),
          BottomNavigationBarItem(icon: Icon(Icons.insert_chart_outlined), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Account'),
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

  final List<DashboardDevice> _devices = [
    const DashboardDevice(
      name: 'Smart Lamp',
      room: 'Living Room',
      imagePath: 'assets/images/smart_lamp_white.png',
      protocol: 'Wi-Fi',
      type: DashboardDeviceType.lamp,
      isOn: true,
    ),
    const DashboardDevice(
      name: 'Smart V1 CCTV',
      room: 'Living Room',
      imagePath: 'assets/images/smart_v1_cctv.png',
      protocol: 'Wi-Fi',
      type: DashboardDeviceType.cctv,
      isOn: true,
      livePreview: true,
    ),
    const DashboardDevice(
      name: 'Stereo Speaker',
      room: 'Living Room',
      imagePath: 'assets/images/smart_speaker.png',
      protocol: 'Bluetooth',
      type: DashboardDeviceType.speaker,
      isOn: true,
    ),
    const DashboardDevice(
      name: 'Router',
      room: 'Living Room',
      imagePath: 'assets/images/smart_router.png',
      protocol: 'Wi-Fi',
      type: DashboardDeviceType.other,
      isOn: true,
    ),
    const DashboardDevice(
      name: 'Air Conditioner',
      room: 'Bedroom',
      imagePath: 'assets/images/smart_lamp_white.png',
      protocol: 'Bluetooth',
      type: DashboardDeviceType.other,
      isOn: true,
    ),
    const DashboardDevice(
      name: 'Smart Webcam',
      room: 'Bedroom',
      imagePath: 'assets/images/smart_webcam.png',
      protocol: 'Wi-Fi',
      type: DashboardDeviceType.cctv,
      isOn: false,
    ),
    const DashboardDevice(
      name: 'Smart V2 CCTV',
      room: 'Living Room',
      imagePath: 'assets/images/smart_v2_cctv.png',
      protocol: 'Wi-Fi',
      type: DashboardDeviceType.cctv,
      isOn: false,
    ),
    const DashboardDevice(
      name: 'Smart V3 CCTV',
      room: 'Bedroom',
      imagePath: 'assets/images/cctv_camera.png',
      protocol: 'Wi-Fi',
      type: DashboardDeviceType.cctv,
      isOn: false,
    ),
  ];

  static const _roomLabels = ['All Rooms (37)', 'Living Room (8)', 'Bedroom'];

  @override
  void initState() {
    super.initState();
    final index = _devices.indexWhere((d) => d.name == 'Smart Lamp');
    if (index >= 0) {
      _devices[index] = _devices[index].copyWith(
        isOn: DashboardProvider.instance.mqttService.relayState.value,
      );
    }
  }

  List<DashboardDevice> get _filteredDevices {
    if (_selectedRoom == 0) return _devices;
    final room = _selectedRoom == 1 ? 'Living Room' : 'Bedroom';
    return _devices.where((device) => device.room == room).toList();
  }

  void _toggleDevice(String name, bool value) {
    if (name == 'Smart Lamp') {
      DashboardProvider.instance.toggleRelay(value);
      return;
    }
    final index = _devices.indexWhere((d) => d.name == name);
    if (index < 0) return;
    setState(() => _devices[index] = _devices[index].copyWith(isOn: value));
  }

  Future<void> _openDeviceControl(DashboardDevice device) async {
    Widget screen;
    switch (device.type) {
      case DashboardDeviceType.lamp:
        screen = LedControlScreen(
          initialState: device.isOn,
          onToggle: (v) => _toggleDevice(device.name, v),
          deviceName: device.name,
          roomName: device.room,
          deviceImagePath: device.imagePath,
          initialTab: 0,
        );
        break;
      case DashboardDeviceType.cctv:
        screen = CctvControlScreen(deviceName: device.name, roomName: device.room, deviceImagePath: device.imagePath);
        break;
      case DashboardDeviceType.speaker:
        screen = SpeakerControlScreen(deviceName: device.name, roomName: device.room, deviceImagePath: device.imagePath);
        break;
      default:
        screen = LedControlScreen(
          initialState: device.isOn,
          onToggle: (v) => _toggleDevice(device.name, v),
          deviceName: device.name,
          roomName: device.room,
          deviceImagePath: device.imagePath,
          initialTab: 0,
        );
    }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _openCategory(String title, int count) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryDevicesScreen(
          categoryName: title,
          count: count,
          allDevices: _devices,
          onToggleDevice: _toggleDevice,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.md, AppSpacing.screenPadding, 190),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Text('My Home', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down, color: AppColors.textPrimary, size: 22),
                Spacer(),
                _CircleHeaderIcon(icon: Icons.smart_toy_outlined, iconColor: AppColors.primary),
                SizedBox(width: 10),
                _NotificationHeaderIcon(),
              ],
            ),
            const SizedBox(height: AppSpacing.md + 2),
            const WeatherCard(),
            const SizedBox(height: AppSpacing.md + 4),
            Row(
              children: [
                Expanded(
                  child: _HomeCategoryCard(
                    bgColor: const Color(0xFFF7F4E8),
                    iconColor: const Color(0xFFFFA300),
                    icon: Icons.lightbulb_outline,
                    title: 'Lightning',
                    subtitle: '12 lights',
                    onTap: () => _openCategory('Lightning', 12),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _HomeCategoryCard(
                    bgColor: const Color(0xFFF1EFF9),
                    iconColor: const Color(0xFF9C27B0),
                    icon: Icons.videocam_outlined,
                    title: 'Cameras',
                    subtitle: '8 cameras',
                    onTap: () => _openCategory('Cameras', 8),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _HomeCategoryCard(
                    bgColor: const Color(0xFFF8EEEE),
                    iconColor: const Color(0xFFFF6A3D),
                    icon: Icons.electrical_services_outlined,
                    title: 'Electrical',
                    subtitle: '6 devices',
                    onTap: () => _openCategory('Electrical', 6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Text('All Devices', style: AppTextStyles.heading2.copyWith(fontSize: 20, fontWeight: FontWeight.w700)),
                const Spacer(),
                Icon(Icons.more_vert, color: AppColors.textPrimary.withAlpha(200), size: AppDimensions.iconLarge),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_roomLabels.length, (index) {
                  return Padding(
                    padding: EdgeInsets.only(right: index < _roomLabels.length - 1 ? 12 : 0),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedRoom = index),
                      child: _RoomChip(label: _roomLabels[index], active: _selectedRoom == index),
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
                    valueListenable: DashboardProvider.instance.mqttService.isConnected,
                    builder: (context, isConnected, child) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: DashboardProvider.instance.mqttService.relayState,
                        builder: (context, isOn, child) {
                          return HomeDeviceCard(
                            device: device.copyWith(isOn: isOn),
                            isConnected: isConnected,
                            onToggle: (v) => _toggleDevice(device.name, v),
                            onTap: () => _openDeviceControl(device.copyWith(isOn: isOn)),
                          );
                        },
                      );
                    },
                  );
                }
                return HomeDeviceCard(
                  device: device,
                  onToggle: (v) => _toggleDevice(device.name, v),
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

class _HomeCategoryCard extends StatelessWidget {
  final Color bgColor;
  final Color iconColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeCategoryCard({
    required this.bgColor,
    required this.iconColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        child: Container(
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
              Text(title, style: AppTextStyles.heading3.copyWith(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

// ... internal helper widgets (remaining from original file)
class _CircleHeaderIcon extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  const _CircleHeaderIcon({required this.icon, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF0F1F5)),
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
      children: [
        const _CircleHeaderIcon(icon: Icons.notifications_none_rounded, iconColor: AppColors.textPrimary),
        Positioned(
          right: 4,
          top: 4,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: Color(0xFFFF6B6B), shape: BoxShape.circle),
          ),
        ),
      ],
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
        color: active ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: active ? AppColors.primary : const Color(0xFFF0F1F5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : AppColors.textPrimary,
          fontSize: 15,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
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
        FloatingActionButton.small(
          onPressed: onVoiceTap,
          backgroundColor: const Color(0xFFF1F4FF),
          elevation: 0,
          child: const Icon(Icons.mic_none_rounded, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        FloatingActionButton(
          onPressed: onPlusTap,
          backgroundColor: AppColors.primary,
          elevation: 4,
          child: const Icon(Icons.add, color: Colors.white, size: 32),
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

  const _QuickActionMenuOverlay({required this.onClose, required this.onAddDevice, required this.onScan, required this.onVoice});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClose,
      child: Scaffold(
        backgroundColor: Colors.black.withAlpha(100),
        body: Stack(
          children: [
            Positioned(
              right: AppSpacing.screenPadding,
              bottom: 100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _QuickActionItem(label: 'Add Device', icon: Icons.add_circle_outline, onTap: onAddDevice),
                  const SizedBox(height: 12),
                  _QuickActionItem(label: 'Scan QR Code', icon: Icons.qr_code_scanner, onTap: onScan),
                  const SizedBox(height: 12),
                  _QuickActionItem(label: 'Voice Control', icon: Icons.mic_none_outlined, onTap: onVoice),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickActionItem({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }
}
