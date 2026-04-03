import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';
import 'select_function_screen.dart';

// Returns selected device name via Navigator.pop(deviceName)
class ControlSingleDeviceScreen extends StatefulWidget {
  const ControlSingleDeviceScreen({super.key});

  @override
  State<ControlSingleDeviceScreen> createState() =>
      _ControlSingleDeviceScreenState();
}

class _ControlSingleDeviceScreenState extends State<ControlSingleDeviceScreen> {
  int _selectedRoom = 1;

  static const _rooms = ['All Rooms (37)', 'Living Room (8)', 'Bedroom'];

  static const _categories = [
    _Category(
      Icons.lightbulb_outline,
      Color(0xFFFFF9C4),
      Color(0xFFFFB300),
      'Lightning',
      '12 lights',
    ),
    _Category(
      Icons.videocam_outlined,
      Color(0xFFEDE7F6),
      Color(0xFF9C27B0),
      'Cameras',
      '8 cameras',
    ),
    _Category(
      Icons.electrical_services_outlined,
      Color(0xFFFCE4EC),
      Color(0xFFE91E63),
      'Electrical',
      '6 devices',
    ),
  ];

  static const _devices = [
    _Device(Icons.lightbulb_outline, 'Smart Lamp', 'Living Room'),
    _Device(Icons.videocam_outlined, 'Smart V1 CCTV', 'Living Room'),
    _Device(Icons.speaker_outlined, 'Stereo Speaker', 'Living Room'),
    _Device(Icons.router_outlined, 'Router', 'Living Room'),
    _Device(Icons.ac_unit_outlined, 'Air Conditioner', 'Living Room'),
    _Device(Icons.videocam_outlined, 'Smart Webcam', 'Living Room'),
    _Device(Icons.electric_meter_outlined, 'Power Monitor', 'Living Room'),
  ];

  Future<void> _onDeviceTap(_Device device) async {
    // All devices → SelectFunctionScreen (ON/OFF picker)
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => SelectFunctionScreen(
          deviceName: device.name,
          room: device.room,
          icon: device.icon,
        ),
      ),
    );
    if (result != null && context.mounted) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text(
          'Control Single Device',
          style: AppTextStyles.heading3,
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: const Icon(
              Icons.more_vert,
              color: AppColors.textPrimary,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Category cards ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              0,
            ),
            child: Row(
              children: _categories
                  .map(
                    (c) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: _CategoryCard(category: c),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── Room filter chips ───────────────────────────────────────────
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              itemCount: _rooms.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, i) {
                final sel = _selectedRoom == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedRoom = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusPill,
                      ),
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _rooms[i],
                      style: AppTextStyles.label.copyWith(
                        color: sel ? Colors.white : AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // ── Device list ─────────────────────────────────────────────────
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              itemCount: _devices.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.border,
              ),
              itemBuilder: (_, i) => _DeviceTile(
                device: _devices[i],
                onTap: () => _onDeviceTap(_devices[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Category card ────────────────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final _Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: category.bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          category.icon == Icons.lightbulb_outline
              ? const SmartBulbIllustration(isOn: true, size: 24)
              : Icon(category.icon, color: category.iconColor, size: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(
            category.label,
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          Text(category.count, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

// ─── Device tile ──────────────────────────────────────────────────────────────

class _DeviceTile extends StatelessWidget {
  final _Device device;
  final VoidCallback onTap;
  const _DeviceTile({required this.device, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Center(
                child: device.icon == Icons.lightbulb_outline
                    ? const SmartBulbIllustration(isOn: true, size: 24)
                    : Icon(
                        device.icon,
                        color: AppColors.textSecondary,
                        size: AppDimensions.iconMedium,
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(device.room, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: AppDimensions.iconMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data models ──────────────────────────────────────────────────────────────

class _Category {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final String label;
  final String count;
  const _Category(
    this.icon,
    this.bgColor,
    this.iconColor,
    this.label,
    this.count,
  );
}

class _Device {
  final IconData icon;
  final String name;
  final String room;
  const _Device(this.icon, this.name, this.room);
}
