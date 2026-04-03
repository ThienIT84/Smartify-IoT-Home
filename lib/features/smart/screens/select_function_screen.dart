import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';

// Returns "$deviceName: ON/OFF" via Navigator.pop(result)
class SelectFunctionScreen extends StatefulWidget {
  final String deviceName;
  final String room;
  final IconData icon;

  const SelectFunctionScreen({
    super.key,
    required this.deviceName,
    required this.room,
    required this.icon,
  });

  @override
  State<SelectFunctionScreen> createState() => _SelectFunctionScreenState();
}

class _SelectFunctionScreenState extends State<SelectFunctionScreen> {
  bool _isOn = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Select Function', style: AppTextStyles.heading3),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  // ── Device preview ──────────────────────────────────────
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textPrimary.withAlpha(12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: widget.icon == Icons.lightbulb_outline
                          ? SmartBulbIllustration(isOn: _isOn, size: 92)
                          : Icon(
                              widget.icon,
                              size: 72,
                              color: _isOn
                                  ? AppColors.primary
                                  : AppColors.textTertiary,
                            ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    widget.deviceName,
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(widget.room, style: AppTextStyles.caption),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Function section ────────────────────────────────────
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusLarge,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.lg,
                            AppSpacing.sm,
                          ),
                          child: Text(
                            'Function',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColors.border,
                        ),
                        _FunctionOption(
                          label: 'ON',
                          selected: _isOn,
                          onTap: () => setState(() => _isOn = true),
                        ),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          indent: AppSpacing.lg,
                          color: AppColors.border,
                        ),
                        _FunctionOption(
                          label: 'OFF',
                          selected: !_isOn,
                          onTap: () => setState(() => _isOn = false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
                onPressed: () {
                  final result =
                      '${widget.deviceName}: ${_isOn ? "ON" : "OFF"}';
                  Navigator.of(context).pop(result);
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
                child: const Text('OK'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FunctionOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FunctionOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
