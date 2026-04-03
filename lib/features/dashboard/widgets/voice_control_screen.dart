import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';

class VoiceControlScreen extends StatefulWidget {
  const VoiceControlScreen({super.key});

  @override
  State<VoiceControlScreen> createState() => _VoiceControlScreenState();
}

class _VoiceControlScreenState extends State<VoiceControlScreen>
    with TickerProviderStateMixin {
  late final AnimationController _waveCtrl;
  late final AnimationController _orbCtrl;

  // Simulated transcript cycling
  static const _phrases = [
    '"Turn on the living room light"',
    '"What is the current power usage?"',
    '"Turn off all devices"',
    '"Show energy report"',
  ];
  int _phraseIndex = 0;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _orbCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Cycle phrases every 2.5s for demo
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 2500));
      if (!mounted) return false;
      setState(() => _phraseIndex = (_phraseIndex + 1) % _phrases.length);
      return true;
    });
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _orbCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Close button
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close,
                      color: AppColors.textPrimary, size: 28),
                ),
              ),
            ),

            const Spacer(),

            // Listening prompt
            const Text(
              'We are listening...',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'What do you want to do?',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Animated transcript
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Padding(
                key: ValueKey(_phraseIndex),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Text(
                  _phrases[_phraseIndex],
                  style: AppTextStyles.heading3.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Waveform
            SizedBox(
              height: 100,
              child: AnimatedBuilder(
                animation: _waveCtrl,
                builder: (_, __) => CustomPaint(
                  size: const Size(double.infinity, 100),
                  painter: _WaveformPainter(progress: _waveCtrl.value),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Siri-style orb
            AnimatedBuilder(
              animation: _orbCtrl,
              builder: (_, __) => CustomPaint(
                size: const Size(100, 100),
                painter: _OrbPainter(progress: _orbCtrl.value),
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// ─── Waveform painter ─────────────────────────────────────────────────────────

class _WaveformPainter extends CustomPainter {
  final double progress;
  _WaveformPainter({required this.progress});

  static const _waveColors = [
    Color(0xFF9C27B0), // purple
    Color(0xFF2196F3), // blue
    Color(0xFF4CAF50), // green
    Color(0xFFFF9800), // orange
    Color(0xFF4D6CFF), // primary
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final midY = h / 2;

    for (int wi = 0; wi < _waveColors.length; wi++) {
      final paint = Paint()
        ..color = _waveColors[wi].withAlpha(200)
        ..style = PaintingStyle.fill;

      final phaseOffset = wi * 0.4 + progress * 2 * math.pi;
      final ampScale = 0.6 + 0.4 * math.sin(progress * math.pi * 2 + wi);

      final path = Path()..moveTo(0, midY);

      for (double x = 0; x <= w; x += 2) {
        final t = x / w;
        final freq = 2.5 + wi * 0.8;
        final amp = (h * 0.35 * ampScale) *
            math.sin(t * math.pi) * // envelope
            math.sin(t * freq * math.pi * 2 + phaseOffset);
        path.lineTo(x, midY + amp);
      }

      // Close path back through mirror
      for (double x = w; x >= 0; x -= 2) {
        final t = x / w;
        final freq = 2.5 + wi * 0.8;
        final amp = (h * 0.35 * ampScale) *
            math.sin(t * math.pi) *
            math.sin(t * freq * math.pi * 2 + phaseOffset);
        path.lineTo(x, midY - amp * 0.6);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => old.progress != progress;
}

// ─── Siri orb painter ─────────────────────────────────────────────────────────

class _OrbPainter extends CustomPainter {
  final double progress;
  _OrbPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Base sphere gradient
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: const [
            Color(0xFF82B1FF),
            Color(0xFF4D6CFF),
            Color(0xFF1A237E),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // Animated shimmer streaks
    final streakPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final streaks = [
      (const Color(0xFFFFFFFF), 0.0),
      (const Color(0xFFE040FB), 0.33),
      (const Color(0xFF40C4FF), 0.66),
    ];

    for (final s in streaks) {
      final angle = (progress + s.$2) * 2 * math.pi;
      final x1 = cx + r * 0.3 * math.cos(angle);
      final y1 = cy + r * 0.3 * math.sin(angle);
      final x2 = cx + r * 0.75 * math.cos(angle + 0.5);
      final y2 = cy + r * 0.75 * math.sin(angle + 0.5);
      streakPaint.color = s.$1.withAlpha(180);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), streakPaint);
    }

    // Highlight
    canvas.drawCircle(
      Offset(cx - r * 0.25, cy - r * 0.25),
      r * 0.25,
      Paint()
        ..color = Colors.white.withAlpha(60)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.progress != progress;
}
