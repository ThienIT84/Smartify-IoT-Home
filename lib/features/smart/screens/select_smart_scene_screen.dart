import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';

// Returns ConditionData? via Navigator.pop
class SelectSmartSceneScreen extends StatefulWidget {
  const SelectSmartSceneScreen({super.key});

  @override
  State<SelectSmartSceneScreen> createState() => _SelectSmartSceneScreenState();
}

class _SelectSmartSceneScreenState extends State<SelectSmartSceneScreen> {
  int _tab = 0; // 0=Automation, 1=Tap-to-Run
  int? _selectedIndex;

  static const _automations = [
    _SceneItem('Turn ON All the Lights', 'Start', null),
    _SceneItem('Go to Office', 'Stop', null),
    _SceneItem('Energy Saver Mode', 'Stop', null),
    _SceneItem('Work Mode Activate', 'Stop', null),
    _SceneItem('Movie Night Magic', 'Stop', null),
    _SceneItem('Guests Arriving', 'Stop', null),
    _SceneItem('Night Security', 'Stop', null),
  ];

  static const _tapToRuns = [
    _SceneItem('Bedtime Prep', 'Stop', Color(0xFF2196F3)),
    _SceneItem('Evening Chill', 'Stop', Color(0xFF66BB6A)),
    _SceneItem('Boost Productivity', 'Stop', Color(0xFF9C27B0)),
    _SceneItem('Get Energized', 'Stop', Color(0xFFEF5350)),
    _SceneItem('Home Office', 'Stop', Color(0xFF26C6DA)),
    _SceneItem('Reading Corner', 'Stop', Color(0xFF795548)),
    _SceneItem('Party Mode', 'Stop', Color(0xFFFF7043)),
  ];

  List<_SceneItem> get _current => _tab == 0 ? _automations : _tapToRuns;

  void _onOk() {
    if (_selectedIndex == null) return;
    final item = _current[_selectedIndex!];
    final isAuto = _tab == 0;
    Navigator.of(context).pop(
      ConditionData(
        icon: isAuto ? Icons.auto_awesome_outlined : Icons.wb_sunny_outlined,
        color: isAuto
            ? AppColors.primary
            : (item.color ?? const Color(0xFFFFB300)),
        label: item.name,
        sub: isAuto ? 'Automation: Enable' : 'Tap-to-Run: Execute',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Select Smart Scene', style: AppTextStyles.heading3),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: const Icon(
              Icons.more_vert,
              color: AppColors.textPrimary,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Tab switcher ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.sm,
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
                    onTap: () => setState(() {
                      _tab = 0;
                      _selectedIndex = null;
                    }),
                  ),
                  _TabBtn(
                    label: 'Tap-to-Run',
                    selected: _tab == 1,
                    onTap: () => setState(() {
                      _tab = 1;
                      _selectedIndex = null;
                    }),
                  ),
                ],
              ),
            ),
          ),

          // ── List ────────────────────────────────────────────────────────
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.xs,
              ),
              itemCount: _current.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) {
                final item = _current[i];
                final selected = _selectedIndex == i;
                if (_tab == 1) {
                  // Colored card for Tap-to-Run
                  return _ColoredSceneCard(
                    item: item,
                    selected: selected,
                    onTap: () => setState(() => _selectedIndex = i),
                  );
                }
                // White card for Automation
                return _WhiteSceneCard(
                  item: item,
                  selected: selected,
                  onTap: () => setState(() => _selectedIndex = i),
                );
              },
            ),
          ),

          // ── OK button ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _selectedIndex != null ? _onOk : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.border,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text('OK'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── White card (Automation tab) ─────────────────────────────────────────────

class _WhiteSceneCard extends StatelessWidget {
  final _SceneItem item;
  final bool selected;
  final VoidCallback onTap;

  const _WhiteSceneCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withAlpha(8),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.action, style: AppTextStyles.caption),
                ],
              ),
            ),
            _RadioCircle(selected: selected),
          ],
        ),
      ),
    );
  }
}

// ─── Colored card (Tap-to-Run tab) ───────────────────────────────────────────

class _ColoredSceneCard extends StatelessWidget {
  final _SceneItem item;
  final bool selected;
  final VoidCallback onTap;

  const _ColoredSceneCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = item.color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: selected ? Colors.white : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppTextStyles.label.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.action,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            _RadioCircle(selected: selected, light: true),
          ],
        ),
      ),
    );
  }
}

// ─── Radio circle ─────────────────────────────────────────────────────────────

class _RadioCircle extends StatelessWidget {
  final bool selected;
  final bool light;
  const _RadioCircle({required this.selected, this.light = false});

  @override
  Widget build(BuildContext context) {
    final borderColor = light
        ? Colors.white
        : (selected ? AppColors.primary : AppColors.border);
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.primary : Colors.transparent,
        border: Border.all(color: borderColor, width: 2),
      ),
      child: selected
          ? const Icon(Icons.check, color: Colors.white, size: 14)
          : null,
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
            style: AppTextStyles.buttonSmall.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _SceneItem {
  final String name;
  final String action;
  final Color? color;
  const _SceneItem(this.name, this.action, this.color);
}
