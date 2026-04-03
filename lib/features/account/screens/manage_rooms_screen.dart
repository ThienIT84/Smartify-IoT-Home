import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class ManageRoomsScreen extends StatefulWidget {
  final List<String> rooms;
  const ManageRoomsScreen({super.key, required this.rooms});

  @override
  State<ManageRoomsScreen> createState() => _ManageRoomsScreenState();
}

class _ManageRoomsScreenState extends State<ManageRoomsScreen> {
  late final List<String> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = List.from(widget.rooms);
  }

  void _showDeleteConfirm(String roomName, int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _DeleteConfirmSheet(
        roomName: roomName,
        onConfirm: () {
          Navigator.pop(context); // close confirm sheet
          setState(() => _rooms.removeAt(index));
          _showDeleteSuccess(roomName);
        },
      ),
    );
  }

  void _showDeleteSuccess(String roomName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _DeleteSuccessSheet(roomName: roomName),
    );
    // Auto-dismiss after 1.8s
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) Navigator.of(context, rootNavigator: false).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context, _rooms),
        ),
        title: Text('Manage Rooms',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: _rooms.isEmpty
          ? Center(
              child: Text('No rooms to manage',
                  style: AppTextStyles.bodyMedium))
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _rooms.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => _ManageRoomTile(
                name: _rooms[i],
                onDelete: () => _showDeleteConfirm(_rooms[i], i),
              ),
            ),
    );
  }
}

// ─── Manage room tile ─────────────────────────────────────────────────────────

class _ManageRoomTile extends StatelessWidget {
  final String name;
  final VoidCallback onDelete;
  const _ManageRoomTile({required this.name, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md + 2),
        child: Row(
          children: [
            // Drag handle dots
            Icon(Icons.drag_indicator,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(name,
                  style: AppTextStyles.label
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            // Delete button
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline,
                  color: Color(0xFFEF5350), size: AppDimensions.iconMedium),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Delete confirm bottom sheet ─────────────────────────────────────────────

class _DeleteConfirmSheet extends StatelessWidget {
  final String roomName;
  final VoidCallback onConfirm;
  const _DeleteConfirmSheet(
      {required this.roomName, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Text('Delete Room',
              style: AppTextStyles.heading3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error)),

          const SizedBox(height: AppSpacing.md),

          Text(
            'Are you sure you want to delete the Room\n"$roomName" ?',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge
                .copyWith(fontWeight: FontWeight.w600, fontSize: 15),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'All devices paired and associated with this room will\nbe unpaired after this action.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary, fontSize: 13),
          ),

          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      backgroundColor: AppColors.primaryLight,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Cancel',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.primary)),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Yes, Delete', style: AppTextStyles.button),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Delete success bottom sheet ─────────────────────────────────────────────

class _DeleteSuccessSheet extends StatelessWidget {
  final String roomName;
  const _DeleteSuccessSheet({required this.roomName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Check circle
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check,
                color: Colors.white, size: AppDimensions.iconLarge),
          ),

          const SizedBox(height: AppSpacing.lg),

          Text(
            'The Room "$roomName" has been\nsuccessfully deleted!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge
                .copyWith(fontSize: 15, fontWeight: FontWeight.w500),
          ),

          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
