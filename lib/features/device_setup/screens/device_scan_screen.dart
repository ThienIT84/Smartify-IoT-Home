import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../device_setup_provider.dart';
import 'device_connect_screen.dart';

class DeviceScanScreen extends StatefulWidget {
  final DeviceSetupProvider provider;
  final VoidCallback? onEnterManual;

  const DeviceScanScreen({
    super.key,
    required this.provider,
    this.onEnterManual,
  });

  @override
  State<DeviceScanScreen> createState() => _DeviceScanScreenState();
}

class _DeviceScanScreenState extends State<DeviceScanScreen> {
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    if (widget.provider.scanState != ScanState.scanning) {
      widget.provider.startScan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Scan Device',
          style: AppTextStyles.heading3.copyWith(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.provider,
        builder: (context, _) {
          final provider = widget.provider;
          final isScanning = provider.scanState == ScanState.scanning;
          final hasDiscovered = provider.discoveredTopics.isNotEmpty;

          return Stack(
            children: [
              const Positioned.fill(child: _CameraLikeBackdrop()),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withAlpha(58),
                        Colors.transparent,
                        Colors.black.withAlpha(86),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(),
                    Center(
                      child: SizedBox(
                        width: 270,
                        height: 270,
                        child: Stack(
                          children: [
                            Center(
                              child: Container(
                                width: 82,
                                height: 82,
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(220),
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusSmall,
                                  ),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: CustomPaint(painter: _MiniQrPainter()),
                              ),
                            ),
                            const CustomPaint(
                              size: Size(270, 270),
                              painter: _ScanCornerPainter(),
                            ),
                            Positioned(
                              left: 20,
                              right: 20,
                              top: 135,
                              child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withAlpha(0),
                                      Colors.white.withAlpha(200),
                                      Colors.white.withAlpha(0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      "Can't scan the QR code?",
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withAlpha(210),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: 220,
                      height: AppDimensions.buttonHeightSmall,
                      child: OutlinedButton(
                        onPressed: () {
                          widget.onEnterManual?.call();
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white.withAlpha(60),
                          side: BorderSide(color: Colors.white.withAlpha(120)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusPill,
                            ),
                          ),
                        ),
                        child: Text(
                          'Enter setup code manually',
                          style: AppTextStyles.buttonSmall.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (provider.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          provider.error!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          isScanning
                              ? 'Scanning nearby devices...'
                              : hasDiscovered
                              ? 'Device detected. Tap center to connect.'
                              : 'No device found. Tap center to rescan.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withAlpha(220),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        0,
                        AppSpacing.xl,
                        AppSpacing.xl,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const _BottomCameraButton(
                            icon: Icons.photo_library_outlined,
                          ),
                          GestureDetector(
                            onTap: _navigating
                                ? null
                                : () => _onCenterTap(provider),
                            child: _CenterShutterButton(
                              disabled: _navigating,
                              scanning: isScanning,
                            ),
                          ),
                          const _BottomCameraButton(icon: Icons.image_outlined),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onCenterTap(DeviceSetupProvider provider) async {
    if (provider.scanState == ScanState.scanning) return;

    final topics = provider.discoveredTopics.toList()..sort();
    if (topics.isEmpty) {
      await provider.startScan();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Scanning again...')));
      return;
    }

    final topic = topics.first;
    final name = DeviceSetupProvider.topicToDisplayName(topic);

    setState(() => _navigating = true);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            DeviceConnectScreen(deviceName: name, topicPrefix: topic),
      ),
    );
    if (mounted) {
      setState(() => _navigating = false);
    }
  }
}

class _CameraLikeBackdrop extends StatelessWidget {
  const _CameraLikeBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD5C8BC), Color(0xFFC5B5A7), Color(0xFFB09073)],
        ),
      ),
      child: CustomPaint(painter: _ScanBackgroundPainter()),
    );
  }
}

class _ScanBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final tableTop = h * 0.72;
    canvas.drawRect(
      Rect.fromLTWH(0, tableTop, w, h - tableTop),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB57D4B), Color(0xFF8A5630)],
        ).createShader(Rect.fromLTWH(0, tableTop, w, h - tableTop)),
    );

    final grain = Paint()
      ..color = const Color(0xFF7C4E2C).withAlpha(110)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (double y = tableTop + 10; y < h; y += 14) {
      canvas.drawLine(Offset(0, y), Offset(w, y + 2), grain);
    }

    final cx = w / 2;
    final bodyRect = RRect.fromLTRBR(
      cx - w * 0.30,
      h * 0.22,
      cx + w * 0.30,
      h * 0.82,
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF9F9FA), Color(0xFFEDEDEF)],
            ).createShader(
              Rect.fromLTWH(cx - w * 0.30, h * 0.22, w * 0.60, h * 0.60),
            ),
    );

    final topOval = Rect.fromCenter(
      center: Offset(cx, h * 0.24),
      width: w * 0.50,
      height: h * 0.11,
    );
    canvas.drawOval(topOval, Paint()..color = const Color(0xFFE6E6E8));
    canvas.drawOval(
      topOval,
      Paint()
        ..color = const Color(0xFFD4D4D8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final mesh = Paint()
      ..color = const Color(0xFFC4C4C8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (double i = -0.40; i <= 0.40; i += 0.08) {
      final x = cx + i * w * 0.50;
      canvas.drawLine(Offset(x, h * 0.205), Offset(x + 6, h * 0.275), mesh);
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.84),
        width: w * 0.42,
        height: h * 0.07,
      ),
      Paint()
        ..shader =
            RadialGradient(
              colors: [Colors.black.withAlpha(45), Colors.black.withAlpha(0)],
            ).createShader(
              Rect.fromCenter(
                center: Offset(cx, h * 0.84),
                width: w * 0.42,
                height: h * 0.07,
              ),
            ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomCameraButton extends StatelessWidget {
  final IconData icon;

  const _BottomCameraButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(70),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: AppDimensions.iconMedium),
    );
  }
}

class _CenterShutterButton extends StatelessWidget {
  final bool disabled;
  final bool scanning;

  const _CenterShutterButton({required this.disabled, required this.scanning});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(scanning ? 190 : 120),
            blurRadius: 14,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: disabled ? Colors.white70 : Colors.white,
            border: Border.all(
              color: AppColors.primary.withAlpha(180),
              width: 2,
            ),
          ),
          child: scanning
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _ScanCornerPainter extends CustomPainter {
  const _ScanCornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 30.0;

    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);

    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);

    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(0, size.height - len),
      paint,
    );

    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniQrPainter extends CustomPainter {
  const _MiniQrPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1E1E1E);
    final cell = size.width / 21;

    void finder(double ox, double oy) {
      canvas.drawRect(Rect.fromLTWH(ox, oy, cell * 7, cell * 7), paint);
      canvas.drawRect(
        Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3),
        paint,
      );
    }

    finder(0, 0);
    finder(size.width - cell * 7, 0);
    finder(0, size.height - cell * 7);

    final dots = [
      [8, 2],
      [10, 2],
      [12, 3],
      [9, 4],
      [11, 5],
      [13, 4],
      [8, 6],
      [10, 7],
      [12, 6],
      [14, 7],
      [9, 8],
      [11, 9],
      [13, 8],
      [15, 9],
      [8, 10],
      [10, 11],
      [12, 10],
      [14, 11],
      [16, 10],
      [9, 12],
      [11, 13],
      [13, 12],
      [15, 13],
      [17, 12],
    ];

    for (final p in dots) {
      canvas.drawRect(
        Rect.fromLTWH(p[0] * cell, p[1] * cell, cell * 0.92, cell * 0.92),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
