import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'weather_condition_screen.dart';
import 'location_condition_screens.dart';
import 'schedule_condition_screens.dart';
import 'add_task_sheet.dart';

// ─── Shared condition model ───────────────────────────────────────────────────

class ConditionData {
  final IconData icon;
  final Color color;
  final String label;
  final String sub;

  const ConditionData({
    required this.icon,
    required this.color,
    required this.label,
    required this.sub,
  });
}

// ─── Result returned to SmartScreen after saving ──────────────────────────────

class AutomationResult {
  final String name;
  final List<ConditionData> conditions;
  final List<ConditionData> tasks;
  final bool isTapToRun;
  final Color styleColor;
  final IconData styleIcon;

  const AutomationResult({
    required this.name,
    required this.conditions,
    required this.tasks,
    this.isTapToRun = false,
    this.styleColor = AppColors.primary,
    this.styleIcon = Icons.label_outline,
  });
}

// ─── Create Scene screen ──────────────────────────────────────────────────────

class AutomationBuilderScreen extends StatefulWidget {
  final ConditionData? initialCondition;
  final bool isTapToRun;
  const AutomationBuilderScreen({
    super.key,
    this.initialCondition,
    this.isTapToRun = false,
  });

  @override
  State<AutomationBuilderScreen> createState() =>
      _AutomationBuilderScreenState();
}

class _AutomationBuilderScreenState extends State<AutomationBuilderScreen> {
  int _logicIndex = 0;
  late final List<ConditionData> _conditions;
  final List<ConditionData> _tasks = [];

  // Style state
  Color _styleColor = AppColors.primary;
  IconData _styleIcon = Icons.label_outline;

  @override
  void initState() {
    super.initState();
    _conditions = widget.initialCondition != null
        ? [widget.initialCondition!]
        : [];
  }

  static const _logicOptions = [
    'When any condition is met',
    'When all conditions are met',
  ];

