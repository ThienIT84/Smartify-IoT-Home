import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';
import 'create_scene_screen.dart';
import 'automation_builder_screen.dart';
import 'logs_screen.dart';
import 'manage_scenes_screen.dart';

class SmartScreen extends StatefulWidget {
  const SmartScreen({super.key});

  @override
  State<SmartScreen> createState() => _SmartScreenState();
}

class _SmartScreenState extends State<SmartScreen> {
  int _selectedTab = 0; // 0=Automation, 1=Tap-to-Run

  // ── Mock data ─────────────────────────────────────────────────────────────
  final List<_AutomationItem> _automations = [
    _AutomationItem(
      title: 'Turn ON All the Lights',
      taskCount: 1,
      isEnabled: true,
      triggers: [_ChipData(Icons.access_time, const Color(0xFF4CAF50))],
      actions: [_ChipData(Icons.wb_sunny_outlined, const Color(0xFFFFB300))],
    ),
    _AutomationItem(
      title: 'Go to Office',
      taskCount: 2,
      isEnabled: true,
      triggers: [
        _ChipData(Icons.location_on_outlined, const Color(0xFFE53935)),
        _ChipData(Icons.access_time, const Color(0xFF4CAF50)),
      ],
      actions: [
        _ChipData(Icons.access_time, const Color(0xFF1565C0)),
        _ChipData(Icons.label_outline, const Color(0xFF00897B)),
      ],
    ),
    _AutomationItem(
      title: 'Energy Saver Mode',
      taskCount: 2,
      isEnabled: false,
      triggers: [_ChipData(Icons.devices_outlined, const Color(0xFF42A5F5))],
      actions: [
        _ChipData(Icons.security_outlined, const Color(0xFF7E57C2)),
        _ChipData(Icons.notifications_outlined, const Color(0xFFEF5350)),
      ],
    ),
    _AutomationItem(
      title: 'Work Mode Activate',
      taskCount: 1,
      isEnabled: true,
      triggers: [_ChipData(Icons.touch_app_outlined, const Color(0xFF42A5F5))],
      actions: [_ChipData(Icons.label_outline, const Color(0xFF546E7A))],
    ),
    _AutomationItem(
      title: 'Night Time Bliss',
      taskCount: 3,
      isEnabled: false,
      triggers: [_ChipData(Icons.nightlight_outlined, const Color(0xFF5C6BC0))],
      actions: [
        _ChipData(Icons.lightbulb_outline, const Color(0xFFFFB300)),
        _ChipData(Icons.thermostat_outlined, const Color(0xFF26A69A)),
      ],
    ),
  ];

