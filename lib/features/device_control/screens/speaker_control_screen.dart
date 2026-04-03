import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class SpeakerControlScreen extends StatefulWidget {
  final String deviceName;
  final String roomName;
  final String deviceImagePath;

  const SpeakerControlScreen({
    super.key,
    this.deviceName = 'Stereo Speaker',
    this.roomName = 'Living Room',
    this.deviceImagePath = 'assets/images/smart_speaker.png',
  });

  @override
  State<SpeakerControlScreen> createState() => _SpeakerControlScreenState();
}

class _SpeakerControlScreenState extends State<SpeakerControlScreen> {
  bool _isOn = true;
  double _volume = 0.65;
  double _progress = 0.74;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gaugeSize = (screenWidth - AppSpacing.screenPadding * 2 - 12)
        .clamp(220.0, 320.0)
        .toDouble();
    final controlSize = screenWidth < 390 ? 82.0 : 98.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Control Device', style: AppTextStyles.heading3),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Icon(
              Icons.more_vert,
              color: AppColors.textPrimary,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: Image.asset(
                        widget.deviceImagePath,
                        width: 34,
                        height: 34,
                        fit: BoxFit.contain,
                        errorBuilder: (_, error, stackTrace) => const Icon(
                          Icons.speaker_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.deviceName,
                          style: AppTextStyles.heading3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.roomName,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Switch(
                    value: _isOn,
                    activeThumbColor: AppColors.primary,
                    onChanged: (value) => setState(() => _isOn = value),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F6FA),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1ED760),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.music_note_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ed Sheeran - Shape of You',
                        style: AppTextStyles.bodyMedium.copyWith(fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: gaugeSize,
                height: gaugeSize,
                child: GestureDetector(
                  onTapDown: (details) =>
                      _updateVolumeFromPoint(details.localPosition, gaugeSize),
                  onPanUpdate: (details) =>
                      _updateVolumeFromPoint(details.localPosition, gaugeSize),
                  child: CustomPaint(
                    painter: _VolumeGaugePainter(value: _volume),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(_volume * 100).round()}%',
                            style: AppTextStyles.heading1.copyWith(
                              fontSize: gaugeSize < 260 ? 44 : 52,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Volume',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: gaugeSize < 260 ? 16 : 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TransportButton(
                    icon: Icons.skip_previous_rounded,
                    filled: false,
                    size: controlSize,
                    iconSize: controlSize * 0.5,
                  ),
                  SizedBox(width: screenWidth < 390 ? 16 : 24),
                  _TransportButton(
                    icon: _isOn
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    filled: true,
                    size: controlSize,
                    iconSize: controlSize * 0.5,
                    onTap: () => setState(() => _isOn = !_isOn),
                  ),
                  SizedBox(width: screenWidth < 390 ? 16 : 24),
                  _TransportButton(
                    icon: Icons.skip_next_rounded,
                    filled: false,
                    size: controlSize,
                    iconSize: controlSize * 0.5,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 8,
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: Colors.white,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 14,
                  ),
                ),
                child: Slider(
                  value: _progress,
                  onChanged: (value) => setState(() => _progress = value),
                ),
              ),
              Row(
                children: [
                  Text(
                    '02:48',
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '03:53',
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateVolumeFromPoint(Offset local, double size) {
    final center = Offset(size / 2, size / 2);
    final dx = local.dx - center.dx;
    final dy = local.dy - center.dy;
    final angle = (math.atan2(dy, dx) + 2 * math.pi) % (2 * math.pi);

    const start = 145 * math.pi / 180;
    const sweep = 250 * math.pi / 180;

    var normalized = angle - start;
    if (normalized < 0) {
      normalized += 2 * math.pi;
    }

    if (normalized <= sweep) {
      setState(() {
        _volume = (normalized / sweep).clamp(0.05, 1.0);
      });
    }
  }
}

class _TransportButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final double size;
  final double iconSize;
  final VoidCallback? onTap;

  const _TransportButton({
    required this.icon,
    required this.filled,
    this.size = 104,
    this.iconSize = 54,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.primary : const Color(0xFFF1F3F8),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: filled ? Colors.white : AppColors.primary,
            size: iconSize,
          ),
        ),
      ),
    );
  }
}

class _VolumeGaugePainter extends CustomPainter {
  final double value;

  _VolumeGaugePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    const startAngle = 145 * math.pi / 180;
    const sweepAngle = 250 * math.pi / 180;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = const Color(0xFFE7E8ED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);

    final activePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle * value, false, activePaint);

    final tickPaint = Paint()
      ..color = const Color(0xFFB9BBC3)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 20; i++) {
      final t = i / 19;
      final a = startAngle + sweepAngle * t;
      final r1 = radius - 34;
      final r2 = radius - 22;
      canvas.drawLine(
        Offset(center.dx + r1 * math.cos(a), center.dy + r1 * math.sin(a)),
        Offset(center.dx + r2 * math.cos(a), center.dy + r2 * math.sin(a)),
        tickPaint,
      );
    }

    final knobAngle = startAngle + sweepAngle * value;
    final knobCenter = Offset(
      center.dx + radius * math.cos(knobAngle),
      center.dy + radius * math.sin(knobAngle),
    );

    canvas.drawCircle(knobCenter, 18, Paint()..color = Colors.white);
    canvas.drawCircle(
      knobCenter,
      18,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant _VolumeGaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
