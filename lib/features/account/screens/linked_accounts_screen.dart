import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class LinkedAccountsScreen extends StatefulWidget {
  const LinkedAccountsScreen({super.key});

  @override
  State<LinkedAccountsScreen> createState() => _LinkedAccountsScreenState();
}

class _LinkedAccountsScreenState extends State<LinkedAccountsScreen> {
  final List<_AccountInfo> _accounts = [
    _AccountInfo('Google', connected: true),
    _AccountInfo('Apple', connected: true),
    _AccountInfo('Facebook', connected: false),
    _AccountInfo('Twitter', connected: false),
  ];

  void _toggle(int index) {
    setState(() => _accounts[index] =
        _accounts[index].copyWith(connected: !_accounts[index].connected));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Linked Accounts',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          children: List.generate(_accounts.length, (i) {
            final a = _accounts[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      // Platform icon
                      SizedBox(
                          width: 40,
                          height: 40,
                          child: _PlatformIcon(a.name)),
                      const SizedBox(width: AppSpacing.md),
                      // Name
                      Expanded(
                        child: Text(a.name,
                            style: AppTextStyles.bodyLarge
                                .copyWith(fontWeight: FontWeight.w500)),
                      ),
                      // Connect / Connected
                      GestureDetector(
                        onTap: () => _toggle(i),
                        child: Text(
                          a.connected ? 'Connected' : 'Connect',
                          style: AppTextStyles.label.copyWith(
                            color: a.connected
                                ? AppColors.textSecondary
                                : AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _AccountInfo {
  final String name;
  final bool connected;
  const _AccountInfo(this.name, {required this.connected});

  _AccountInfo copyWith({bool? connected}) =>
      _AccountInfo(name, connected: connected ?? this.connected);
}

// ─── Platform icons drawn with CustomPaint ────────────────────────────────────

class _PlatformIcon extends StatelessWidget {
  final String platform;
  const _PlatformIcon(this.platform);

  @override
  Widget build(BuildContext context) {
    switch (platform) {
      case 'Google':
        return CustomPaint(painter: _GoogleIconPainter());
      case 'Apple':
        return CustomPaint(painter: _AppleIconPainter());
      case 'Facebook':
        return CustomPaint(painter: _FacebookIconPainter());
      case 'Twitter':
        return CustomPaint(painter: _TwitterIconPainter());
      default:
        return const Icon(Icons.link, color: AppColors.textSecondary);
    }
  }
}

// Google "G" multicolor
class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;
    final strokeW = size.width * 0.12;

    // Draw 4 arcs (blue, red, yellow, green)
    final colors = [
      const Color(0xFF4285F4), // blue — right
      const Color(0xFFEA4335), // red — top
      const Color(0xFFFBBC05), // yellow — left
      const Color(0xFF34A853), // green — bottom
    ];
    final startAngles = [
      -0.26, // blue starts slightly before 0
      2.36,  // red
      3.93,  // yellow
      5.50,  // green
    ];
    final sweepAngles = [
      2.09,
      1.31,
      1.31,
      1.31,
    ];

    for (int i = 0; i < 4; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        startAngles[i],
        sweepAngles[i],
        false,
        paint,
      );
    }

    // White horizontal bar for the "G" cutout
    canvas.drawRect(
      Rect.fromLTWH(cx, cy - strokeW / 2, r + strokeW / 2, strokeW),
      Paint()..color = Colors.white,
    );
    // Blue fill for the bar
    canvas.drawRect(
      Rect.fromLTWH(cx, cy - strokeW / 2, r + strokeW / 2, strokeW),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// Apple logo (simplified)
class _AppleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final s = size.width * 0.38;

    // Body — rounded rect approximation
    final bodyPath = Path()
      ..moveTo(cx - s * 0.55, cy - s * 0.1)
      ..quadraticBezierTo(cx - s * 0.55, cy - s * 0.9, cx, cy - s * 0.85)
      ..quadraticBezierTo(cx + s * 0.55, cy - s * 0.9, cx + s * 0.55, cy - s * 0.1)
      ..quadraticBezierTo(cx + s * 0.55, cy + s * 0.9, cx, cy + s * 0.9)
      ..quadraticBezierTo(cx - s * 0.55, cy + s * 0.9, cx - s * 0.55, cy - s * 0.1)
      ..close();
    canvas.drawPath(bodyPath, paint);

    // Leaf
    final leafPath = Path()
      ..moveTo(cx + s * 0.1, cy - s * 0.85)
      ..quadraticBezierTo(cx + s * 0.5, cy - s * 1.3, cx + s * 0.55, cy - s * 1.1)
      ..quadraticBezierTo(cx + s * 0.2, cy - s * 0.9, cx + s * 0.1, cy - s * 0.85)
      ..close();
    canvas.drawPath(leafPath, paint);

    // White bite
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx + s * 0.28, cy - s * 0.35),
          width: s * 0.55,
          height: s * 0.7),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// Facebook "f"
class _FacebookIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.46;

    // Blue circle
    canvas.drawCircle(
        Offset(cx, cy), r, Paint()..color = const Color(0xFF1877F2));

    // White "f"
    final tp = TextPainter(
      text: const TextSpan(
        text: 'f',
        style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w900,
            fontFamily: 'serif'),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2 + 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_) => false;
}

// Twitter bird (simplified)
class _TwitterIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1DA1F2);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final s = size.width * 0.38;

    // Body
    final body = Path()
      ..moveTo(cx - s, cy + s * 0.3)
      ..quadraticBezierTo(cx - s * 0.3, cy + s * 0.9, cx + s * 0.2, cy + s * 0.5)
      ..quadraticBezierTo(cx + s * 0.5, cy + s * 1.1, cx + s, cy + s * 0.6)
      ..quadraticBezierTo(cx + s * 0.6, cy - s * 0.2, cx + s * 0.8, cy - s * 0.8)
      ..quadraticBezierTo(cx + s * 0.4, cy - s * 0.5, cx + s * 0.1, cy - s * 0.3)
      ..quadraticBezierTo(cx - s * 0.1, cy - s * 1.0, cx - s * 0.6, cy - s * 0.8)
      ..quadraticBezierTo(cx - s * 0.2, cy - s * 0.2, cx - s * 0.1, cy + s * 0.1)
      ..quadraticBezierTo(cx - s * 0.5, cy - s * 0.1, cx - s, cy + s * 0.3)
      ..close();
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
