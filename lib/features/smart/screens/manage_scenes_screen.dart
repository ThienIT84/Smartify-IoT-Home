import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

// ─── Data passed in from SmartScreen ─────────────────────────────────────────

class ManageScenesArgs {
  final List<String> automations;
  final List<String> tapToRuns;
  const ManageScenesArgs({required this.automations, required this.tapToRuns});
}

class ManageScenesResult {
  final List<String> automations;
  final List<String> tapToRuns;
  const ManageScenesResult({
    required this.automations,
    required this.tapToRuns,
  });
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class ManageScenesScreen extends StatefulWidget {
  final ManageScenesArgs args;
  const ManageScenesScreen({super.key, required this.args});

  @override
  State<ManageScenesScreen> createState() => _ManageScenesScreenState();
}

class _ManageScenesScreenState extends State<ManageScenesScreen> {
  int _tab = 0; // 0=Automation, 1=Tap-to-Run
  late List<String> _automations;
  late List<String> _tapToRuns;

  @override
  void initState() {
    super.initState();
    _automations = List.from(widget.args.automations);
    _tapToRuns = List.from(widget.args.tapToRuns);
  }

  List<String> get _current => _tab == 0 ? _automations : _tapToRuns;

  void _onDeleteTap(int index) async {
    final name = _current[index];
    final confirmed = await _showDeleteConfirm(name);
    if (confirmed == true && mounted) {
      setState(() {
        if (_tab == 0) {
          _automations.removeAt(index);
        } else {
          _tapToRuns.removeAt(index);
        }
      });
      if (mounted) await _showDeleteSuccess(name);
    }
  }

  Future<bool?> _showDeleteConfirm(String name) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withAlpha(100),
      builder: (_) => _DeleteConfirmSheet(name: name),
    );
  }

  Future<void> _showDeleteSuccess(String name) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeleteSuccessSheet(name: name),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (_, __) {},
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: GestureDetector(
            onTap: () => Navigator.of(context).pop(
              ManageScenesResult(
                automations: _automations,
                tapToRuns: _tapToRuns,
              ),
            ),
            child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
          title: const Text(
            'Manage Smart Scenes',
            style: AppTextStyles.heading3,
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Icon(
                Icons.more_vert,
                color: AppColors.textPrimary,
                size: AppDimensions.iconMedium,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // ── Tab switcher ─────────────────────────────────────────────
            Container(
              color: AppColors.backgroundWhite,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.sm,
                AppSpacing.screenPadding,
                AppSpacing.md,
              ),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Row(
                  children: [
                    _TabBtn(
                      label: 'Automation',
                      selected: _tab == 0,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _TabBtn(
                      label: 'Tap-to-Run',
                      selected: _tab == 1,
                      onTap: () => setState(() => _tab = 1),
                    ),
                  ],
                ),
              ),
            ),

            // ── List ─────────────────────────────────────────────────────
            Expanded(
              child: _current.isEmpty
                  ? Center(
                      child: Text(
                        'No scenes yet.',
                        style: AppTextStyles.caption,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.screenPadding),
                      itemCount: _current.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, i) => _SceneRow(
                        name: _current[i],
                        onDelete: () => _onDeleteTap(i),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Scene row ────────────────────────────────────────────────────────────────

class _SceneRow extends StatelessWidget {
  final String name;
  final VoidCallback onDelete;
  const _SceneRow({required this.name, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withAlpha(8),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Drag handle dots
          Icon(
            Icons.drag_indicator,
            color: AppColors.textTertiary,
            size: AppDimensions.iconMedium,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              name,
              style: AppTextStyles.label.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(
              Icons.delete_outline,
              color: AppColors.error,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tab button ───────────────────────────────────────────────────────────────

class _TabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Delete confirm bottom sheet ──────────────────────────────────────────────

class _DeleteConfirmSheet extends StatelessWidget {
  final String name;
  const _DeleteConfirmSheet({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Delete Smart Scene',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Are you sure you want to delete the scene\n"$name" ?',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    backgroundColor: AppColors.primaryLight,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusPill,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Cancel',
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusPill,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Yes, Delete',
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: Colors.white,
                    ),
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

// ─── Delete success bottom sheet ──────────────────────────────────────────────

class _DeleteSuccessSheet extends StatefulWidget {
  final String name;
  const _DeleteSuccessSheet({required this.name});

  @override
  State<_DeleteSuccessSheet> createState() => _DeleteSuccessSheetState();
}

class _DeleteSuccessSheetState extends State<_DeleteSuccessSheet> {
  @override
  void initState() {
    super.initState();
    // Auto-dismiss after 1.5s
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.xl,
        AppSpacing.screenPadding,
        AppSpacing.xl + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 32),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Scene "${widget.name}" successfully\ndeleted!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
