import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/smart_bulb_painter.dart';

/// Flow: DeviceConnectScreen (preview) → _ConnectingView → _ConnectedView
/// All in one Stateful widget, driven by [_ConnectStep] enum.
enum _ConnectStep { preview, connecting, connected }

class DeviceConnectScreen extends StatefulWidget {
  final String deviceName;
  final String topicPrefix; // e.g. "home/livingroom/relay"

  const DeviceConnectScreen({
    super.key,
    required this.deviceName,
    required this.topicPrefix,
  });

  @override
  State<DeviceConnectScreen> createState() => _DeviceConnectScreenState();
}

class _DeviceConnectScreenState extends State<DeviceConnectScreen>
    with SingleTickerProviderStateMixin {
  _ConnectStep _step = _ConnectStep.preview;
  late final AnimationController _progressCtrl;

  @override
  void initState() {
    super.initState();
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    super.dispose();
  }

  Future<void> _startConnect() async {
    setState(() => _step = _ConnectStep.connecting);
    _progressCtrl.forward(from: 0);
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) setState(() => _step = _ConnectStep.connected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _step == _ConnectStep.connected
          ? null
          : AppBar(
              elevation: 0,
              leading: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              ),
              title: const Text('Add Device', style: AppTextStyles.heading3),
              centerTitle: true,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.md),
                  child: Icon(
                    Icons.crop_free,
                    color: AppColors.textPrimary,
                    size: AppDimensions.iconMedium,
                  ),
                ),
              ],
            ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: switch (_step) {
          _ConnectStep.preview => _PreviewView(
            key: const ValueKey('preview'),
            deviceName: widget.deviceName,
            onConnect: _startConnect,
          ),
          _ConnectStep.connecting => _ConnectingView(
            key: const ValueKey('connecting'),
            deviceName: widget.deviceName,
            progressCtrl: _progressCtrl,
          ),
          _ConnectStep.connected => _ConnectedView(
            key: const ValueKey('connected'),
            deviceName: widget.deviceName,
            onGoHome: () => Navigator.of(context).popUntil((r) => r.isFirst),
            onControl: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        },
      ),
    );
  }
}

// ─── Shared: Tab bar header (pill style) ─────────────────────────────────────

class _TabHeader extends StatelessWidget {
  const _TabHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        0,
      ),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Nearby Devices',
                  style: AppTextStyles.label.copyWith(color: Colors.white),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text('Add Manual', style: AppTextStyles.label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared: Bulb illustration ────────────────────────────────────────────────

class _BulbIllustration extends StatelessWidget {
  final double size;
  const _BulbIllustration({this.size = 180});

  @override
  Widget build(BuildContext context) {
    return SmartBulbIllustration(size: size, isOn: true);
  }
}

// ─── Shared: MQTT + device name badge row ─────────────────────────────────────

class _DeviceBadgeRow extends StatelessWidget {
  final String deviceName;
  const _DeviceBadgeRow({required this.deviceName});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // MQTT badge
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              'M',
              style: AppTextStyles.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // Checkmark + device name
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 16,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                deviceName,
                style: AppTextStyles.label.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Screen 1: Preview ────────────────────────────────────────────────────────

class _PreviewView extends StatelessWidget {
  final String deviceName;
  final VoidCallback onConnect;

  const _PreviewView({
    super.key,
    required this.deviceName,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _TabHeader(),
        const SizedBox(height: AppSpacing.lg),

        const Text('Connect to device', style: AppTextStyles.heading3),
        const SizedBox(height: AppSpacing.sm),
        _DeviceBadgeRow(deviceName: deviceName),

        const SizedBox(height: AppSpacing.xl),
        const _BulbIllustration(size: 200),
        const Spacer(),

        // Connect button
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: ElevatedButton(
              onPressed: onConnect,
              child: const Text('Connect'),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          "Can't connect with your devices?",
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 2),
        Text(
          'Learn more',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

// ─── Screen 2: Connecting ─────────────────────────────────────────────────────

class _ConnectingView extends StatelessWidget {
  final String deviceName;
  final AnimationController progressCtrl;

  const _ConnectingView({
    super.key,
    required this.deviceName,
    required this.progressCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _TabHeader(),
        const SizedBox(height: AppSpacing.lg),

        const Text('Connect to device', style: AppTextStyles.heading3),
        const SizedBox(height: AppSpacing.sm),
        _DeviceBadgeRow(deviceName: deviceName),

        const SizedBox(height: AppSpacing.xl),

        // Circular progress ring around bulb
        AnimatedBuilder(
          animation: progressCtrl,
          builder: (_, __) {
            final pct = (progressCtrl.value * 100).toInt();
            return Column(
              children: [
                SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Progress ring
                      CustomPaint(
                        size: const Size(200, 200),
                        painter: _RingPainter(progress: progressCtrl.value),
                      ),
                      // Bulb inside ring
                      const _BulbIllustration(size: 150),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text('Connecting...', style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$pct%',
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            );
          },
        ),

        const Spacer(),
        const Text(
          "Can't connect with your devices?",
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 2),
        Text(
          'Learn more',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ─── Screen 3: Connected ──────────────────────────────────────────────────────

class _ConnectedView extends StatelessWidget {
  final String deviceName;
  final VoidCallback onGoHome;
  final VoidCallback onControl;

  const _ConnectedView({
    super.key,
    required this.deviceName,
    required this.onGoHome,
    required this.onControl,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Spacer(),

          // Success checkmark circle
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              color: Colors.white,
              size: AppDimensions.iconLarge,
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          const Text('Connected!', style: AppTextStyles.heading2),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'You have connected to $deviceName.',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: AppSpacing.xl),
          const _BulbIllustration(size: 200),

          const Spacer(),

          // Bottom buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.lg,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.buttonHeight,
                    child: OutlinedButton(
                      onPressed: onGoHome,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide.none,
                        backgroundColor: AppColors.primaryFaint,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                        ),
                      ),
                      child: Text(
                        'Go to Homepage',
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SizedBox(
                    height: AppDimensions.buttonHeight,
                    child: ElevatedButton(
                      onPressed: onControl,
                      child: const Text('Control Device'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
