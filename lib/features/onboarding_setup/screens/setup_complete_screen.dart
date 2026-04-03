import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../dashboard/screens/dashboard_screen.dart';

/// Màn hình hoàn tất setup — full screen (không phải Dialog).
class SetupCompleteScreen extends StatelessWidget {
  final String country;
  final String homeName;
  final List<String> selectedRooms;
  final String address;

  const SetupCompleteScreen({
    super.key,
    required this.country,
    required this.homeName,
    required this.selectedRooms,
    required this.address,
  });

  void _startApp(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(
        child: Column(
          children: [
            // Close button top-left
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: GestureDetector(
                  onTap: () => _startApp(context),
                  child: const Icon(
                    Icons.close,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconMedium,
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Success animation area
            _SuccessIcon(),

            const SizedBox(height: AppSpacing.xl),

            // Title
            const Text(
              'Hoàn tất!',
              style: AppTextStyles.heading1,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.md),

            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppTextStyles.bodyMedium,
                  children: [
                    const TextSpan(
                      text: 'Chúc mừng! Ngôi nhà của bạn đã sẵn sàng trở thành tổ ấm thông minh ',
                    ),
                    TextSpan(
                      text: 'SmartLife',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(
                      text: '. Hãy bắt đầu khám phá và quản lý không gian của bạn ngay thôi.',
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Bottom button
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
                  onPressed: () => _startApp(context),
                  child: const Text('Bắt đầu ngay'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated success icon với vòng tròn và dấu check.
class _SuccessIcon extends StatefulWidget {
  @override
  State<_SuccessIcon> createState() => _SuccessIconState();
}

class _SuccessIconState extends State<_SuccessIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring (light blue dots)
            ...List.generate(8, (i) {
              final angle = i * 3.14159 * 2 / 8;
              final r = 54.0;
              return Positioned(
                left: 60 + r * 0.85 * _cos(angle) - 4,
                top: 60 + r * 0.85 * _sin(angle) - 4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(120),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
            // Main circle
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.white,
                size: 44,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _cos(double angle) => (angle == 0)
      ? 1
      : (angle == 3.14159)
          ? -1
          : (angle < 3.14159 ? 1 : -1) *
              (1 - (angle % 3.14159) / (3.14159 / 2)).abs();

  double _sin(double angle) {
    // Simple approximation for 8 evenly spaced points
    const pts = [0.0, 0.707, 1.0, 0.707, 0.0, -0.707, -1.0, -0.707];
    final idx = ((angle / (3.14159 * 2)) * 8).round() % 8;
    return pts[idx];
  }
}