  final List<_TapToRunItem> _tapToRuns = [
    _TapToRunItem(
      title: 'Bedtime Prep',
      icon: Icons.nightlight_outlined,
      color: const Color(0xFF2196F3),
      taskCount: 2,
    ),
    _TapToRunItem(
      title: 'Evening Chill',
      icon: Icons.wb_twilight_outlined,
      color: const Color(0xFF66BB6A),
      taskCount: 4,
    ),
    _TapToRunItem(
      title: 'Boost Productivity',
      icon: Icons.trending_up_outlined,
      color: const Color(0xFF9C27B0),
      taskCount: 1,
    ),
    _TapToRunItem(
      title: 'Get Energized',
      icon: Icons.local_fire_department_outlined,
      color: const Color(0xFFEF5350),
      taskCount: 3,
    ),
    _TapToRunItem(
      title: 'Home Office',
      icon: Icons.home_outlined,
      color: const Color(0xFF26C6DA),
      taskCount: 2,
    ),
    _TapToRunItem(
      title: 'Reading Corner',
      icon: Icons.menu_book_outlined,
      color: const Color(0xFF795548),
      taskCount: 4,
    ),
    _TapToRunItem(
      title: 'Outdoor Party',
      icon: Icons.celebration_outlined,
      color: const Color(0xFF607D8B),
      taskCount: 3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                0,
              ),
              child: Row(
                children: [
                  Text(
                    'Smart',
                    style: AppTextStyles.heading2.copyWith(fontSize: 22),
                  ),
                  const Spacer(),
                  // Logs button
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LogsScreen()),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Manage scenes button
                  GestureDetector(
                    onTap: () => _openManageScenes(context),
                    child: Icon(
                      Icons.grid_view_outlined,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Tab switcher ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Row(
                  children: [
                    _TabButton(
                      label: 'Automation',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    _TabButton(
                      label: 'Tap-to-Run',
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Content ──────────────────────────────────────────────────────
            Expanded(
              child: _selectedTab == 0
                  ? _AutomationList(
                      items: _automations,
                      onToggle: (i, v) => setState(
                        () => _automations[i] = _automations[i].copyWith(
                          isEnabled: v,
                        ),
                      ),
                    )
                  : _TapToRunGrid(items: _tapToRuns),
            ),
          ],
        ),
      ),

      // ── FAB ──────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.primary,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SheetOption(
              icon: Icons.auto_awesome_outlined,
              label: 'Create Automation',
              subtitle: 'Trigger actions automatically',
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.of(context)
                    .push<AutomationResult>(
                      MaterialPageRoute(
                        builder: (_) => const CreateSceneScreen(),
                      ),
                    );
                if (result != null && mounted) {
                  _addAutomationFromResult(result);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _SheetOption(
              icon: Icons.touch_app_outlined,
              label: 'Create Tap-to-Run',
              subtitle: 'Run a scene manually',
              onTap: () async {
                Navigator.pop(context);
                final result = await Navigator.of(context)
                    .push<AutomationResult>(
                      MaterialPageRoute(
                        builder: (_) =>
                            const AutomationBuilderScreen(isTapToRun: true),
                      ),
                    );
                if (result != null && mounted) {
                  _addAutomationFromResult(result);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Future<void> _openManageScenes(BuildContext context) async {
    final automationNames = _automations.map((a) => a.title).toList();
    final tapToRunNames = _tapToRuns.map((t) => t.title).toList();

    final result = await Navigator.of(context).push<ManageScenesResult>(
      MaterialPageRoute(
        builder: (_) => ManageScenesScreen(
          args: ManageScenesArgs(
            automations: automationNames,
            tapToRuns: tapToRunNames,
          ),
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        // Remove automations that were deleted
        _automations.removeWhere((a) => !result.automations.contains(a.title));
        // Remove tap-to-runs that were deleted
        _tapToRuns.removeWhere((t) => !result.tapToRuns.contains(t.title));
      });
    }
  }

  void _addAutomationFromResult(AutomationResult result) {
    if (result.isTapToRun) {
      setState(() {
        _tapToRuns.insert(
          0,
          _TapToRunItem(
            title: result.name,
            icon: result.styleIcon,
            color: result.styleColor,
            taskCount: result.tasks.length,
          ),
        );
        _selectedTab = 1; // switch to Tap-to-Run tab
      });
    } else {
      final triggers = result.conditions
          .map((c) => _ChipData(c.icon, c.color))
          .toList();
      final actions = result.tasks
          .map((t) => _ChipData(t.icon, t.color))
          .toList();
      setState(() {
        _automations.insert(
          0,
          _AutomationItem(
            title: result.name,
            taskCount: result.tasks.length,
            isEnabled: true,
            triggers: triggers.isNotEmpty
                ? triggers
                : [_ChipData(Icons.auto_awesome_outlined, AppColors.primary)],
            actions: actions.isNotEmpty
                ? actions
                : [_ChipData(Icons.devices_outlined, const Color(0xFF42A5F5))],
          ),
        );
        _selectedTab = 0; // switch to Automation tab
      });
    }
  }
}

// ─── Tab button ───────────────────────────────────────────────────────────────

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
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

// ─── Automation list ──────────────────────────────────────────────────────────

class _AutomationList extends StatelessWidget {
  final List<_AutomationItem> items;
  final void Function(int index, bool value) onToggle;

  const _AutomationList({required this.items, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.xs,
      ),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) =>
          _AutomationCard(item: items[i], onToggle: (v) => onToggle(i, v)),
    );
  }
}

class _AutomationCard extends StatelessWidget {
  final _AutomationItem item;
  final ValueChanged<bool> onToggle;

  const _AutomationCard({required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTextStyles.label.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.taskCount} ${item.taskCount == 1 ? 'task' : 'tasks'}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Chips + toggle row
          Row(
            children: [
              // Trigger chips
              ...item.triggers.map((c) => _IconChip(data: c)),
              // Arrow
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.arrow_forward,
                  color: AppColors.textTertiary,
                  size: 16,
                ),
              ),
              // Action chips
              ...item.actions.map((c) => _IconChip(data: c)),
              const Spacer(),
              // Toggle
              Switch(
                value: item.isEnabled,
                onChanged: onToggle,
                activeColor: AppColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconChip extends StatelessWidget {
  final _ChipData data;

  const _IconChip({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: data.color.withAlpha(30),
        shape: BoxShape.circle,
      ),
      child: data.icon == Icons.lightbulb_outline
          ? const Center(child: SmartBulbIllustration(isOn: true, size: 18))
          : Icon(data.icon, color: data.color, size: 16),
    );
  }
}

// ─── Tap-to-Run grid ──────────────────────────────────────────────────────────

class _TapToRunGrid extends StatelessWidget {
  final List<_TapToRunItem> items;

  const _TapToRunGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.xs,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.95,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _TapToRunCard(item: items[i]),
    );
  }
}

class _TapToRunCard extends StatelessWidget {
  final _TapToRunItem item;

  const _TapToRunCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          color: item.color,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: icon circle + arrow ──────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(50),
                    shape: BoxShape.circle,
                  ),
                  child: item.icon == Icons.lightbulb_outline
                      ? const Center(
                          child: SmartBulbIllustration(isOn: true, size: 22),
                        )
                      : Icon(item.icon, color: Colors.white, size: 22),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, color: Colors.white, size: 22),
              ],
            ),

            const Spacer(),

            // ── Bottom: title + task count ────────────────────────────
            Text(
              item.title,
              style: AppTextStyles.label.copyWith(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              '${item.taskCount} ${item.taskCount == 1 ? 'task' : 'tasks'}',
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withAlpha(200),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bottom sheet option ──────────────────────────────────────────────────────

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: AppDimensions.iconMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.label),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: AppDimensions.iconMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data models ──────────────────────────────────────────────────────────────

class _ChipData {
  final IconData icon;
  final Color color;
  const _ChipData(this.icon, this.color);
}

class _AutomationItem {
  final String title;
  final int taskCount;
  final bool isEnabled;
  final List<_ChipData> triggers;
  final List<_ChipData> actions;

  const _AutomationItem({
    required this.title,
    required this.taskCount,
    required this.isEnabled,
    required this.triggers,
    required this.actions,
  });

  _AutomationItem copyWith({bool? isEnabled}) => _AutomationItem(
    title: title,
    taskCount: taskCount,
    isEnabled: isEnabled ?? this.isEnabled,
    triggers: triggers,
    actions: actions,
  );
}

class _TapToRunItem {
  final String title;
  final IconData icon;
  final Color color;
  final int taskCount;
  const _TapToRunItem({
    required this.title,
    required this.icon,
    required this.color,
    this.taskCount = 1,
  });
}
