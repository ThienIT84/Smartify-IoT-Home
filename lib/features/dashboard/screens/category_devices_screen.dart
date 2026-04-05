import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/dashboard_device.dart';
import '../widgets/home_device_card.dart';
import '../../device_control/screens/cctv_control_screen.dart';
import '../../device_control/screens/led_control_screen.dart';
import '../../device_control/screens/speaker_control_screen.dart';

class CategoryDevicesScreen extends StatefulWidget {
  final String categoryName;
  final int count;
  final List<DashboardDevice> allDevices;
  final Function(String, bool) onToggleDevice;

  const CategoryDevicesScreen({
    super.key,
    required this.categoryName,
    required this.count,
    required this.allDevices,
    required this.onToggleDevice,
  });

  @override
  State<CategoryDevicesScreen> createState() => _CategoryDevicesScreenState();
}

class _CategoryDevicesScreenState extends State<CategoryDevicesScreen> {
  late List<DashboardDevice> _filteredDevices;

  @override
  void initState() {
    super.initState();
    _prepareDevices();
  }

  void _prepareDevices() {
    final type = DashboardDevice.fromCategoryName(widget.categoryName);
    final existing = widget.allDevices.where((d) => d.type == type).toList();
    
    // Always fill up to the requested count for demo/Figma-matching purposes
    final currentCount = existing.length;
    final targetCount = widget.count;
    
    _filteredDevices = [...existing];
    
    if (currentCount < targetCount) {
      final isLightning = widget.categoryName.toLowerCase() == 'lightning';
      final isCameras = widget.categoryName.toLowerCase() == 'cameras';
      
      for (int i = currentCount; i < targetCount; i++) {
        if (isLightning) {
          _filteredDevices.add(DashboardDevice(
            name: _getMockLampName(i),
            room: _getMockRoom(i),
            imagePath: _getMockLampImage(i),
            protocol: 'Wi-Fi',
            type: DashboardDeviceType.lamp,
            isOn: i % 2 == 0,
          ));
        } else if (isCameras) {
          _filteredDevices.add(DashboardDevice(
            name: 'Smart V${i + 1} CCTV',
            room: _getMockRoom(i),
            imagePath: 'assets/images/smart_v1_cctv.png',
            protocol: 'Wi-Fi',
            type: DashboardDeviceType.cctv,
            isOn: true,
            livePreview: i % 4 == 0,
          ));
        } else {
          // Electrical or other
          _filteredDevices.add(DashboardDevice(
            name: 'Device ${i + 1}',
            room: _getMockRoom(i),
            imagePath: 'assets/images/smart_router.png',
            protocol: 'Wi-Fi',
            type: DashboardDeviceType.other,
            isOn: i % 2 != 0,
          ));
        }
      }
    }
  }

  String _getMockRoom(int index) {
    const rooms = ['Living Room', 'Bedroom', 'Kitchen', 'Bathroom', 'Dining Room', 'Toilet', 'Backyard', 'Garage'];
    return rooms[index % rooms.length];
  }

  String _getMockLampName(int index) {
    const names = ['Smart Lamp', 'Desk Lamp', 'LED Strip', 'Ceiling Light', 'Smart Bulb', 'Floor Lamp'];
    return names[index % names.length];
  }

  String _getMockLampImage(int index) {
    const images = [
      'assets/images/smart_lamp_white.png', // Original realistic bulb
      'assets/images/smart_lamp_yellow.png', // Realistic yellow bulb
      'assets/images/smart_lamp_white.png', // Cycle back
      'assets/images/smart_lamp_yellow.png', // Cycle back
      'assets/images/smart_lamp_white.png', 
    ];
    return images[index % images.length];
  }

  void _toggleDevice(int index, bool value) {
    final device = _filteredDevices[index];
    widget.onToggleDevice(device.name, value);
    setState(() {
      _filteredDevices[index] = device.copyWith(isOn: value);
    });
  }

  void _openDeviceControl(DashboardDevice device) {
    Widget screen;
    switch (device.type) {
      case DashboardDeviceType.lamp:
        screen = LedControlScreen(
          initialState: device.isOn,
          onToggle: (val) => widget.onToggleDevice(device.name, val),
          deviceName: device.name,
          roomName: device.room,
          deviceImagePath: device.imagePath,
          initialTab: 0,
        );
        break;
      case DashboardDeviceType.cctv:
        screen = CctvControlScreen(
          deviceName: device.name,
          roomName: device.room,
          deviceImagePath: device.imagePath,
        );
        break;
      case DashboardDeviceType.speaker:
        screen = SpeakerControlScreen(
          deviceName: device.name,
          roomName: device.room,
          deviceImagePath: device.imagePath,
        );
        break;
      default:
        screen = LedControlScreen(
          initialState: device.isOn,
          onToggle: (val) => widget.onToggleDevice(device.name, val),
          deviceName: device.name,
          roomName: device.room,
          deviceImagePath: device.imagePath,
          initialTab: 0,
        );
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${widget.categoryName} (${_filteredDevices.length})',
          style: AppTextStyles.heading2.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        itemCount: _filteredDevices.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.86,
        ),
        itemBuilder: (context, index) {
          final device = _filteredDevices[index];
          return HomeDeviceCard(
            device: device,
            onToggle: (val) => _toggleDevice(index, val),
            onTap: () => _openDeviceControl(device),
          );
        },
      ),
    );
  }
}
