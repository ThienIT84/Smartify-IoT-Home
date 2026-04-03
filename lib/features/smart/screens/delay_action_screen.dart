import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';

// Returns ConditionData? via Navigator.pop
class DelayActionScreen extends StatefulWidget {
  const DelayActionScreen({super.key});

  @override
  State<DelayActionScreen> createState() => _DelayActionScreenState();
}

class _DelayActionScreenState extends State<DelayActionScreen> {
  int _hours = 0;
  int _minutes = 15;
  int _seconds = 30;

  String get _subLabel {
    final parts = <String>[];
    if (_hours > 0) parts.add('$_hours ${_hours == 1 ? 'hr' : 'hrs'}');
    if (_minutes > 0) parts.add('$_minutes mins');
    if (_seconds > 0) parts.add('$_seconds secs');
    return parts.isEmpty ? '0 secs' : parts.join(' ');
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
        title: const Text('Delay the Action', style: AppTextStyles.heading3),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.lg),

          // ── Drum-roll picker card ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
              ),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.lg,
                horizontal: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _DrumColumn(
                      value: _hours,
                      min: 0,
                      max: 23,
                      unit: 'h',
                      onChanged: (v) => setState(() => _hours = v),
                    ),
                  ),
                  Expanded(
                    child: _DrumColumn(
                      value: _minutes,
                      min: 0,
                      max: 59,
                      unit: 'm',
                      onChanged: (v) => setState(() => _minutes = v),
                    ),
                  ),
                  Expanded(
                    child: _DrumColumn(
                      value: _seconds,
                      min: 0,
                      max: 59,
                      unit: 's',
                      onChanged: (v) => setState(() => _seconds = v),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // ── Continue button ─────────────────────────────────────────────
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
                      icon: Icons.access_time,
                      color: const Color(0xFF546E7A),
                      label: 'Delay the Action',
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
                child: const Text('Continue'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Drum column ──────────────────────────────────────────────────────────────

class _DrumColumn extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final String unit;
  final ValueChanged<int> onChanged;

  const _DrumColumn({
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
  });

  int get _prev => value > min ? value - 1 : max;
  int get _next => value < max ? value + 1 : min;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // swipe up = increase, swipe down = decrease
      onVerticalDragEnd: (d) {
        if (d.primaryVelocity == null) return;
        if (d.primaryVelocity! < 0) {
          onChanged(_next);
        } else {
          onChanged(_prev);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row above: divider line
          Container(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),

          // Previous (faded)
          _DrumCell(value: _prev, unit: unit, style: _faded),

          // Selected (bold, large)
          _DrumCell(value: value, unit: unit, style: _selected),

          // Next (faded)
          _DrumCell(value: _next, unit: unit, style: _faded),

          const SizedBox(height: AppSpacing.sm),
          Container(height: 1, color: AppColors.border),

          // Tap up/down buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.keyboard_arrow_up,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
                onPressed: () => onChanged(_next),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              IconButton(
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
                onPressed: () => onChanged(_prev),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static final _faded = AppTextStyles.label.copyWith(
    fontSize: 18,
    color: AppColors.textTertiary,
    fontWeight: FontWeight.w400,
  );

  static final _selected = AppTextStyles.heading2.copyWith(
    fontSize: 32,
    color: AppColors.textPrimary,
    fontWeight: FontWeight.w700,
  );
}

class _DrumCell extends StatelessWidget {
  final int value;
  final String unit;
  final TextStyle style;

  const _DrumCell({
    required this.value,
    required this.unit,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(value.toString(), style: style),
          const SizedBox(width: 2),
          Text(
            unit,
            style: style.copyWith(
              fontSize: (style.fontSize ?? 16) * 0.55,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
