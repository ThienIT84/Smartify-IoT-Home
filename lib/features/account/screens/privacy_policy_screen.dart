import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_dimensions.dart';
import 'policy_widgets.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
        title: Text('Privacy Policy',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: const PolicyBody(
        lastUpdated: 'December 19, 2024',
        intro:
            'This Privacy Policy outlines how Smartify ("we," "us," or "our") collects, uses, and protects your personal information when you use our smart home application. By using Smartify, you agree to the terms outlined in this policy.',
        sections: [
          PolicySection(
            title: '1. Information We Collect',
            body:
                'We may collect the following types of information:\n\n• Personal Information: This includes but is not limited to your name, email address, and other contact details provided during account creation.\n\n• Device Information: We collect data related to your connected smart devices, such as device names and statuses.\n\n• Usage Data: Information about how you interact with the Smartify application, including device control history and app usage patterns.',
          ),
          PolicySection(
            title: '2. How We Use Your Information',
            body:
                'We use the collected information to:\n\n• Provide and improve our services.\n\n• Personalize your experience.\n\n• Send important notifications about your devices and account.\n\n• Analyze usage patterns to enhance app performance.',
          ),
          PolicySection(
            title: '3. Data Sharing',
            body:
                'We do not sell your personal information. We may share data with trusted third-party service providers solely to operate our services, subject to confidentiality agreements.',
          ),
          PolicySection(
            title: '4. Data Security',
            body:
                'We implement industry-standard security measures including encryption in transit and at rest, and Row Level Security policies on our database to protect your information.',
          ),
          PolicySection(
            title: '5. Your Rights',
            body:
                'You have the right to access, correct, or delete your personal data at any time through Account & Security settings or by contacting our support team.',
          ),
          PolicySection(
            title: '6. Contact Us',
            body:
                'If you have questions about this Privacy Policy, please contact us through Help & Support → Contact Support.',
          ),
        ],
      ),
    );
  }
}
