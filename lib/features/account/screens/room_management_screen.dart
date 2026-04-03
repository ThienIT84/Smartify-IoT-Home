import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'manage_rooms_screen.dart';

class RoomManagementScreen extends StatefulWidget {
  final List<String> rooms;
  const RoomManagementScreen({super.key, required this.rooms});

  @override
  State<RoomManagementScreen> createState() => _RoomManagementScreenState();
}

class _RoomManagementScreenState extends State<RoomManagementScreen> {
  late final List<String> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = List.from(widget.rooms);
  }

  void _showAddRoomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _RoomNameSheet(
        title: 'Add Room',
        initialName: '',
        onSave: (name) {
          setState(() => _rooms.add(name));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditRoomSheet(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _RoomNameSheet(
        title: 'Edit Room',
        initialName: _rooms[index],
        onSave: (name) {
          setState(() => _rooms[index] = name);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Pass updated rooms back when navigating back
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) Navigator.of(context);
      },
      child: Scaffold(
        
        appBar: AppBar(
          
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back,
                color: AppColors.textPrimary, size: AppDimensions.iconMedium),
            onPressed: () => Navigator.pop(context, _rooms),
          ),
          title: Text('Room Management',
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.grid_view_rounded,
                  color: AppColors.textSecondary,
                  size: AppDimensions.iconMedium),
              onPressed: () async {
                final updated = await Navigator.push<List<String>>(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ManageRoomsScreen(rooms: _rooms)),
                );
                if (updated != null) {
                  setState(() {
                    _rooms
                      ..clear()
                      ..addAll(updated);
                  });
                }
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              // ── Room list card ────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                child: _rooms.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Center(
                          child: Text('No rooms yet',
                              style: AppTextStyles.bodyMedium),
                        ),
                      )
                    : ListView.separated(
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
                        itemBuilder: (_, i) => _RoomTile(
                          name: _rooms[i],
                          onTap: () => _showEditRoomSheet(i),
                        ),
                      ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Add Room button ───────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: OutlinedButton(
                  onPressed: _showAddRoomSheet,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                        color: AppColors.primary,
                        width: AppDimensions.cardBorderWidth),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill),
                    ),
                  ),
                  child: Text('Add Room',
                      style: AppTextStyles.button
                          .copyWith(color: AppColors.primary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Room tile ────────────────────────────────────────────────────────────────

class _RoomTile extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _RoomTile({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md + 2),
        child: Row(
          children: [
            Expanded(
              child: Text(name,
                  style: AppTextStyles.label
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium),
          ],
        ),
      ),
    );
  }
}

// ─── Room name bottom sheet ───────────────────────────────────────────────────

class _RoomNameSheet extends StatefulWidget {
  final String title;
  final String initialName;
  final ValueChanged<String> onSave;
  const _RoomNameSheet(
      {required this.title,
      required this.initialName,
      required this.onSave});

  @override
  State<_RoomNameSheet> createState() => _RoomNameSheetState();
}

class _RoomNameSheetState extends State<_RoomNameSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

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
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(widget.title,
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _ctrl,
            autofocus: true,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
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
                      if (name.isNotEmpty) widget.onSave(name);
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
                    child: Text('Save', style: AppTextStyles.button),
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
