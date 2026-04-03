import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../auth_provider.dart';
import '../widgets/auth_widgets.dart';
import 'otp_verification_screen.dart';

/// Bước 1: Nhập email để nhận OTP reset password.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _sendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email')),
      );
      return;
    }

    setState(() => _isLoading = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.textSecondary.withAlpha(140),
      builder: (_) => const AuthLoadingDialog(label: 'Đang gửi mã OTP...'),
    );

    try {
      await AuthProvider.instance.resetPassword(email: email);
      if (mounted) {
        Navigator.of(context).pop(); // close dialog
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpVerificationScreen(email: email),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(
        child: Column(
          children: [
            // ── Scrollable content ───────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.md),

                    // Back
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppColors.textPrimary,
                        size: AppDimensions.iconMedium,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Title + emoji
                    const Text(
                      'Forgot Your Password? 🔑',
                      style: AppTextStyles.heading1,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      "We've got you covered. Enter your registered email to reset your password. We will send an OTP code to your email for the next steps.",
                      style: AppTextStyles.subtitle,
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Email label + field
                    const Text('Your Registered Email',
                        style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.sm),
                    AuthField(
                      controller: _emailController,
                      hint: 'Email',
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
            ),

            // ── Sticky button ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.sm,
                AppSpacing.screenPadding,
                AppSpacing.lg,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendOtp,
                  child: const Text('Send OTP Code',
                      style: AppTextStyles.button),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}
