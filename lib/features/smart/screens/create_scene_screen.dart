import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';
import 'weather_condition_screen.dart';
import 'location_condition_screens.dart';
import 'schedule_condition_screens.dart';

class CreateSceneScreen extends StatelessWidget {
  const CreateSceneScreen({super.key});

  static const _options = [
    _SceneOption(
      icon: Icons.touch_app_outlined,
      color: Color(0xFF4D6CFF),
      title: 'Tap-to-Run',
      subtitle: 'Example: Turn on all the lights in the living room in one tap.',
    ),
    _SceneOption(
      icon: Icons.wb_sunny_outlined,
      color: Color(0xFFFFB300),
      title: 'When Weather Changes',
      subtitle: 'Example: When the surrounding temperature is more than 25°C.',
    ),
    _SceneOption(
      icon: Icons.location_on_outlined,
      color: Color(0xFFE53935),
      title: 'When Location Changes',
      subtitle: 'Example: When you get home or leave the house.',
    ),
    _SceneOption(
      icon: Icons.access_time,
      color: Color(0xFF4CAF50),
      title: 'Schedule Time',
      subtitle: "Example: When it's 08:00 AM, when it's morning, when it's evening.",
    ),
    _SceneOption(
      icon: Icons.devices_outlined,
      color: Color(0xFF42A5F5),
      title: 'When Device Status Changes',
      subtitle: 'Example: When an unusual activity is detected.',
    ),
    _SceneOption(
      icon: Icons.security_outlined,
      color: Color(0xFF7E57C2),
      title: 'Change Arm Mode',
      subtitle: 'Example: Disarmed, arm stay, or arm away via gateway.',
    ),
    _SceneOption(
      icon: Icons.alarm_outlined,
      color: Color(0xFFE53935),
      title: 'When Alarm Triggered',
      subtitle: 'Example: When a fire alarm or emergency alarm is triggered.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Create Scene', style: AppTextStyles.heading3),
        centerTitle: true,
      ),
      body: Builder(
        builder: (screenCtx) => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        itemCount: _options.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          thickness: 1,
          color: AppColors.border,
        ),
        itemBuilder: (ctx, i) => _OptionTile(
          option: _options[i],
          onTap: () async {
            if (i == 1) {
              // Weather flow
              final condition = await Navigator.of(screenCtx).push<ConditionData>(
                MaterialPageRoute(builder: (_) => const WeatherConditionForBuilder()),
              );
              if (condition != null && screenCtx.mounted) {
                final result = await Navigator.of(screenCtx).push<AutomationResult>(
                  MaterialPageRoute(
                    builder: (_) => AutomationBuilderScreen(initialCondition: condition),
                  ),
                );
                if (result != null && screenCtx.mounted) {
                  Navigator.of(screenCtx).pop(result);
                }
              }
            } else if (i == 2) {
              // Location flow
              final condition = await Navigator.of(screenCtx).push<ConditionData>(
                MaterialPageRoute(builder: (_) => const LocationConditionForBuilder()),
              );
              if (condition != null && screenCtx.mounted) {
                final result = await Navigator.of(screenCtx).push<AutomationResult>(
                  MaterialPageRoute(
                    builder: (_) => AutomationBuilderScreen(initialCondition: condition),
                  ),
                );
                if (result != null && screenCtx.mounted) {
                  Navigator.of(screenCtx).pop(result);
                }
              }
            } else if (i == 3) {
              // Schedule Time flow
              final condition = await Navigator.of(screenCtx).push<ConditionData>(
                MaterialPageRoute(builder: (_) => const ScheduleConditionForBuilder()),
              );
              if (condition != null && screenCtx.mounted) {
                final result = await Navigator.of(screenCtx).push<AutomationResult>(
                  MaterialPageRoute(
                    builder: (_) => AutomationBuilderScreen(initialCondition: condition),
                  ),
                );
                if (result != null && screenCtx.mounted) {
                  Navigator.of(screenCtx).pop(result);
                }
              }
            } else if (i == 0) {
              final result = await Navigator.of(screenCtx).push<AutomationResult>(
                MaterialPageRoute(
                  builder: (_) => const AutomationBuilderScreen(isTapToRun: true),
                ),
              );
              if (result != null && screenCtx.mounted) {
                Navigator.of(screenCtx).pop(result);
              }
            }
          },
        ),
      ),
      ),
    );
  }
}

// ─── Option tile ──────────────────────────────────────────────────────────────

class _OptionTile extends StatelessWidget {
  final _SceneOption option;
  final VoidCallback? onTap;

  const _OptionTile({required this.option, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: option.color.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(option.icon, color: option.color, size: AppDimensions.iconMedium),
            ),
            const SizedBox(width: AppSpacing.md),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title,
                      style: AppTextStyles.label
                          .copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(option.subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary, size: AppDimensions.iconMedium),
          ],
        ),
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _SceneOption {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _SceneOption({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
}
