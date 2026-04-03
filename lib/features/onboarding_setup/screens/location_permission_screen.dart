import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'address_detail_screen.dart';

/// Dialog: Yêu cầu quyền vị trí (hiển thị trên nền mờ của RoomSelectionScreen).
class LocationPermissionScreen extends StatelessWidget {
  final String country;
  final String homeName;
  final List<String> selectedRooms;

  const LocationPermissionScreen({
    super.key,
    required this.country,
    required this.homeName,
    required this.selectedRooms,
  });

  void _proceed(BuildContext context) {
    Navigator.of(context).pop(); // đóng dialog
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddressDetailScreen(
          country: country,
          homeName: homeName,
          selectedRooms: selectedRooms,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Location icon circle
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 40,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            const Text('Bật Vị trí', style: AppTextStyles.heading3),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Vui lòng kích hoạt tính năng vị trí để chúng tôi có thể tìm thấy địa chỉ nhà bạn chính xác hơn.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.xl),

            // Enable button
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: () => _proceed(context),
                child: const Text('Bật Vị trí'),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // Not now
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeightSmall,
              child: TextButton(
                onPressed: () => _proceed(context),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: AppColors.primaryFaint,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text(
                  'Để sau',
                  style: AppTextStyles.button.copyWith(color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
