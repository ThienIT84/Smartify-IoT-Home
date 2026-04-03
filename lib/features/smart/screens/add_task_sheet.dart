import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';
import 'control_single_device_screen.dart';
import 'select_smart_scene_screen.dart';
import 'delay_action_screen.dart';

// Returns ConditionData? via Navigator.pop — use with await Navigator.push
class AddTaskSheet extends StatelessWidget {
  const AddTaskSheet({super.key});

  static const _items = [
    _TaskItem(
      Icons.devices_outlined,
      Color(0xFF42A5F5),
      'Control Single Device',
    ),
    _TaskItem(
      Icons.check_box_outlined,
      Color(0xFF4CAF50),
      'Select Smart Scene',
    ),
    _TaskItem(Icons.security_outlined, Color(0xFF7E57C2), 'Change Arm Mode'),
    _TaskItem(
      Icons.notifications_outlined,
      Color(0xFFE53935),
      'Send Notification',
    ),
    _TaskItem(Icons.access_time, Color(0xFF546E7A), 'Delay the Action'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.md),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Add Task',
            style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            itemCount: _items.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, thickness: 1, color: AppColors.border),
            itemBuilder: (ctx, i) {
              final item = _items[i];
              return InkWell(
                onTap: () => _handleTap(ctx, item),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: item.color.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.icon, color: item.color, size: 18),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(item.label, style: AppTextStyles.label),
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
            },
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Future<void> _handleTap(BuildContext ctx, _TaskItem item) async {
    if (item.label == 'Control Single Device') {
      final result = await Navigator.of(ctx).push<String>(
        MaterialPageRoute(builder: (_) => const ControlSingleDeviceScreen()),
      );
      if (result != null && ctx.mounted) {
        Navigator.of(ctx).pop(
          ConditionData(
            icon: Icons.devices_outlined,
            color: const Color(0xFF42A5F5),
            label: result,
            sub: 'Control Single Device',
          ),
        );
      }
    } else if (item.label == 'Select Smart Scene') {
      final result = await Navigator.of(ctx).push<ConditionData>(
        MaterialPageRoute(builder: (_) => const SelectSmartSceneScreen()),
      );
      if (result != null && ctx.mounted) {
        Navigator.of(ctx).pop(result);
      }
    } else if (item.label == 'Delay the Action') {
      final result = await Navigator.of(ctx).push<ConditionData>(
        MaterialPageRoute(builder: (_) => const DelayActionScreen()),
      );
      if (result != null && ctx.mounted) {
        Navigator.of(ctx).pop(result);
      }
    } else {
      Navigator.of(ctx).pop(
        ConditionData(
          icon: item.icon,
          color: item.color,
          label: item.label,
          sub: 'Task',
        ),
      );
    }
  }
}

class _TaskItem {
  final IconData icon;
  final Color color;
  final String label;
  const _TaskItem(this.icon, this.color, this.label);
}
