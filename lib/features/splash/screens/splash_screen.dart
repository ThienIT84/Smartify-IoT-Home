import 'package:flutter/material.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/screens/onboarding_screen.dart';
import '../../dashboard/screens/dashboard_screen.dart';

/// Splash screen với logo Smartify và loading indicator
/// Converted from HTML design in stitch/splash_screen/code.html
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _navigateFromSplash();
  }

  Future<void> _navigateFromSplash() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    Widget nextScreen = const OnboardingScreen();
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null) {
        nextScreen = const DashboardScreen();
      }
    } catch (_) {
      // Supabase may be unavailable in some builds; fallback to onboarding.
    }

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => nextScreen));
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A6FFF), // Primary Blue
      body: Stack(
        children: [
          // Brand Identity - centered
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Shield Logo với WiFi waves
                SizedBox(
                  width: 128,
                  height: 128,
                  child: CustomPaint(painter: _ShieldLogoPainter()),
                ),
                const SizedBox(height: 24),
                // Brand Name
                const Text(
                  'Smartify',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Loading spinner ở dưới
          Positioned(
            bottom: 64,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  children: [
                    // Background circle
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 4,
                        ),
                      ),
                    ),
                    // Spinning arc
                    RotationTransition(
                      turns: _spinController,
                      child: CustomPaint(
                        painter: _SpinnerPainter(),
                        size: const Size(48, 48),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter vẽ shield logo với wifi waves
/// Converted from SVG in HTML
class _ShieldLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Shield background (light gray/blue)
    final shieldPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.fill;

    // Shield path - simplified from SVG path
    final shieldPath = Path();
    final w = size.width;
    final h = size.height;

    shieldPath.moveTo(cx, h * 0.15); // Top center
    shieldPath.cubicTo(
      w * 0.4,
      h * 0.15,
      w * 0.15,
      h * 0.25,
      w * 0.15,
      h * 0.45,
    );
    shieldPath.cubicTo(w * 0.15, h * 0.65, w * 0.25, h * 0.85, cx, h * 0.85);
    shieldPath.cubicTo(
      w * 0.75,
      h * 0.85,
      w * 0.85,
      h * 0.65,
      w * 0.85,
      h * 0.45,
    );
    shieldPath.cubicTo(w * 0.85, h * 0.25, w * 0.6, h * 0.15, cx, h * 0.15);
    canvas.drawPath(shieldPath, shieldPaint);

    // WiFi waves (blue)
    final wifiPaint = Paint()
      ..color = const Color(0xFF4A6FFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    // Outer arc - from SVG: d="M35 55C35 48.5 41.5 42 50 42C58.5 42 65 48.5 65 55"
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.64),
        width: w * 0.6,
        height: w * 0.6,
      ),
      3.14159 + 0.3, // Start angle
      3.14159 - 0.6, // Sweep angle
      false,
      wifiPaint,
    );

    // Inner arc - from SVG: d="M41 59C41 55.5 44.5 52 50 52C55.5 52 59 55.5 59 59"
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.64),
        width: w * 0.36,
        height: w * 0.36,
      ),
      3.14159 + 0.3,
      3.14159 - 0.6,
      false,
      wifiPaint,
    );

    // Center dot - from SVG: <circle cx="50" cy="64" r="3">
    final dotPaint = Paint()
      ..color = const Color(0xFF4A6FFF)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, h * 0.64), 5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for the loading spinner arc
class _SpinnerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Draw 3/4 circle arc (270 degrees)
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -1.5708, // -90 degrees (start from top)
      4.71239, // 270 degrees sweep
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
