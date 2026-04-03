import 'package:flutter/material.dart';

/// Custom-painted smart bulb illustration — no asset needed.
/// [isOn] controls subtle white glow vs. neutral off state.
/// [size] is the bounding box width/height.
class SmartBulbIllustration extends StatelessWidget {
  final bool isOn;
  final double size;

  const SmartBulbIllustration({
    super.key,
    this.isOn = true,
    this.size = 180,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BulbPainter(isOn: isOn),
      ),
    );
  }
}

class _BulbPainter extends CustomPainter {
  final bool isOn;
  _BulbPainter({required this.isOn});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // ── Soft ambient glow when ON (kept neutral white like the reference) ─
    if (isOn) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha(88),
            Colors.white.withAlpha(0),
          ],
        ).createShader(Rect.fromCircle(
          center: Offset(cx, h * 0.30),
          radius: w * 0.46,
        ));
      canvas.drawCircle(Offset(cx, h * 0.30), w * 0.46, glowPaint);
    }

    // ── Drop shadow under screw base ───────────────────────────────────────
    final shadowRect = Rect.fromCenter(
      center: Offset(cx, h * 0.93),
      width: w * 0.24,
      height: h * 0.05,
    );
    canvas.drawOval(
      shadowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.black.withAlpha(38), Colors.black.withAlpha(0)],
        ).createShader(shadowRect),
    );

    // ── Glass dome (top round part) ────────────────────────────────────────
    final domeRect = Rect.fromCenter(
      center: Offset(cx, h * 0.28),
      width: w * 0.58,
      height: h * 0.53,
    );

    final domePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFDFDFE),
          isOn ? const Color(0xFFF6F6F8) : const Color(0xFFEFEFF2),
        ],
      ).createShader(domeRect)
      ..style = PaintingStyle.fill;

    final domeStroke = Paint()
      ..color = const Color(0xFFD8D9DE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.012;

    canvas.drawOval(domeRect, domePaint);
    canvas.drawOval(domeRect, domeStroke);

    // ── Diffuser body (lower white part under the dome) ───────────────────
    final bodyPath = Path()
      ..moveTo(cx - w * 0.26, h * 0.40)
      ..quadraticBezierTo(cx - w * 0.20, h * 0.58, cx - w * 0.13, h * 0.69)
      ..lineTo(cx + w * 0.13, h * 0.69)
      ..quadraticBezierTo(cx + w * 0.20, h * 0.58, cx + w * 0.26, h * 0.40)
      ..quadraticBezierTo(cx, h * 0.50, cx - w * 0.26, h * 0.40)
      ..close();

    final bodyRect = Rect.fromLTRB(cx - w * 0.26, h * 0.39, cx + w * 0.26, h * 0.70);
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFF5F5F7),
          isOn ? const Color(0xFFEFEFF2) : const Color(0xFFE8E8EC),
        ],
      ).createShader(bodyRect);

    final bodyStroke = Paint()
      ..color = const Color(0xFFD2D4DA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.010;

    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(bodyPath, bodyStroke);

    // Seam between dome and diffuser like the product photo.
    final seam = Path()
      ..moveTo(cx - w * 0.24, h * 0.40)
      ..quadraticBezierTo(cx, h * 0.43, cx + w * 0.24, h * 0.40);
    canvas.drawPath(
      seam,
      Paint()
        ..color = const Color(0xFFDDDEE2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.010,
    );

    // Gloss highlight on the upper-left.
    final highlight = Path()
      ..moveTo(cx - w * 0.12, h * 0.16)
      ..quadraticBezierTo(cx - w * 0.18, h * 0.27, cx - w * 0.09, h * 0.35)
      ..quadraticBezierTo(cx - w * 0.04, h * 0.24, cx - w * 0.06, h * 0.15)
      ..close();
    canvas.drawPath(
      highlight,
      Paint()
        ..color = Colors.white.withAlpha(140)
        ..style = PaintingStyle.fill,
    );

    // ── Metal screw cap ────────────────────────────────────────────────────
    final capRect = Rect.fromCenter(
      center: Offset(cx, h * 0.80),
      width: w * 0.28,
      height: h * 0.20,
    );
    final cap = RRect.fromRectAndRadius(capRect, Radius.circular(w * 0.05));

    final capPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: const [
          Color(0xFF6C6E73),
          Color(0xFFD5D7DC),
          Color(0xFF8A8C91),
        ],
      ).createShader(capRect);
    canvas.drawRRect(cap, capPaint);
    canvas.drawRRect(
      cap,
      Paint()
        ..color = const Color(0xFF5E6066)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.008,
    );

    // Thread grooves.
    final threadPaint = Paint()
      ..color = const Color(0xFF5F6268).withAlpha(210)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.008;
    for (int i = 0; i < 5; i++) {
      final y = h * 0.73 + i * h * 0.028;
      canvas.drawLine(
        Offset(cx - w * 0.12, y),
        Offset(cx + w * 0.12, y),
        threadPaint,
      );
    }

    // Bottom contact tip.
    final tipRect = Rect.fromCenter(
      center: Offset(cx, h * 0.90),
      width: w * 0.15,
      height: h * 0.05,
    );
    canvas.drawOval(
      tipRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0xFF8A8C92), Color(0xFF4A4D53)],
        ).createShader(tipRect),
    );
  }

  @override
  bool shouldRepaint(_BulbPainter old) => old.isOn != isOn;
}
