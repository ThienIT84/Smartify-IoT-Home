import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

// ─── Loading dialog ───────────────────────────────────────────────────────────

class AuthLoadingDialog extends StatelessWidget {
  final String label;
  const AuthLoadingDialog({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 240,
        padding: const EdgeInsets.symmetric(
            vertical: 40, horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.primaryFaint,
                strokeWidth: 3.5,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(label, style: AppTextStyles.bodyMedium),
          ],
        ),
      ),
    );
  }
}

// ─── Input field ──────────────────────────────────────────────────────────────

class AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(prefixIcon, size: AppDimensions.iconSmall),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

// ─── Divider "or" ─────────────────────────────────────────────────────────────

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.borderLight)),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('or', style: AppTextStyles.caption),
        ),
        const Expanded(child: Divider(color: AppColors.borderLight)),
      ],
    );
  }
}

// ─── Social button ────────────────────────────────────────────────────────────

class AuthSocialButton extends StatelessWidget {
  final Widget logo;
  final String label;
  final VoidCallback? onTap;

  const AuthSocialButton({
    super.key,
    required this.logo,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ??
          () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$label - Coming soon')),
              ),
      child: Container(
        width: double.infinity,
        height: AppDimensions.buttonHeight,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 28, height: 28, child: logo),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTextStyles.socialButton),
          ],
        ),
      ),
    );
  }
}

// ─── Google logo ──────────────────────────────────────────────────────────────

class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _GooglePainter());
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.44;

    final arcColors = [
      AppColors.error,
      AppColors.warning,
      const Color(0xFF34A853),
      AppColors.google,
    ];
    final starts = [-0.52, 1.05, 2.09, 3.67];
    final sweeps = [1.57, 1.05, 1.57, 1.57];

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.18
      ..strokeCap = StrokeCap.butt;

    for (int i = 0; i < 4; i++) {
      paint.color = arcColors[i];
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        starts[i], sweeps[i], false, paint,
      );
    }

    // White cutout
    canvas.drawRect(
      Rect.fromLTWH(cx, cy - size.height * 0.14,
          size.width * 0.46, size.height * 0.28),
      Paint()..color = AppColors.surface,
    );

    // Blue horizontal bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx, cy - size.height * 0.1,
            size.width * 0.44, size.height * 0.2),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.google,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── Facebook logo ────────────────────────────────────────────────────────────

class FacebookLogo extends StatelessWidget {
  const FacebookLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: AppColors.facebook,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text(
          'f',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