  Future<void> _onSave(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimensions.radiusXLarge),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Scene Name',
                style: AppTextStyles.heading3.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g. Turn on the AC',
                  hintStyle: AppTextStyles.caption,
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      Navigator.of(ctx).pop(text);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusPill,
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (name != null && mounted) {
      Navigator.of(context).pop(
        AutomationResult(
          name: name,
          conditions: List.unmodifiable(_conditions),
          tasks: List.unmodifiable(_tasks),
          isTapToRun: widget.isTapToRun,
          styleColor: _styleColor,
          styleIcon: _styleIcon,
        ),
      );
    }
  }

  Future<void> _openStyleSheet() async {
    final result = await showModalBottomSheet<_StyleResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _StyleSheet(initialColor: _styleColor, initialIcon: _styleIcon),
    );
    if (result != null && mounted) {
      setState(() {
        _styleColor = result.color;
        _styleIcon = result.icon;
      });
    }
  }

  void _openAddCondition() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddConditionSheet(
        onConditionSelected: (c) {
          setState(() => _conditions.add(c));
        },
      ),
    );
  }

  Future<void> _openAddTask() async {
    final task = await showModalBottomSheet<ConditionData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTaskSheet(),
    );
    if (task != null && mounted) {
      setState(() => _tasks.add(task));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Create Scene', style: AppTextStyles.heading3),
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  // ── IF card (hidden for Tap-to-Run) ──────────────────────
                  if (!widget.isTapToRun) ...[
                    _SectionCard(
                      header: _IfHeader(
                        logicLabel: _logicOptions[_logicIndex],
                        onLogicTap: () => _showLogicPicker(),
                        onAddTap: _openAddCondition,
                      ),
                      children: _conditions.isEmpty
                          ? [
                              Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Text(
                                  'No conditions yet. Tap + to add.',
                                  style: AppTextStyles.caption,
                                ),
                              ),
                            ]
                          : _conditions.asMap().entries.map((e) {
                              final i = e.key;
                              final c = e.value;
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      thickness: 1,
                                      indent: 56,
                                      color: AppColors.border,
                                    ),
                                  _ConditionRow(
                                    icon: c.icon,
                                    color: c.color,
                                    label: c.label,
                                    sub: c.sub,
                                    onRemove: () =>
                                        setState(() => _conditions.removeAt(i)),
                                  ),
                                ],
                              );
                            }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _SectionCard(
                    header: _ThenHeader(onAddTap: _openAddTask),
                    children: [
                      if (_tasks.isEmpty)
                        _AddTaskButton(onTap: _openAddTask)
                      else ...[
                        ..._tasks.asMap().entries.map((e) {
                          final i = e.key;
                          final t = e.value;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (i > 0)
                                const Divider(
                                  height: 1,
                                  thickness: 1,
                                  indent: 56,
                                  color: AppColors.border,
                                ),
                              _ConditionRow(
                                icon: t.icon,
                                color: t.color,
                                label: t.label,
                                sub: t.sub,
                                onRemove: () =>
                                    setState(() => _tasks.removeAt(i)),
                              ),
                            ],
                          );
                        }),
                        _AddTaskButton(onTap: _openAddTask),
                      ],
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // ── Style card (Tap-to-Run only) ──────────────────────────
                  if (widget.isTapToRun)
                    GestureDetector(
                      onTap: _openStyleSheet,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusLarge,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(8),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Style',
                              style: AppTextStyles.label.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _styleColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _styleIcon,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.textTertiary,
                              size: AppDimensions.iconMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Save ──────────────────────────────────────────────────────────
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
                onPressed: () => _onSave(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text('Save'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogicPicker() {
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
            ...List.generate(_logicOptions.length, (i) {
              final selected = _logicIndex == i;
              return ListTile(
                onTap: () {
                  setState(() => _logicIndex = i);
                  Navigator.pop(context);
                },
                title: Text(
                  _logicOptions[i],
                  style: AppTextStyles.label.copyWith(
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                trailing: selected
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
              );
            }),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

// ─── Add Condition bottom sheet ───────────────────────────────────────────────

class _AddConditionSheet extends StatelessWidget {
  final ValueChanged<ConditionData> onConditionSelected;

  const _AddConditionSheet({required this.onConditionSelected});

  @override
  Widget build(BuildContext context) {
    final items = [
      _SheetItem(
        Icons.touch_app_outlined,
        const Color(0xFF4D6CFF),
        'Tap-to-Run',
        false,
        true,
      ),
      _SheetItem(
        Icons.wb_sunny_outlined,
        const Color(0xFFFFB300),
        'When Weather Changes',
        true,
        false,
      ),
      _SheetItem(
        Icons.location_on_outlined,
        const Color(0xFFE53935),
        'When Location Changes',
        true,
        false,
      ),
      _SheetItem(
        Icons.access_time,
        const Color(0xFF4CAF50),
        'Schedule Time',
        true,
        false,
      ),
      _SheetItem(
        Icons.devices_outlined,
        const Color(0xFF42A5F5),
        'When Device Status Changes',
        true,
        false,
      ),
      _SheetItem(
        Icons.security_outlined,
        const Color(0xFF7E57C2),
        'Change Arm Mode',
        true,
        false,
      ),
      _SheetItem(
        Icons.alarm_outlined,
        const Color(0xFFE53935),
        'When Alarm Triggered',
        true,
        false,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.md),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Add Condition',
            style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, thickness: 1, color: AppColors.border),
            itemBuilder: (ctx, i) {
              final item = items[i];
              return InkWell(
                onTap: () async {
                  if (item.label == 'When Weather Changes') {
                    final condition = await Navigator.of(ctx)
                        .push<ConditionData>(
                          MaterialPageRoute(
                            builder: (_) => const WeatherConditionForBuilder(),
                          ),
                        );
                    if (condition != null) {
                      onConditionSelected(condition);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  } else if (item.label == 'When Location Changes') {
                    final condition = await Navigator.of(ctx)
                        .push<ConditionData>(
                          MaterialPageRoute(
                            builder: (_) => const LocationConditionForBuilder(),
                          ),
                        );
                    if (condition != null) {
                      onConditionSelected(condition);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  } else if (item.label == 'Schedule Time') {
                    final condition = await Navigator.of(ctx)
                        .push<ConditionData>(
                          MaterialPageRoute(
                            builder: (_) => const ScheduleConditionForBuilder(),
                          ),
                        );
                    if (condition != null) {
                      onConditionSelected(condition);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  } else if (!item.hasArrow) {
                    onConditionSelected(
                      ConditionData(
                        icon: item.icon,
                        color: item.color,
                        label: item.label,
                        sub: 'Manual trigger',
                      ),
                    );
                    Navigator.of(ctx).pop();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: item.color.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.icon, color: item.color, size: 18),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          item.label,
                          style: AppTextStyles.label.copyWith(
                            color: item.hasArrow
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (item.hasInfo)
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.textTertiary,
                          size: 18,
                        ),
                      if (item.hasArrow)
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textTertiary,
                          size: AppDimensions.iconMedium,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SheetItem {
  final IconData icon;
  final Color color;
  final String label;
  final bool hasArrow;
  final bool hasInfo;
  const _SheetItem(
    this.icon,
    this.color,
    this.label,
    this.hasArrow,
    this.hasInfo,
  );
}

// ─── Section card ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget header;
  final List<Widget> children;
  const _SectionCard({required this.header, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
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
          header,
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          ...children,
        ],
      ),
    );
  }
}

// ─── IF header ────────────────────────────────────────────────────────────────

class _IfHeader extends StatelessWidget {
  final String logicLabel;
  final VoidCallback onLogicTap;
  final VoidCallback onAddTap;
  const _IfHeader({
    required this.logicLabel,
    required this.onLogicTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'If',
                  style: AppTextStyles.heading3.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: onLogicTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        logicLabel,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── THEN header ──────────────────────────────────────────────────────────────

class _ThenHeader extends StatelessWidget {
  final VoidCallback onAddTap;
  const _ThenHeader({required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Text(
            'Then',
            style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Condition row ────────────────────────────────────────────────────────────

class _ConditionRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String sub;
  final VoidCallback onRemove;
  const _ConditionRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.sub,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(sub, style: AppTextStyles.caption),
              ],
            ),
          ),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, color: AppColors.error, size: 20),
          ),
        ],
      ),
    );
  }
}

// ─── Add task button ──────────────────────────────────────────────────────────

class _AddTaskButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddTaskButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 44,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
          alignment: Alignment.center,
          child: Text(
            'Add Task',
            style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

// ─── Style result model ───────────────────────────────────────────────────────

class _StyleResult {
  final Color color;
  final IconData icon;
  const _StyleResult({required this.color, required this.icon});
}

// ─── Style bottom sheet ───────────────────────────────────────────────────────

class _StyleSheet extends StatefulWidget {
  final Color initialColor;
  final IconData initialIcon;
  const _StyleSheet({required this.initialColor, required this.initialIcon});

  @override
  State<_StyleSheet> createState() => _StyleSheetState();
}

class _StyleSheetState extends State<_StyleSheet> {
  int _tab = 0; // 0=Color, 1=Icon
  late Color _selectedColor;
  late IconData _selectedIcon;

  static const _colors = [
    Color(0xFF3D5AFE), Color(0xFFE53935), Color(0xFFE91E63), Color(0xFF9C27B0),
    Color(0xFF6A1B9A), Color(0xFF283593), Color(0xFF1E88E5), Color(0xFF039BE5),
    Color(0xFF00ACC1), Color(0xFF00897B), Color(0xFF43A047), Color(0xFF7CB342),
    Color(0xFFC0CA33), Color(0xFFFFEE58), Color(0xFFFFA726), Color(0xFFFF9800),
    Color(0xFFFF5722),
    Color(0xFF795548),
    Color(0xFF546E7A),
    Color(0xFFFFFFFF), // last = rainbow
  ];

  static const _icons = [
    Icons.touch_app_outlined,
    Icons.wb_sunny_outlined,
    Icons.wb_twilight_outlined,
    Icons.access_time,
    Icons.hourglass_empty_outlined,
    Icons.water_drop_outlined,
    Icons.air_outlined,
    Icons.thermostat_outlined,
    Icons.label_outline,
    Icons.arrow_circle_right_outlined,
    Icons.arrow_circle_left_outlined,
    Icons.nightlight_outlined,
    Icons.local_fire_department_outlined,
    Icons.menu_book_outlined,
    Icons.celebration_outlined,
    Icons.location_on_outlined,
    Icons.access_time,
    Icons.work_outline,
    Icons.security_outlined,
    Icons.notifications_outlined,
    Icons.eco_outlined,
    Icons.attach_money_outlined,
    Icons.play_circle_outline,
    Icons.settings_outlined,
    Icons.shopping_cart_outlined,
    Icons.shopping_bag_outlined,
    Icons.sports_esports_outlined,
    Icons.videocam_outlined,
    Icons.mail_outline,
    Icons.favorite_outline,
  ];

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor;
    _selectedIcon = widget.initialIcon;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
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
          const SizedBox(height: AppSpacing.md),

          // Title
          Text(
            'Style',
            style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),

          // Tab switcher
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
            ),
            child: Row(
              children: [
                _StyleTab(
                  label: 'Color',
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                _StyleTab(
                  label: 'Icon',
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Grid
          _tab == 0 ? _buildColorGrid() : _buildIconGrid(),

          const SizedBox(height: AppSpacing.lg),

          // Cancel / OK buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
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
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(
                    _StyleResult(color: _selectedColor, icon: _selectedIcon),
                  ),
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
                    'OK',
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

  Widget _buildColorGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1,
      ),
      itemCount: _colors.length,
      itemBuilder: (_, i) {
        final isRainbow = i == _colors.length - 1;
        final color = _colors[i];
        final selected = !isRainbow && _selectedColor == color;
        return GestureDetector(
          onTap: () {
            if (!isRainbow) setState(() => _selectedColor = color);
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isRainbow
                  ? const SweepGradient(
                      colors: [
                        Colors.red,
                        Colors.orange,
                        Colors.yellow,
                        Colors.green,
                        Colors.blue,
                        Colors.purple,
                        Colors.red,
                      ],
                    )
                  : null,
              color: isRainbow ? null : color,
              border: selected
                  ? Border.all(color: AppColors.textPrimary, width: 3)
                  : null,
            ),
            child: selected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        );
      },
    );
  }

  Widget _buildIconGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1,
      ),
      itemCount: _icons.length,
      itemBuilder: (_, i) {
        final icon = _icons[i];
        final selected = _selectedIcon == icon;
        return GestureDetector(
          onTap: () => setState(() => _selectedIcon = icon),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? _selectedColor : Colors.transparent,
            ),
            child: Icon(
              icon,
              size: 24,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        );
      },
    );
  }
}

// ─── Style tab button ─────────────────────────────────────────────────────────

class _StyleTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _StyleTab({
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
          margin: const EdgeInsets.all(3),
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
