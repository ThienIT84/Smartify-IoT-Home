import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

// ─── Link Screen ──────────────────────────────────────────────────────────────

class GoogleAssistantLinkScreen extends StatefulWidget {
  final bool initialLinked;
  const GoogleAssistantLinkScreen({super.key, this.initialLinked = false});

  @override
  State<GoogleAssistantLinkScreen> createState() =>
      _GoogleAssistantLinkScreenState();
}

class _GoogleAssistantLinkScreenState
    extends State<GoogleAssistantLinkScreen> {
  bool _loading = false;

  Future<void> _onLink() async {
    setState(() => _loading = true);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _LinkingDialog(),
    );

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    Navigator.pop(context); // close dialog

    // Navigate to linked success screen
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const GoogleAssistantLinkedScreen()),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    // Pop back to VoiceAssistantsScreen with result
    Navigator.pop(context, result ?? true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context, widget.initialLinked),
        ),
        title: Text('Google Assistant',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        child: Column(
          children: [
            const Spacer(flex: 2),

            // Google dots logo — large
            SizedBox(
              width: 120,
              height: 120,
              child: CustomPaint(painter: _LargeGoogleDotsPainter()),
            ),

            const SizedBox(height: AppSpacing.lg),

            Text('Google Assistant',
                style: AppTextStyles.heading2
                    .copyWith(fontWeight: FontWeight.w700)),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Link your Smartify account to Google Assistant to control your smart home devices with your voice.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary, height: 1.6),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Feature bullets
            _FeatureBullet(
                icon: Icons.mic_outlined,
                text: 'Control devices with voice commands'),
            const SizedBox(height: AppSpacing.sm),
            _FeatureBullet(
                icon: Icons.home_outlined,
                text: 'Manage rooms and scenes hands-free'),
            const SizedBox(height: AppSpacing.sm),
            _FeatureBullet(
                icon: Icons.sync_outlined,
                text: 'Sync automatically with your home'),

            const Spacer(flex: 3),

            // Link button
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _loading ? null : _onLink,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                  elevation: 0,
                ),
                child: Text('Link to Google Assistant',
                    style: AppTextStyles.button
                        .copyWith(color: Colors.white)),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

// ─── Linked Success Screen ────────────────────────────────────────────────────

class GoogleAssistantLinkedScreen extends StatelessWidget {
  const GoogleAssistantLinkedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close,
                color: AppColors.textPrimary, size: AppDimensions.iconMedium),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        child: Column(
          children: [
            const Spacer(flex: 2),

            // Connected icons row: Smartify ── Google
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Smartify icon
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusLarge),
                  ),
                  child: const Icon(Icons.bolt,
                      color: AppColors.primary, size: 40),
                ),

                // Dashed connector
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md),
                  child: Row(
                    children: List.generate(
                      5,
                      (i) => Container(
                        width: 6,
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),
                ),

                // Google dots icon
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CustomPaint(painter: _LargeGoogleDotsPainter()),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Linked badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle,
                      color: AppColors.success, size: 16),
                  const SizedBox(width: AppSpacing.xs),
                  Text('Linked!',
                      style: AppTextStyles.label.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Text('Successfully Linked',
                style: AppTextStyles.heading2
                    .copyWith(fontWeight: FontWeight.w700)),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Your Smartify account is now connected to Google Assistant. You can control your devices using voice commands.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary, height: 1.6),
            ),

            const Spacer(flex: 3),

            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                  elevation: 0,
                ),
                child: Text('OK',
                    style: AppTextStyles.button
                        .copyWith(color: Colors.white)),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

// ─── Loading dialog ───────────────────────────────────────────────────────────

class _LinkingDialog extends StatelessWidget {
  const _LinkingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Linking your Smartify account\nto Google Assistant...',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Feature bullet ───────────────────────────────────────────────────────────

class _FeatureBullet extends StatelessWidget {
  final IconData icon;
  final String text;
  const _FeatureBullet({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(text,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textPrimary)),
        ),
      ],
    );
  }
}

// ─── Painters ─────────────────────────────────────────────────────────────────

class _LargeGoogleDotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void dot(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x, y), r, Paint()..color = c);

    dot(size.width * 0.38, size.height * 0.38, size.width * 0.28,
        const Color(0xFF4285F4));
    dot(size.width * 0.68, size.height * 0.58, size.width * 0.14,
        const Color(0xFFEA4335));
    dot(size.width * 0.78, size.height * 0.44, size.width * 0.08,
        const Color(0xFF34A853));
    dot(size.width * 0.62, size.height * 0.72, size.width * 0.16,
        const Color(0xFFFBBC05));
  }

  @override
  bool shouldRepaint(_) => false;
}
