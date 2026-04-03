import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final Map<String, bool> _settings = {
    'Device Status Alerts': true,
    'Energy Consumption Alerts': true,
    'Bill Reminders': true,
    'Automation Updates': false,
    'Device Maintenance Reminders': false,
    'Security Alerts': true,
    'Weather-Based Suggestions': true,
    'Community Updates': false,
    'Home Invitations': true,
    'User Access Alerts': false,
    'Customer Support Updates': false,
    'Feedback & Updates': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Notifications',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView(
        children: _settings.entries.map((e) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                    vertical: AppSpacing.md - 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(e.key,
                          style: AppTextStyles.bodyLarge
                              .copyWith(color: AppColors.textPrimary)),
                    ),
                    Switch(
                      value: e.value,
                      onChanged: (v) =>
                          setState(() => _settings[e.key] = v),
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const Divider(
                  height: 1,
                  thickness: 1,
                  indent: AppSpacing.screenPadding,
                  color: AppColors.border),
            ],
          );
        }).toList(),
      ),
    );
  }
}
