import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class CreateHomeScreen extends StatefulWidget {
  const CreateHomeScreen({super.key});

  @override
  State<CreateHomeScreen> createState() => _CreateHomeScreenState();
}

class _CreateHomeScreenState extends State<CreateHomeScreen> {
  final _nameCtrl = TextEditingController();
  String? _location;

  // Preset rooms with selected state
  final List<_RoomItem> _rooms = [
    _RoomItem('Living Room', selected: true),
    _RoomItem('Bedroom', selected: true),
    _RoomItem('Bathroom', selected: true),
    _RoomItem('Kitchen', selected: false),
    _RoomItem('Study Room', selected: true),
    _RoomItem('Dining Room', selected: false),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _addRoom() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _AddRoomSheet(
        onAdd: (name) {
          setState(() => _rooms.add(_RoomItem(name, selected: true)));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a home name')),
      );
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Create a Home',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textSecondary,
                size: AppDimensions.iconMedium),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  // ── Home info card ──────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Home Name',
                            style: AppTextStyles.label.copyWith(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _nameCtrl,
                          style: AppTextStyles.bodyLarge,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.inputFill,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMedium),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.md),
                          ),
                        ),
                        const Divider(
                            height: AppSpacing.lg + AppSpacing.sm,
                            color: AppColors.border),
                        // Location row
                        InkWell(
                          onTap: () =>
                              setState(() => _location = '701 7th Ave...'),
                          child: Row(
                            children: [
                              Text('Location',
                                  style: AppTextStyles.label.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500)),
                              const Spacer(),
                              if (_location != null)
                                Text(_location!,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 14)),
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(Icons.chevron_right,
                                  color: AppColors.textTertiary,
                                  size: AppDimensions.iconMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // ── Rooms card ──────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                    ),
                    child: Column(
                      children: [
                        // Add Room(s) header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md, AppSpacing.md,
                              AppSpacing.sm, AppSpacing.sm),
                          child: Row(
                            children: [
                              Text('Add Room(s)',
                                  style: AppTextStyles.label.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600)),
                              const Spacer(),
                              GestureDetector(
                                onTap: _addRoom,
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.add,
                                      color: Colors.white,
                                      size: AppDimensions.iconMedium),
                                ),
                              ),
                            ],
                          ),
                        ),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _rooms.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            thickness: 1,
                            indent: AppSpacing.md,
                            endIndent: AppSpacing.md,
                            color: AppColors.border,
                          ),
                          itemBuilder: (_, i) => _RoomCheckTile(
                            item: _rooms[i],
                            onToggle: () => setState(
                                () => _rooms[i].selected = !_rooms[i].selected),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),

          // ── Save button ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            child: SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text('Save', style: AppTextStyles.button),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Room item model ──────────────────────────────────────────────────────────

class _RoomItem {
  final String name;
  bool selected;
  _RoomItem(this.name, {required this.selected});
}

// ─── Room check tile ──────────────────────────────────────────────────────────

class _RoomCheckTile extends StatelessWidget {
  final _RoomItem item;
  final VoidCallback onToggle;
  const _RoomCheckTile({required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md + 2),
        child: Row(
          children: [
            Expanded(
              child: Text(item.name,
                  style: AppTextStyles.label
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            if (item.selected)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check,
                    color: Colors.white, size: 16),
              )
            else
              const SizedBox(width: 28, height: 28),
          ],
        ),
      ),
    );
  }
}

// ─── Add room bottom sheet ────────────────────────────────────────────────────

class _AddRoomSheet extends StatefulWidget {
  final ValueChanged<String> onAdd;
  const _AddRoomSheet({required this.onAdd});

  @override
  State<_AddRoomSheet> createState() => _AddRoomSheetState();
}

class _AddRoomSheetState extends State<_AddRoomSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text('Add Room',
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _ctrl,
            autofocus: true,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Room name',
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.md),
            ),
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
                    onPressed: () {
                      final name = _ctrl.text.trim();
                      if (name.isNotEmpty) widget.onAdd(name);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Add', style: AppTextStyles.button),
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
