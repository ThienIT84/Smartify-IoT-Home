import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/setup_scaffold.dart';
import 'setup_complete_screen.dart';

/// Step 4/4: Xác định vị trí nhà (map placeholder + địa chỉ).
class AddressDetailScreen extends StatefulWidget {
  final String country;
  final String homeName;
  final List<String> selectedRooms;

  const AddressDetailScreen({
    super.key,
    required this.country,
    required this.homeName,
    required this.selectedRooms,
  });

  @override
  State<AddressDetailScreen> createState() => _AddressDetailScreenState();
}

class _AddressDetailScreenState extends State<AddressDetailScreen> {
  final _addressController = TextEditingController(
    text: '701 Đường số 7, Quận 1, TP. Hồ Chí Minh',
  );

  void _continue() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SetupCompleteScreen(
          country: widget.country,
          homeName: widget.homeName,
          selectedRooms: widget.selectedRooms,
          address: _addressController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      currentStep: 4,
      totalSteps: 4,
      onContinue: _continue,
      onSkip: _continue,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + subtitle
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xl,
              AppSpacing.screenPadding,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SetupTitle(prefix: 'Đặt Vị trí ', highlight: 'Ngôi nhà'),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Ghim vị trí nhà để kích hoạt các tính năng dựa trên địa lý. Quyền riêng tư là ưu tiên của chúng tôi.',
                  style: AppTextStyles.subtitle,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Map placeholder
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                child: Stack(
                  children: [
                    // Map background
                    Container(
                      color: const Color(0xFFE8EAF0),
                      child: CustomPaint(
                        painter: _MapGridPainter(),
                        child: const SizedBox.expand(),
                      ),
                    ),

                    // Center pin
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withAlpha(80),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Map controls
                    Positioned(
                      right: AppSpacing.md,
                      top: AppSpacing.md,
                      child: Column(
                        children: [
                          _MapControlButton(icon: Icons.my_location),
                          const SizedBox(height: AppSpacing.sm),
                          _MapControlButton(icon: Icons.add),
                          const SizedBox(height: AppSpacing.sm),
                          _MapControlButton(icon: Icons.remove),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Address details section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Địa chỉ chi tiết', style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: AppColors.primary,
                      size: AppDimensions.iconMedium,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _addressController.text,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }
}

/// Vẽ lưới đường phố giả lập cho map placeholder.
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCDD0D8)
      ..strokeWidth = 1.5;

    // Horizontal roads
    for (double y = 0; y < size.height; y += size.height / 6) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Vertical roads
    for (double x = 0; x < size.width; x += size.width / 5) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Diagonal accent road
    final accentPaint = Paint()
      ..color = const Color(0xFFBFC3CC)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width * 0.6, size.height),
      accentPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.4, 0),
      Offset(size.width, size.height * 0.7),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;

  const _MapControlButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: AppColors.textSecondary, size: AppDimensions.iconSmall),
    );
  }
}
