import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'signin_screen.dart';

/// Bước 4: Thông báo đổi mật khẩu thành công — "You're All Set!"
class PasswordChangedScreen extends StatelessWidget {
  const PasswordChangedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            // ── Illustration ─────────────────────────────────────────────────
            const _PhoneIllustration(),

            const SizedBox(height: AppSpacing.xxl),

            // Title
            const Text(
              "You're All Set!",
              style: AppTextStyles.heading1,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                'Your password has been successfully changed.',
                style: AppTextStyles.subtitle,
                textAlign: TextAlign.center,
              ),
            ),

            const Spacer(flex: 3),

            // ── Go to Homepage button ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                0,
                AppSpacing.screenPadding,
                AppSpacing.lg,
              ),
              child: SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const SignInScreen()),
                    (route) => false,
                  ),
                  child: const Text('Go to Homepage',
                      style: AppTextStyles.button),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Phone illustration ───────────────────────────────────────────────────────

class _PhoneIllustration extends StatelessWidget {
  const _PhoneIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 140,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(64, 100),
          painter: _PhonePainter(),
        ),
      ),
    );
  }
}

class _PhonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Phone body
    final bodyPaint = Paint()..color = Colors.white;
    final bodyRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(12),
    );
    canvas.drawRRect(bodyRRect, bodyPaint);

    // Screen area (light blue tint)
    final screenPaint = Paint()
      ..color = AppColors.primaryLight;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.84, h * 0.72),
        const Radius.circular(6),
      ),
      screenPaint,
    );

    // Notch / dynamic island
    final notchPaint = Paint()..color = AppColors.border;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.3, h * 0.03, w * 0.4, h * 0.05),
        const Radius.circular(4),
      ),
      notchPaint,
    );

    // Person icon on screen
    final iconPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    // Head circle
    final headCx = w / 2;
    final headCy = h * 0.38;
    canvas.drawCircle(Offset(headCx, headCy), w * 0.14, iconPaint);

    // Body arc
    final bodyPath = Path()
      ..moveTo(headCx - w * 0.22, h * 0.72)
      ..quadraticBezierTo(
          headCx, h * 0.52, headCx + w * 0.22, h * 0.72);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.08
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
