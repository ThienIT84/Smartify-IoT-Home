import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../auth_provider.dart';
import '../widgets/auth_widgets.dart';
import 'password_changed_screen.dart';

/// Bước 3: Tạo mật khẩu mới.
class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  Future<void> _save() async {
    final newPw = _newPasswordController.text.trim();
    final confirmPw = _confirmPasswordController.text.trim();

    if (newPw.isEmpty || confirmPw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ thông tin')),
      );
      return;
    }
    if (newPw != confirmPw) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu xác nhận không khớp')),
      );
      return;
    }
    if (newPw.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mật khẩu phải có ít nhất 6 ký tự')),
      );
      return;
    }

    setState(() => _isLoading = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.textSecondary.withAlpha(140),
      builder: (_) =>
          const AuthLoadingDialog(label: 'Đang cập nhật mật khẩu...'),
    );

    try {
      await AuthProvider.instance.updatePassword(newPassword: newPw);
      if (mounted) {
        Navigator.of(context).pop(); // close dialog
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const PasswordChangedScreen()),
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

                    // Title
                    const Text('Secure Your Account 🔒',
                        style: AppTextStyles.heading1),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Almost there! Create a new password for your Smartify account to keep it secure. Remember to choose a strong and unique password.',
                      style: AppTextStyles.subtitle,
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // New password
                    const Text('New Password', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.sm),
                    AuthField(
                      controller: _newPasswordController,
                      hint: 'Password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureNew,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNew
                              ? Icons.remove_red_eye_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textTertiary,
                          size: AppDimensions.iconSmall,
                        ),
                        onPressed: () =>
                            setState(() => _obscureNew = !_obscureNew),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Confirm password
                    const Text('Confirm New Password',
                        style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.sm),
                    AuthField(
                      controller: _confirmPasswordController,
                      hint: 'Password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.remove_red_eye_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textTertiary,
                          size: AppDimensions.iconSmall,
                        ),
                        onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm),
                      ),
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
                  onPressed: _isLoading ? null : _save,
                  child: const Text('Save New Password',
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
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
