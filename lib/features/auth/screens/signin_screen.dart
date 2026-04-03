import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../auth_provider.dart';
import '../widgets/auth_widgets.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

/// Màn hình đăng nhập — "Welcome Back! 👋"
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;

  Future<void> _signIn() async {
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
      builder: (_) => const AuthLoadingDialog(label: 'Đang đăng nhập...'),
    );

    try {
      await AuthProvider.instance.signIn(email: email, password: password);
      if (mounted) {
        Navigator.of(context).pop();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
          (route) => false,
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

                    // Title + subtitle
                    const Text(
                      'Welcome Back! 👋',
                      style: AppTextStyles.heading1,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Your Smart Home, Your Rules.',
                      style: AppTextStyles.subtitle,
                    ),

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
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    // Remember me + Forgot password
                    Row(
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (v) =>
                                setState(() => _rememberMe = v ?? false),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _rememberMe = !_rememberMe),
                          child: const Text(
                            'Remember me',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          ),
                          child: Text(
                            'Forgot Password?',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Divider "or"
                    const AuthDivider(),

                    const SizedBox(height: AppSpacing.lg),

                    // Social buttons
                    const AuthSocialButton(
                      logo: GoogleLogo(),
                      label: 'Continue with Google',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const AuthSocialButton(
                      logo: Icon(Icons.apple, size: 28, color: AppColors.apple),
                      label: 'Continue with Apple',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const AuthSocialButton(
                      logo: FacebookLogo(),
                      label: 'Continue with Facebook',
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Sign up link
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const SignUpScreen(),
                          ),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: AppTextStyles.bodyMedium,
                            children: [
                              const TextSpan(text: 'Chưa có tài khoản?  '),
                              TextSpan(
                                text: 'Đăng ký',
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
                  ],
                ),
              ),
            ),

            // ── Sticky Sign in button ────────────────────────────────────────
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
                  onPressed: _isLoading ? null : _signIn,
                  child: const Text('Sign in', style: AppTextStyles.button),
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
