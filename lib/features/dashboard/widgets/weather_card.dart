import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

/// Weather banner card — gradient xanh với thông tin thời tiết và icon mây/nắng.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        gradient: const LinearGradient(
          colors: [Color(0xFF4D6CFF), Color(0xFF6B8AFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: temperature + location + stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Temperature
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: '20',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      TextSpan(
                        text: ' °C',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                // Location
                const Text(
                  'Hồ Chí Minh, VN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  'Hôm nay có mây',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Stats row: AQI, humidity, wind
                Row(
                  children: [
                    _WeatherStat(
                      icon: Icons.air,
                      label: 'AQI 92',
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _WeatherStat(
                      icon: Icons.water_drop_outlined,
                      label: '78.2%',
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _WeatherStat(
                      icon: Icons.wind_power_outlined,
                      label: '2.0 m/s',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Right: cloud + sun illustration
          const _WeatherIllustration(),
        ],
      ),
    );
  }
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _WeatherStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 12),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }
}

/// Sun + cloud illustration dùng CustomPainter.
class _WeatherIllustration extends StatelessWidget {
  const _WeatherIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 90,
      child: CustomPaint(painter: _CloudSunPainter()),
    );
  }
}

class _CloudSunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── Sun ──────────────────────────────────────────────────────────────────
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFFD04D), const Color(0xFFFF9800)],
      ).createShader(Rect.fromCircle(
          center: Offset(w * 0.72, h * 0.28), radius: w * 0.22));
    canvas.drawCircle(Offset(w * 0.72, h * 0.28), w * 0.22, sunPaint);

    // Sun glow
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.28),
      w * 0.26,
      Paint()
        ..color = const Color(0xFFFFD04D).withAlpha(60)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // ── Main cloud (white) ────────────────────────────────────────────────────
    _drawCloud(canvas, Offset(w * 0.38, h * 0.62), w * 0.52,
        const Color(0xFFEEF1FF));

    // ── Front cloud (slightly smaller, brighter) ──────────────────────────────
    _drawCloud(canvas, Offset(w * 0.28, h * 0.78), w * 0.44,
        Colors.white);
  }

  void _drawCloud(Canvas canvas, Offset center, double width, Color color) {
    final paint = Paint()..color = color;
    final h = width * 0.38;
    final r = h * 0.55;

    // Base rect
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: width, height: h),
        Radius.circular(h / 2),
      ),
      paint,
    );

    // Left bump
    canvas.drawCircle(
        Offset(center.dx - width * 0.22, center.dy - h * 0.1),
        r * 0.85,
        paint);

    // Center bump (tallest)
    canvas.drawCircle(
        Offset(center.dx, center.dy - h * 0.3), r, paint);

    // Right bump
    canvas.drawCircle(
        Offset(center.dx + width * 0.2, center.dy - h * 0.05),
        r * 0.75,
        paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
