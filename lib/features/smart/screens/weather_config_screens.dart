import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';

const _location = 'New York City';

// ─── Radio-based condition (Humidity, Weather, Sunrise/Sunset) ────────────────

class RadioConditionScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> options;

  const RadioConditionScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.options,
  });

  @override
  State<RadioConditionScreen> createState() => _RadioConditionScreenState();
}

class _RadioConditionScreenState extends State<RadioConditionScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: Text(widget.title, style: AppTextStyles.heading3),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusLarge,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LocationRow(),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    ...widget.options.asMap().entries.map((e) {
                      final i = e.key;
                      final opt = e.value;
                      return RadioListTile<int>(
                        value: i,
                        groupValue: _selected,
                        onChanged: (v) => setState(() => _selected = v!),
                        activeColor: AppColors.primary,
                        title: Text(opt, style: AppTextStyles.label),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          _ContinueButton(
            onPressed: () {
              Navigator.of(context).pop(
                ConditionData(
                  icon: widget.icon,
                  color: widget.color,
                  label: '${widget.title}: ${widget.options[_selected]}',
                  sub: _location,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Slider-based condition (Temperature, Wind Speed) ────────────────────────

class SliderConditionScreen extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String unit;
  final double min;
  final double max;
  final double initial;

  const SliderConditionScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.unit,
    required this.min,
    required this.max,
    required this.initial,
  });

  @override
  State<SliderConditionScreen> createState() => _SliderConditionScreenState();
}

class _SliderConditionScreenState extends State<SliderConditionScreen> {
  late double _value;
  int _operatorIndex = 2; // 0=<, 1==, 2=>
  static const _operators = ['<', '=', '>'];

  @override
  void initState() {
    super.initState();
    _value = widget.initial;
  }

  String get _op => _operators[_operatorIndex];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: Text(widget.title, style: AppTextStyles.heading3),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusLarge,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LocationRow(),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Operator selector
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusPill,
                        ),
                      ),
                      child: Row(
                        children: List.generate(3, (i) {
                          final sel = _operatorIndex == i;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _operatorIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusPill,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _operators[i],
                                  style: AppTextStyles.label.copyWith(
                                    color: sel
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Value display
                    Center(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${_value.round()}',
                              style: const TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                height: 1,
                              ),
                            ),
                            TextSpan(
                              text: ' ${widget.unit}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 6,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 14,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 22,
                        ),
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.primaryFaint,
                        thumbColor: Colors.white,
                        overlayColor: AppColors.primary.withAlpha(30),
                      ),
                      child: Slider(
                        value: _value,
                        min: widget.min,
                        max: widget.max,
                        onChanged: (v) =>
                            setState(() => _value = v.roundToDouble()),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${widget.min.round()} ${widget.unit}',
                            style: AppTextStyles.caption,
                          ),
                          Text(
                            '${widget.max.round()} ${widget.unit}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _ContinueButton(
            onPressed: () {
              Navigator.of(context).pop(
                ConditionData(
                  icon: widget.icon,
                  color: widget.color,
                  label:
                      '${widget.title}: $_op ${_value.round()} ${widget.unit}',
                  sub: _location,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _LocationRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          const Text('Location', style: AppTextStyles.label),
          const Spacer(),
          Text(
            _location,
            style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(width: 2),
          const Icon(
            Icons.chevron_right,
            color: AppColors.textTertiary,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _ContinueButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
            ),
            elevation: 0,
          ),
          child: const Text('Continue'),
        ),
      ),
    );
  }
}
