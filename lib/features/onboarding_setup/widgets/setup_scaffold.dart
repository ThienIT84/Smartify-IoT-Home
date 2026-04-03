import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

/// Shared scaffold layout cho toàn bộ onboarding setup flow.
/// Header: back arrow + progress bar + step counter (1 hàng như design).
class SetupScaffold extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final Widget body;
  final String continueLabel;
  final VoidCallback? onContinue;
  final VoidCallback? onSkip;
  final bool showSkip;

  const SetupScaffold({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.body,
    this.continueLabel = 'Tiếp tục',
    this.onContinue,
    this.onSkip,
    this.showSkip = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(
        child: Column(
          children: [
            // ── Header row: back + progress + step counter ──────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.screenPadding,
                0,
              ),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppColors.textPrimary,
                        size: AppDimensions.iconMedium,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Progress bar
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                      child: LinearProgressIndicator(
                        value: currentStep / totalSteps,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Step counter
                  Text(
                    '$currentStep / $totalSteps',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),

            // ── Content ─────────────────────────────────────────────────────
            Expanded(child: body),

            // ── Bottom buttons ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                0,
                AppSpacing.screenPadding,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  if (showSkip) ...[
                    Expanded(
                      child: SizedBox(
                        height: AppDimensions.buttonHeight,
                        child: OutlinedButton(
                          onPressed: onSkip ?? onContinue,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: BorderSide.none,
                            backgroundColor: AppColors.primaryFaint,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                            ),
                          ),
                          child: Text(
                            'Bỏ qua',
                            style: AppTextStyles.button.copyWith(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    flex: showSkip ? 2 : 1,
                    child: SizedBox(
                      height: AppDimensions.buttonHeight,
                      child: ElevatedButton(
                        onPressed: onContinue,
                        child: Text(continueLabel),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// RichText title với 1 từ highlight màu primary.
/// Ví dụ: SetupTitle(prefix: 'Select ', highlight: 'Country', suffix: ' of Origin')
class SetupTitle extends StatelessWidget {
  final String prefix;
  final String highlight;
  final String suffix;

  const SetupTitle({
    super.key,
    required this.prefix,
    required this.highlight,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyles.heading1,
        children: [
          TextSpan(text: prefix),
          TextSpan(
            text: highlight,
            style: AppTextStyles.heading1.copyWith(color: AppColors.primary),
          ),
          if (suffix.isNotEmpty) TextSpan(text: suffix),
        ],
      ),
    );
  }
}
