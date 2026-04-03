import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/setup_scaffold.dart';
import 'location_permission_screen.dart';

/// Step 3/4: Chọn phòng.
class RoomSelectionScreen extends StatefulWidget {
  final String country;
  final String homeName;

  const RoomSelectionScreen({
    super.key,
    required this.country,
    required this.homeName,
  });

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  final List<_RoomItem> _rooms = [
    _RoomItem('Phòng khách', Icons.weekend_outlined, selected: true),
    _RoomItem('Phòng ngủ', Icons.bed_outlined, selected: true),
    _RoomItem('Phòng tắm', Icons.bathtub_outlined),
    _RoomItem('Nhà bếp', Icons.soup_kitchen_outlined, selected: true),
    _RoomItem('Phòng học', Icons.school_outlined),
    _RoomItem('Phòng ăn', Icons.restaurant_outlined, selected: true),
    _RoomItem('Sân sau', Icons.park_outlined, selected: true),
    _RoomItem('Thêm phòng', Icons.add_circle_outline, isAdd: true),
  ];

  void _toggle(int index) {
    if (_rooms[index].isAdd) return;
    setState(() => _rooms[index].selected = !_rooms[index].selected);
  }

  void _continue() {
    final selected = _rooms
        .where((r) => r.selected && !r.isAdd)
        .map((r) => r.name)
        .toList();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => LocationPermissionScreen(
        country: widget.country,
        homeName: widget.homeName,
        selectedRooms: selected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      currentStep: 3,
      totalSteps: 4,
      onContinue: _continue,
      onSkip: _continue,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.xl,
          AppSpacing.screenPadding,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SetupTitle(prefix: 'Thêm ', highlight: 'Phòng'),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Chọn các phòng trong nhà của bạn. Đừng lo, bạn luôn có thể thêm sau.',
              style: AppTextStyles.subtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.15,
              ),
              itemCount: _rooms.length,
              itemBuilder: (_, i) => _RoomCard(
                item: _rooms[i],
                onTap: () => _toggle(i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomItem {
  final String name;
  final IconData icon;
  bool selected;
  final bool isAdd;

  _RoomItem(this.name, this.icon, {this.selected = false, this.isAdd = false});
}

class _RoomCard extends StatelessWidget {
  final _RoomItem item;
  final VoidCallback onTap;

  const _RoomCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = item.selected && !item.isAdd;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isSelected ? AppColors.borderActive : AppColors.border,
            width: isSelected
                ? AppDimensions.cardBorderWidthActive
                : AppDimensions.cardBorderWidth,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.icon,
                    size: AppDimensions.iconLarge + 4,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.name,
                    style: AppTextStyles.label.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: Container(
                  width: AppDimensions.iconMedium,
                  height: AppDimensions.iconMedium,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: AppDimensions.iconSmall,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
