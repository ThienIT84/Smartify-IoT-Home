import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

// ─── QR Scan screen ───────────────────────────────────────────────────────────

class JoinHomeScanScreen extends StatelessWidget {
  const JoinHomeScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white,
              size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Join a Home',
            style: AppTextStyles.heading3.copyWith(
                fontSize: 18, fontWeight: FontWeight.w700,
                color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white,
                size: AppDimensions.iconMedium),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── Simulated camera background ─────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3D1A0A), Color(0xFF6B2D1A),
                    Color(0xFF4A1A0A), Color(0xFF2D0A05)],
                ),
              ),
              child: CustomPaint(painter: _BrickPainter()),
            ),
          ),

          // ── Scan frame + content ────────────────────────────────
          Column(
            children: [
              const Spacer(),

              // Scan frame
              Center(
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    children: [
                      // Semi-transparent QR placeholder
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusSmall),
                        ),
                        child: CustomPaint(
                          painter: _MockQrPainter(),
                          size: const Size(260, 260),
                        ),
                      ),
                      // Corner brackets
                      CustomPaint(
                        painter: _ScanCornerPainter(),
                        size: const Size(260, 260),
                      ),
                      // Scan line animation
                      const _ScanLine(),
                    ],
                  ),
                ),
              ),

              const Spacer(),

              // Can't scan text
              Text("Can't scan the QR code?",
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: Colors.white70, fontSize: 13)),

              const SizedBox(height: AppSpacing.sm),

              // Enter code button
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl),
                child: SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeightSmall,
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const JoinHomeCodeScreen()),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                          color: Colors.white54, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Enter the Invitation Code',
                        style: AppTextStyles.buttonSmall
                            .copyWith(color: Colors.white)),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Bottom camera controls
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _CameraButton(icon: Icons.photo_library_outlined),
                    // Shutter
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        gradient: const SweepGradient(
                          colors: [AppColors.primary, Colors.white],
                        ),
                      ),
                    ),
                    _CameraButton(icon: Icons.image_outlined),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Enter code screen ────────────────────────────────────────────────────────

class JoinHomeCodeScreen extends StatefulWidget {
  const JoinHomeCodeScreen({super.key});

  @override
  State<JoinHomeCodeScreen> createState() => _JoinHomeCodeScreenState();
}

class _JoinHomeCodeScreenState extends State<JoinHomeCodeScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _join() async {
    final code = _ctrl.text.trim();
    if (code.isEmpty) return;

    setState(() => _loading = true);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _JoiningDialog(),
    );

    // Simulate network call
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    Navigator.of(context).pop(); // close dialog
    // Pop both JoinHomeCodeScreen and JoinHomeScanScreen, return joined home name
    Navigator.of(context).pop(); // pop code screen
    Navigator.of(context).pop('Joined Home'); // pop scan screen with result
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
        title: Text('Join a Home',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textSecondary,
                size: AppDimensions.iconMedium),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    // House icon
                    Container(
                      width: 72, height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.home_rounded,
                          color: AppColors.primary,
                          size: AppDimensions.iconXLarge),
                    ),

                    const SizedBox(height: AppSpacing.md),

                    Text('Enter the Invitation Code',
                        style: AppTextStyles.heading3.copyWith(
                            fontSize: 18, fontWeight: FontWeight.w700)),

                    const SizedBox(height: AppSpacing.sm),

                    Text(
                      'Please contact the home Administrator to get\nthe invitation code.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Code input
                    TextField(
                      controller: _ctrl,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.characters,
                      style: AppTextStyles.heading3.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMedium),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Join button ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            child: SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _loading ? null : _join,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text('Join', style: AppTextStyles.button),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Joining loading dialog ───────────────────────────────────────────────────

class _JoiningDialog extends StatelessWidget {
  const _JoiningDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xl, horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 56, height: 56,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Joining the Home...',
                style: AppTextStyles.label.copyWith(
                    fontSize: 15, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

// ─── Camera control button ────────────────────────────────────────────────────

class _CameraButton extends StatelessWidget {
  final IconData icon;
  const _CameraButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48, height: 48,
      decoration: BoxDecoration(
        color: Colors.white24,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: AppDimensions.iconMedium),
    );
  }
}

// ─── Scan line animation ──────────────────────────────────────────────────────

class _ScanLine extends StatefulWidget {
  const _ScanLine();

  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Positioned(
        top: _anim.value * 240,
        left: 8, right: 8,
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.primary.withOpacity(0.8),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Scan corner painter ──────────────────────────────────────────────────────

class _ScanCornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 24.0;

    // Top-left
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);
    // Top-right
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    // Bottom-left
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
        Offset(0, size.height), Offset(0, size.height - len), paint);
    // Bottom-right
    canvas.drawLine(Offset(size.width, size.height),
        Offset(size.width - len, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height),
        Offset(size.width, size.height - len), paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Mock QR painter (same as add_member_screen) ─────────────────────────────

class _MockQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.7);
    final cell = size.width / 21;

    void drawFinder(double ox, double oy) {
      canvas.drawRect(Rect.fromLTWH(ox, oy, cell * 7, cell * 7), paint);
      canvas.drawRect(
          Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5),
          Paint()..color = Colors.white.withOpacity(0.15));
      canvas.drawRect(
          Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3),
          paint);
    }

    drawFinder(0, 0);
    drawFinder(size.width - cell * 7, 0);
    drawFinder(0, size.height - cell * 7);

    final dots = [
      [8,2],[10,2],[12,3],[9,4],[11,5],[13,4],[8,6],[10,7],[12,6],
      [14,7],[9,8],[11,9],[13,8],[15,9],[8,10],[10,11],[12,10],
      [14,11],[16,10],[9,12],[11,13],[13,12],[15,13],[17,12],
      [2,9],[3,11],[4,10],[5,12],[6,11],[2,13],[4,14],[3,15],
      [5,16],[6,15],[2,17],[4,18],[8,14],[10,15],[12,14],[14,15],
      [16,14],[18,15],[9,16],[11,17],[13,16],[15,17],[17,16],
      [8,18],[10,19],[12,18],[14,19],[16,18],
    ];
    for (final p in dots) {
      canvas.drawRect(
          Rect.fromLTWH(p[0] * cell, p[1] * cell, cell * 0.9, cell * 0.9),
          paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Brick background painter ─────────────────────────────────────────────────

class _BrickPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const bw = 60.0;
    const bh = 24.0;

    for (double y = 0; y < size.height; y += bh) {
      final offset = ((y / bh).floor() % 2 == 0) ? 0.0 : bw / 2;
      for (double x = -bw + offset; x < size.width; x += bw) {
        canvas.drawRect(Rect.fromLTWH(x, y, bw, bh), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
