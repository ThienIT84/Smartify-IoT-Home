import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';

// ─── Step 1: Choose Arrive at / Leave ────────────────────────────────────────
// Returns ConditionData? via Navigator.pop

class LocationConditionForBuilder extends StatelessWidget {
  const LocationConditionForBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text(
          'When Location Changes',
          style: AppTextStyles.heading3,
        ),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LocationOption(
                icon: Icons.arrow_circle_right_outlined,
                color: const Color(0xFF4CAF50),
                title: '"Arrive at" a Preset Location',
                subtitle:
                    'Example: When I come home, turn on all the lights in the house.',
                isLast: false,
                onTap: () => _navigate(context, isArrive: true),
              ),
              const Divider(
                height: 1,
                thickness: 1,
                indent: 56,
                color: AppColors.border,
              ),
              _LocationOption(
                icon: Icons.arrow_circle_left_outlined,
                color: const Color(0xFFE53935),
                title: '"Leave" a Preset Location',
                subtitle:
                    'Example: When I leave the house, turn off all devices.',
                isLast: true,
                onTap: () => _navigate(context, isArrive: false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigate(BuildContext context, {required bool isArrive}) async {
    final result = await Navigator.of(context).push<ConditionData>(
      MaterialPageRoute(builder: (_) => LocationMapScreen(isArrive: isArrive)),
    );
    if (result != null && context.mounted) {
      Navigator.of(context).pop(result);
    }
  }
}

class _LocationOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isLast;
  final VoidCallback onTap;

  const _LocationOption({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.vertical(
        top: const Radius.circular(AppDimensions.radiusLarge),
        bottom: isLast
            ? const Radius.circular(AppDimensions.radiusLarge)
            : Radius.zero,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: AppDimensions.iconMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step 2: Map + Address Details screen ────────────────────────────────────
// Returns ConditionData? via Navigator.pop

class LocationMapScreen extends StatefulWidget {
  final bool isArrive;
  const LocationMapScreen({super.key, required this.isArrive});

  @override
  State<LocationMapScreen> createState() => _LocationMapScreenState();
}

class _LocationMapScreenState extends State<LocationMapScreen> {
  final _controller = TextEditingController(
    text: '701 7th Ave, New York, 10036, USA',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.isArrive ? 'Arrive at' : 'Leave';
    final color = widget.isArrive
        ? const Color(0xFF4CAF50)
        : const Color(0xFFE53935);

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundWhite,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: Text(label, style: AppTextStyles.heading3),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          // ── Fake map ──────────────────────────────────────────────────────
          Expanded(
            child: Stack(
              children: [
                // Map background
                _FakeMapBackground(),
                // Radius circle + pin
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Radius circle
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withAlpha(30),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        child: Center(child: _AvatarPin(color: color)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Address Details ───────────────────────────────────────────────
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.lg,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Address Details',
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _controller,
                  style: AppTextStyles.label,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMedium,
                      ),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: () {
                      final address = _controller.text.trim();
                      if (address.isEmpty) return;
                      Navigator.of(context).pop(
                        ConditionData(
                          icon: widget.isArrive
                              ? Icons.arrow_circle_right_outlined
                              : Icons.arrow_circle_left_outlined,
                          color: color,
                          label: label,
                          sub: address,
                        ),
                      );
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
                    child: const Text('Confirm'),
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

// ─── Fake map background (no package needed) ─────────────────────────────────

class _FakeMapBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _MapPainter(), child: const SizedBox.expand());
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFE8EAF0);
    canvas.drawRect(Offset.zero & size, bg);

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final roadThin = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    // Horizontal roads
    for (double y = 40; y < size.height; y += 60) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), road);
    }
    // Vertical roads
    for (double x = 50; x < size.width; x += 70) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadThin);
    }

    // Diagonal road
    canvas.drawLine(
      Offset(size.width * 0.2, 0),
      Offset(size.width * 0.6, size.height),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.9, size.height),
      road,
    );

    // Blocks (grey rectangles)
    final block = Paint()..color = const Color(0xFFD0D3DC);
    final rects = [
      Rect.fromLTWH(55, 45, 60, 50),
      Rect.fromLTWH(130, 45, 55, 50),
      Rect.fromLTWH(55, 110, 60, 45),
      Rect.fromLTWH(130, 110, 55, 45),
      Rect.fromLTWH(200, 45, 50, 50),
      Rect.fromLTWH(200, 110, 50, 45),
      Rect.fromLTWH(55, 170, 60, 50),
      Rect.fromLTWH(130, 170, 55, 50),
      Rect.fromLTWH(200, 170, 50, 50),
    ];
    for (final r in rects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(4)),
        block,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Avatar pin ───────────────────────────────────────────────────────────────

class _AvatarPin extends StatelessWidget {
  final Color color;
  const _AvatarPin({required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pin with avatar
        Stack(
          alignment: Alignment.topCenter,
          children: [
            // Pin shape
            CustomPaint(
              painter: _PinPainter(color: AppColors.primary),
              child: const SizedBox(width: 56, height: 68),
            ),
            // Avatar circle inside pin
            Positioned(
              top: 4,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: AppColors.primary.withAlpha(80),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 28),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PinPainter extends CustomPainter {
  final Color color;
  const _PinPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    final cx = size.width / 2;
    final r = size.width / 2;
    // Circle top
    path.addOval(Rect.fromCircle(center: Offset(cx, r), radius: r));
    // Triangle bottom
    path.moveTo(cx - 10, r * 1.6);
    path.lineTo(cx + 10, r * 1.6);
    path.lineTo(cx, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
