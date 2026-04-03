import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

/// Widget for controlling relay (light bulb) state.
class RelayControlCard extends StatelessWidget {
  final bool relayState;
  final bool isConnected;
  final VoidCallback onToggle;

  const RelayControlCard({
    super.key,
    required this.relayState,
    required this.isConnected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.border, width: AppDimensions.cardBorderWidth),
      ),
      child: Column(
        children: [
          Text(
            'Bóng đèn phòng khách',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: AppSpacing.xl),

          // Toggle button
          GestureDetector(
            onTap: () {
              if (isConnected) {
                onToggle();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vui lòng kết nối MQTT trước')),
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: relayState ? AppColors.primary : AppColors.border,
                boxShadow: [
                  if (relayState)
                    BoxShadow(
                      color: AppColors.primary.withAlpha(77),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                ],
              ),
              child: Icon(
                Icons.power_settings_new,
                size: 56,
                color: relayState ? Colors.white : AppColors.textTertiary,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Status text
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: relayState ? AppColors.primaryLight : AppColors.border,
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
            ),
            child: Text(
              relayState ? 'Đang bật' : 'Đã tắt',
              style: AppTextStyles.label.copyWith(
                color: relayState ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
