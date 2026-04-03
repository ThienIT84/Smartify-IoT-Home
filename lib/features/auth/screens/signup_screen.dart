import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../auth_provider.dart';
import '../widgets/auth_widgets.dart';
import 'signin_screen.dart';
import '../../onboarding_setup/screens/country_selection_screen.dart';

/// Màn hình đăng ký — "Join Smartify Today"
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  Future<void> _signUp() async {
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đồng ý với điều khoản')),
      );
      return;
    }
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ thông tin')),
      );
      return;
    }

    setState(() => _isLoading = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.textSecondary.withAlpha(140),
      builder: (_) => const AuthLoadingDialog(label: 'Đang đăng ký...'),
    );

    try {
      await AuthProvider.instance.signUp(email: email, password: password);
      if (mounted) {
        Navigator.of(context).pop();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CountrySelectionScreen()),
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
                      child: const Icon(Icons.arrow_back,
                          color: AppColors.textPrimary,
                          size: AppDimensions.iconMedium),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Title + person icon
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text('Join Smartify Today',
                              style: AppTextStyles.heading1),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Icon(Icons.person,
                            size: AppDimensions.iconLarge,
                            color: AppColors.iconPerson),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text('Your Gateway to Smart Living.',
                        style: AppTextStyles.subtitle),

                    const SizedBox(height: AppSpacing.xl),

                    // Email
                    const Text('Email', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.sm),
                    AuthField(
                      controller: _emailController,
                      hint: 'Email',
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Password
                    const Text('Password', style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.sm),
                    AuthField(
                      controller: _passwordController,
                      hint: 'Password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.remove_red_eye_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.textTertiary,
                          size: AppDimensions.iconSmall,
                        ),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Terms checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: _agreeToTerms,
                            onChanged: (v) =>
                                setState(() => _agreeToTerms = v ?? false),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(
                                () => _agreeToTerms = !_agreeToTerms),
                            child: RichText(
                              text: TextSpan(
                                style: AppTextStyles.bodyMedium,
                                children: [
                                  const TextSpan(text: 'I agree to Smartify '),
                                  TextSpan(
                                    text: 'Terms & Conditions',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Already have account
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => const SignInScreen()),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: AppTextStyles.bodyMedium,
                            children: [
                              const TextSpan(
                                  text: 'Already have an account?  '),
                              TextSpan(
                                text: 'Sign in',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Divider "or"
                    const AuthDivider(),

                    const SizedBox(height: AppSpacing.lg),

                    // Social buttons
                    const AuthSocialButton(
                        logo: GoogleLogo(),
                        label: 'Continue with Google'),
                    const SizedBox(height: AppSpacing.md),
                    const AuthSocialButton(
                        logo: Icon(Icons.apple,
                            size: 28, color: AppColors.apple),
                        label: 'Continue with Apple'),
                    const SizedBox(height: AppSpacing.md),
                    const AuthSocialButton(
                        logo: FacebookLogo(),
                        label: 'Continue with Facebook'),

                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),

            // ── Sticky Sign up button ────────────────────────────────────────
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
                  onPressed: _isLoading ? null : _signUp,
                  child: const Text('Sign up', style: AppTextStyles.button),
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
    _passwordController.dispose();
    super.dispose();
  }
}
