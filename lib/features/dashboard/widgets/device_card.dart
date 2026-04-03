import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/models/pzem_data.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';

/// Device card matching the design:
/// - Illustration (bulb or PZEM) fills top area
/// - Name + connection badge at bottom
/// - Toggle switch top-right
/// - Warm glow background when ON
class DeviceCard extends StatelessWidget {
  final String name;
  final String room;
  final IconData icon;
  final bool isOn;
  final VoidCallback onToggle;
  final PzemData? pzemData;
  final DeviceCardType cardType;

  const DeviceCard({
    super.key,
    required this.name,
    required this.room,
    required this.icon,
    required this.isOn,
    required this.onToggle,
    this.pzemData,
    this.cardType = DeviceCardType.generic,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isOn
              ? const Color(0xFFFFFDE7) // warm yellow tint when on
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isOn ? const Color(0xFFFFD54F) : AppColors.border,
            width: AppDimensions.cardBorderWidth,
          ),
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD54F).withAlpha(60),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(8),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Toggle row ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Small status dot
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isOn ? AppColors.success : AppColors.border,
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Toggle switch
                  _CompactToggle(isOn: isOn, onToggle: onToggle),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              // ── Illustration ─────────────────────────────────────────────
              Expanded(
                child: Center(
                  child: _buildIllustration(),
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // ── Name ─────────────────────────────────────────────────────
              Text(
                name,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 4),

              // ── Connection badge ─────────────────────────────────────────
              Row(
                children: [
                  Icon(
                    Icons.sensors,
                    size: 11,
                    color: AppColors.primary.withAlpha(180),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'MQTT',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary.withAlpha(180),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),

              // PZEM metrics (compact) when data available
              if (pzemData != null && cardType == DeviceCardType.pzem) ...[
                const SizedBox(height: AppSpacing.xs),
                _PzemCompact(data: pzemData!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    switch (cardType) {
      case DeviceCardType.bulb:
        return SmartBulbIllustration(isOn: isOn, size: 80);
      case DeviceCardType.pzem:
        return _PzemMiniIcon(isOn: isOn);
      case DeviceCardType.generic:
        return Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isOn ? AppColors.primaryLight : AppColors.inputFill,
            shape: BoxShape.circle,
          ),
          child: Icon(icon,
              color: isOn ? AppColors.primary : AppColors.textSecondary,
              size: AppDimensions.iconLarge),
        );
    }
  }
}

enum DeviceCardType { bulb, pzem, generic }

// ─── Compact toggle switch ────────────────────────────────────────────────────

class _CompactToggle extends StatelessWidget {
  final bool isOn;
  final VoidCallback onToggle;

  const _CompactToggle({required this.isOn, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 36,
        height: 20,
        decoration: BoxDecoration(
          color: isOn ? AppColors.primary : AppColors.border,
          borderRadius: BorderRadius.circular(10),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 16,
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── PZEM mini icon ───────────────────────────────────────────────────────────

class _PzemMiniIcon extends StatelessWidget {
  final bool isOn;
  const _PzemMiniIcon({required this.isOn});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: isOn ? AppColors.primaryLight : AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.electric_meter_outlined,
              color: isOn ? AppColors.primary : AppColors.textSecondary,
              size: AppDimensions.iconLarge),
          const SizedBox(height: 2),
          Text('PZEM',
              style: AppTextStyles.caption.copyWith(
                color: isOn ? AppColors.primary : AppColors.textTertiary,
                fontWeight: FontWeight.bold,
                fontSize: 9,
              )),
        ],
      ),
    );
  }
}

// ─── PZEM compact metrics ─────────────────────────────────────────────────────

class _PzemCompact extends StatelessWidget {
  final PzemData data;
  const _PzemCompact({required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Metric(label: 'W', value: data.power.toStringAsFixed(0)),
        _Metric(label: 'V', value: data.voltage.toStringAsFixed(0)),
        _Metric(label: 'A', value: data.current.toStringAsFixed(1)),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 11)),
        Text(label,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.textTertiary, fontSize: 9)),
      ],
    );
  }
}

// ─── Empty device state ───────────────────────────────────────────────────────

class EmptyDeviceState extends StatelessWidget {
  final VoidCallback onAddDevice;

  const EmptyDeviceState({super.key, required this.onAddDevice});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.devices_outlined,
                color: AppColors.primary, size: AppDimensions.iconXLarge),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('No Devices', style: AppTextStyles.heading3),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            "You haven't added a device yet",
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton.icon(
            onPressed: onAddDevice,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Device'),
          ),
        ],
      ),
    );
  }
}
