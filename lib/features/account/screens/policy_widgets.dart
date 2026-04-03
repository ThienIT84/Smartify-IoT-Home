import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';

class PolicyBody extends StatelessWidget {
  final String lastUpdated;
  final String intro;
  final List<PolicySection> sections;

  const PolicyBody({
    super.key,
    required this.lastUpdated,
    required this.intro,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last Updated: $lastUpdated',
                          style: AppTextStyles.label.copyWith(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: AppSpacing.sm),
                      Text(intro,
                          style: AppTextStyles.bodyMedium
                              .copyWith(height: 1.6)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...sections.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title,
                        style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(s.body,
                        style: AppTextStyles.bodyMedium
                            .copyWith(height: 1.7)),
                  ],
                ),
              )),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class PolicySection {
  final String title;
  final String body;
  const PolicySection({required this.title, required this.body});
}
