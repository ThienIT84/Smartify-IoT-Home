import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'faq_screen.dart';
import 'contact_support_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _items = [
    'FAQ',
    'Contact Support',
    'Privacy Policy',
    'Terms of Service',
    'Partner',
    'Job Vacancy',
    'Accessibility',
    'Feedback',
    'About us',
    'Rate us',
    'Visit Our Website',
    'Follow us on Social Media',
  ];

  void _onTap(BuildContext context, String label) {
    switch (label) {
      case 'FAQ':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const FaqScreen()));
        break;
      case 'Contact Support':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ContactSupportScreen()));
        break;
      case 'Privacy Policy':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
        break;
      case 'Terms of Service':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()));
        break;
      default:
        break;
    }
  }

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
        title: Text('Help & Support',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView.separated(
        itemCount: _items.length,
        separatorBuilder: (_, __) => const Divider(
            height: 1,
            thickness: 1,
            indent: AppSpacing.screenPadding,
            color: AppColors.border),
        itemBuilder: (ctx, i) => InkWell(
          onTap: () => _onTap(ctx, _items[i]),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md + 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(_items[i],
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
      ),
    );
  }
}
