import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';

// ─── Step 1: Schedule type picker ────────────────────────────────────────────

class ScheduleConditionForBuilder extends StatelessWidget {
  const ScheduleConditionForBuilder({super.key});

  static const _options = [
    _ScheduleOpt(
      Icons.access_time,
      Color(0xFF4CAF50),
      'Specific Time',
      'Trigger at an exact time each day.',
    ),
    _ScheduleOpt(
      Icons.wb_twilight_outlined,
      Color(0xFFFFB300),
      'Sunrise',
      'Trigger at local sunrise time.',
    ),
    _ScheduleOpt(
      Icons.nights_stay_outlined,
      Color(0xFF5C6BC0),
      'Sunset',
      'Trigger at local sunset time.',
    ),
    _ScheduleOpt(
      Icons.repeat,
      Color(0xFF42A5F5),
      'Repeat Schedule',
      'Trigger on selected days of the week.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Schedule Time', style: AppTextStyles.heading3),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _options.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              thickness: 1,
              indent: 56,
              color: AppColors.border,
            ),
            itemBuilder: (ctx, i) {
              final opt = _options[i];
              return InkWell(
                onTap: () => _navigate(context, opt),
                borderRadius: BorderRadius.vertical(
                  top: i == 0
                      ? const Radius.circular(AppDimensions.radiusLarge)
                      : Radius.zero,
                  bottom: i == _options.length - 1
                      ? const Radius.circular(AppDimensions.radiusLarge)
                      : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: opt.color.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(opt.icon, color: opt.color, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.label,
                              style: AppTextStyles.label.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(opt.subtitle, style: AppTextStyles.caption),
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
            },
          ),
        ),
      ),
    );
  }

  Future<void> _navigate(BuildContext context, _ScheduleOpt opt) async {
    final result = await Navigator.of(context).push<ConditionData>(
      MaterialPageRoute(builder: (_) => ScheduleConfigScreen(option: opt)),
    );
    if (result != null && context.mounted) {
      Navigator.of(context).pop(result);
    }
  }
}

class _ScheduleOpt {
  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  const _ScheduleOpt(this.icon, this.color, this.label, this.subtitle);
}

// ─── Step 2: Config screen ────────────────────────────────────────────────────

class ScheduleConfigScreen extends StatefulWidget {
  final _ScheduleOpt option;
  const ScheduleConfigScreen({super.key, required this.option});

  @override
  State<ScheduleConfigScreen> createState() => _ScheduleConfigScreenState();
}

class _ScheduleConfigScreenState extends State<ScheduleConfigScreen> {
  // Time picker state
  int _hour = 8;
  int _minute = 0;
  bool _isAm = true;

  // Repeat days (Mon=0 … Sun=6)
  final Set<int> _selectedDays = {0, 1, 2, 3, 4}; // weekdays default

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool get _isRepeat => widget.option.label == 'Repeat Schedule';
  bool get _isTimeBased => widget.option.label == 'Specific Time' || _isRepeat;

  String get _subLabel {
    if (widget.option.label == 'Sunrise') return 'At Sunrise';
    if (widget.option.label == 'Sunset') return 'At Sunset';
    final h = _hour.toString().padLeft(2, '0');
    final m = _minute.toString().padLeft(2, '0');
    final period = _isAm ? 'AM' : 'PM';
    if (_isRepeat) {
      final dayStr = _selectedDays.isEmpty
          ? 'No days'
          : _selectedDays.map((i) => _days[i]).join(', ');
      return '$h:$m $period · $dayStr';
    }
    return '$h:$m $period · Every day';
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
        title: Text(widget.option.label, style: AppTextStyles.heading3),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  // ── Time picker (only for time-based) ──────────────────
                  if (_isTimeBased) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusLarge,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Select Time',
                            style: AppTextStyles.label.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Hour
                              _NumberScroller(
                                value: _hour,
                                min: 1,
                                max: 12,
                                onChanged: (v) => setState(() => _hour = v),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                child: Text(
                                  ':',
                                  style: AppTextStyles.heading2.copyWith(
                                    fontSize: 32,
                                  ),
                                ),
                              ),
                              // Minute
                              _NumberScroller(
                                value: _minute,
                                min: 0,
                                max: 59,
                                onChanged: (v) => setState(() => _minute = v),
                                pad: true,
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              // AM/PM
                              Column(
                                children: [
                                  _AmPmButton(
                                    label: 'AM',
                                    selected: _isAm,
                                    onTap: () => setState(() => _isAm = true),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  _AmPmButton(
                                    label: 'PM',
                                    selected: !_isAm,
                                    onTap: () => setState(() => _isAm = false),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // ── Sunrise/Sunset info card ────────────────────────────
                  if (!_isTimeBased) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusLarge,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: widget.option.color.withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              widget.option.icon,
                              color: widget.option.color,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.option.label,
                                  style: AppTextStyles.label.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Based on your location',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            widget.option.icon,
                            color: widget.option.color,
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // ── Day selector (Repeat only) ──────────────────────────
                  if (_isRepeat) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusLarge,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Repeat on',
                            style: AppTextStyles.label.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(_days.length, (i) {
                              final sel = _selectedDays.contains(i);
                              return GestureDetector(
                                onTap: () => setState(() {
                                  if (sel) {
                                    _selectedDays.remove(i);
                                  } else {
                                    _selectedDays.add(i);
                                  }
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? AppColors.primary
                                        : AppColors.inputFill,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _days[i][0],
                                    style: AppTextStyles.caption.copyWith(
                                      color: sel
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Confirm button ──────────────────────────────────────────────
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
                onPressed: () {
                  Navigator.of(context).pop(
                    ConditionData(
                      icon: widget.option.icon,
                      color: widget.option.color,
                      label: widget.option.label,
                      sub: _subLabel,
                    ),
                  );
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
                child: const Text('Confirm'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Number scroller widget ───────────────────────────────────────────────────

class _NumberScroller extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final bool pad;

  const _NumberScroller({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.pad = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => onChanged(value < max ? value + 1 : min),
          child: const Icon(
            Icons.keyboard_arrow_up,
            color: AppColors.textSecondary,
            size: 28,
          ),
        ),
        Container(
          width: 64,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          alignment: Alignment.center,
          child: Text(
            pad
                ? value.toString().padLeft(2, '0')
                : value.toString().padLeft(2, '0'),
            style: AppTextStyles.heading2.copyWith(fontSize: 28),
          ),
        ),
        GestureDetector(
          onTap: () => onChanged(value > min ? value - 1 : max),
          child: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textSecondary,
            size: 28,
          ),
        ),
      ],
    );
  }
}

// ─── AM/PM button ─────────────────────────────────────────────────────────────

class _AmPmButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AmPmButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 52,
        height: 36,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
