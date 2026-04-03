import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class DataAnalyticsScreen extends StatelessWidget {
  const DataAnalyticsScreen({super.key});

  static const _items = [
    _DataItem(
      title: 'Data Usage',
      subtitle:
          'Control how your data is used for analytics. Customize your preferences.',
    ),
    _DataItem(
      title: 'Ad Preferences',
      subtitle:
          'Manage ad personalization settings. Tailor your ad experience.',
    ),
    _DataItem(
      title: 'Download My Data',
      subtitle:
          'Request a copy of your data. Your information, your control.',
    ),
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
        title: Text('Data & Analytics',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Column(
        children: _items.map((item) {
          final isLast = item == _items.last;
          return Column(
            children: [
              InkWell(
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary)),
                            const SizedBox(height: AppSpacing.xs),
                            Text(item.subtitle,
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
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
                    indent: AppSpacing.screenPadding,
                    color: AppColors.border),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _DataItem {
  final String title;
  final String subtitle;
  const _DataItem({required this.title, required this.subtitle});
}
