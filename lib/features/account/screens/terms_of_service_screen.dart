import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_dimensions.dart';
import 'policy_widgets.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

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
        title: Text('Terms of Service',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: const PolicyBody(
        lastUpdated: 'December 20, 2024',
        intro:
            'By using the Smartify application, you agree to the following Terms of Service:',
        sections: [
          PolicySection(
            title: '1. Acceptance of Terms',
            body:
                'You agree to comply with all applicable laws and regulations when using Smartify. If you do not agree with any part of these terms, please do not use the application.',
          ),
          PolicySection(
            title: '2. Use of Services',
            body:
                'You are granted a non-exclusive, non-transferable, revocable license to use Smartify for personal, non-commercial purposes.',
          ),
          PolicySection(
            title: '3. User Account',
            body:
                'To use certain features, you may be required to create an account. You are responsible for maintaining the confidentiality of your account information.',
          ),
          PolicySection(
            title: '4. Prohibited Activities',
            body:
                'You agree not to engage in any activities that may:\n\n• Violate laws or regulations.\n\n• Infringe on the rights of others.\n\n• Interfere with the operation of the application or connected devices.\n\n• Attempt to gain unauthorized access to any system or network.',
          ),
          PolicySection(
            title: '5. Intellectual Property',
            body:
                'All content, trademarks, and intellectual property within Smartify are owned by or licensed to us. You may not reproduce or distribute any content without prior written permission.',
          ),
          PolicySection(
            title: '6. Limitation of Liability',
            body:
                'Smartify is provided "as is" without warranties of any kind. We are not liable for any indirect, incidental, or consequential damages arising from your use of the application.',
          ),
          PolicySection(
            title: '7. Changes to Terms',
            body:
                'We reserve the right to modify these terms at any time. Continued use of the application after changes constitutes acceptance of the new terms.',
          ),
          PolicySection(
            title: '8. Contact',
            body:
                'For questions about these Terms of Service, contact us through Help & Support → Contact Support.',
          ),
        ],
      ),
    );
  }
}
