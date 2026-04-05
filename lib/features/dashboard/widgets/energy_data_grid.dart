import 'package:flutter/material.dart';
import '../../../core/models/pzem_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

/// Widget displaying energy metrics in a 2x2 grid layout.
class EnergyDataGrid extends StatelessWidget {
  final PzemData data;

  const EnergyDataGrid({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.lg),
          child: Text(
            'Thông số năng lượng',
            style: AppTextStyles.heading3,
          ),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.5,
          children: [
            _EnergyCard(
              title: 'Điện áp',
              value: '${data.voltage}',
              unit: 'V',
              icon: Icons.bolt,
              iconColor: AppColors.primary,
            ),
            _EnergyCard(
              title: 'Dòng điện',
              value: '${data.current}',
              unit: 'A',
              icon: Icons.waves,
              iconColor: AppColors.success,
            ),
            _EnergyCard(
              title: 'Công suất',
              value: '${data.power}',
              unit: 'W',
              icon: Icons.speed,
              iconColor: AppColors.warning,
            ),
            _EnergyCard(
              title: 'Năng lượng',
              value: '${data.energy}',
              unit: 'kWh',
              icon: Icons.battery_charging_full,
              iconColor: AppColors.error,
            ),
            _EnergyCard(
              title: 'Tần số',
              value: '${data.frequency}',
              unit: 'Hz',
              icon: Icons.timer,
              iconColor: Colors.purple,
            ),
            _EnergyCard(
              title: 'Hệ số CS',
              value: '${data.powerFactor}',
              unit: '',
              icon: Icons.auto_graph,
              iconColor: Colors.teal,
            ),
          ],
        ),
      ],
    );
  }
}

class _EnergyCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color iconColor;

  const _EnergyCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.border, width: AppDimensions.cardBorderWidth),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                ),
                child: Icon(icon, color: iconColor, size: AppDimensions.iconSmall + 2),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.caption,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: AppTextStyles.heading2,
                ),
                TextSpan(
                  text: ' $unit',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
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
