import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  static const _channels = [
    _Channel('Customer Support', Icons.headset_mic_outlined),
    _Channel('Website', Icons.language_outlined),
    _Channel('WhatsApp', Icons.chat_bubble_outline),
    _Channel('Facebook', Icons.facebook_outlined),
    _Channel('Twitter', Icons.alternate_email),
    _Channel('Instagram', Icons.camera_alt_outlined),
  ];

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
        title: Text('Contact Support',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_channels.length, (i) {
              final ch = _channels[i];
              final isLast = i == _channels.length - 1;
              return Column(
                children: [
                  InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMedium),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(ch.icon,
                                color: AppColors.primary, size: 20),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(ch.label,
                                style: AppTextStyles.bodyLarge
                                    .copyWith(color: AppColors.textPrimary)),
                          ),
                          const Icon(Icons.chevron_right,
                              color: AppColors.textTertiary,
                              size: AppDimensions.iconMedium),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                        height: 1,
                        thickness: 1,
                        indent: AppSpacing.md + 36 + AppSpacing.md,
                        color: AppColors.border),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _Channel {
  final String label;
  final IconData icon;
  const _Channel(this.label, this.icon);
}
