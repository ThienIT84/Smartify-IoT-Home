import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';
import '../../dashboard/dashboard_provider.dart';
import '../../../services/mqtt_service.dart';
import '../widgets/schedule_bottom_sheet.dart';

class LedControlScreen extends StatefulWidget {
  final bool initialState;
  final ValueChanged<bool> onToggle;
  final String deviceName;
  final String roomName;
  final String deviceImagePath;
  final int initialTab;

  const LedControlScreen({
    super.key,
    required this.initialState,
    required this.onToggle,
    this.deviceName = 'Smart Lamp',
    this.roomName = 'Living Room',
    this.deviceImagePath = 'assets/images/smart_lamp_white.png',
    this.initialTab = 0,
  });

  @override
  State<LedControlScreen> createState() => _LedControlScreenState();
}

class _LedControlScreenState extends State<LedControlScreen>
    with SingleTickerProviderStateMixin {
  late bool _isOn;
  double _brightness = 0.85;
  int _selectedTab = 0; // 0=White, 1=Color, 2=Scene

  static const _tabs = ['White', 'Color', 'Scene'];

  @override
  void initState() {
    super.initState();
    _isOn = widget.initialState;
    _selectedTab = widget.initialTab.clamp(0, 2);

    // If it's the Smart Lamp, synchronize with real-time MQTT state
    if (widget.deviceName == 'Smart Lamp') {
      _isOn = DashboardProvider.instance.mqttService.relayState.value;
    }
  }

  void _toggle(bool val) {
    setState(() => _isOn = val);
    widget.onToggle(val);
  }

  Widget _buildControls(bool isOn) {
    return _selectedTab == 0
        ? _WhiteTab(
            isOn: isOn,
            brightness: _brightness,
            deviceImagePath: widget.deviceImagePath,
            onBrightnessChanged: (v) => setState(() => _brightness = v),
          )
        : _selectedTab == 1
            ? _ColorTab(deviceImagePath: widget.deviceImagePath)
            : const _SceneTab();
  }

  @override
  Widget build(BuildContext context) {
    final bool currentIsOn = widget.deviceName == 'Smart Lamp'
        ? DashboardProvider.instance.mqttService.relayState.value
        : _isOn;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Control Device', style: AppTextStyles.heading3),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: const Icon(
              Icons.more_vert,
              color: AppColors.textPrimary,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Device info row ───────────────────────────────────────────────
          // ── Device info card ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.md,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                border: Border.all(color: const Color(0xFFF0F1F5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Mini bulb icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFaint,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: ClipOval(
                        child: Image.asset(
                          widget.deviceImagePath,
                          width: 32,
                          height: 32,
                          fit: BoxFit.contain,
                          errorBuilder: (_, error, stackTrace) =>
                              SmartBulbIllustration(isOn: _isOn, size: 26),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.deviceName,
                              style: AppTextStyles.heading3.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        Text(
                          widget.roomName,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Toggle switch
                  Transform.scale(
                    scale: 0.9,
                    child: widget.deviceName == 'Smart Lamp'
                        ? ValueListenableBuilder<bool>(
                            valueListenable:
                                DashboardProvider.instance.mqttService.relayState,
                            builder: (context, isOn, child) {
                              return Switch(
                                value: isOn,
                                onChanged: _toggle,
                                activeColor: Colors.white,
                                activeTrackColor: AppColors.primary,
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: const Color(0xFFE2E4EA),
                              );
                            },
                          )
                        : Switch(
                            value: _isOn,
                            onChanged: _toggle,
                            activeColor: Colors.white,
                            activeTrackColor: AppColors.primary,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFFE2E4EA),
                          ),
                  ),
                ],
              ),
            ),
          ),

          // ── Tab bar ───────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              ),
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  final selected = _selectedTab == i;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _tabs[i],
                          style: AppTextStyles.label.copyWith(
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ── Arc dial + bulb ───────────────────────────────────────────────
          Expanded(
            child: widget.deviceName == 'Smart Lamp'
                ? ValueListenableBuilder<bool>(
                    valueListenable:
                        DashboardProvider.instance.mqttService.relayState,
                    builder: (context, isOn, child) {
                      return _buildControls(isOn);
                    },
                  )
                : _buildControls(_isOn),
          ),

          // ── Schedule button ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.lg,
            ),
            child: GestureDetector(
              onTap: () {
                showScheduleBottomSheet(context);
              },
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryFaint,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Schedule Automatic ON/OFF',
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── White tab: arc dial + brightness slider ──────────────────────────────────

class _WhiteTab extends StatelessWidget {
  final bool isOn;
  final double brightness;
  final String deviceImagePath;
  final ValueChanged<double> onBrightnessChanged;

  const _WhiteTab({
    required this.isOn,
    required this.brightness,
    required this.deviceImagePath,
    required this.onBrightnessChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Arc dial with bulb
        Expanded(
          child: LayoutBuilder(
            builder: (_, constraints) {
              final rawDial = math.min(
                constraints.maxWidth,
                constraints.maxHeight * 0.92,
              );
              final dialSize = rawDial.clamp(180.0, 260.0).toDouble();
              final iconSize = (dialSize * 0.58).clamp(100.0, 145.0).toDouble();

              return Center(
                child: SizedBox(
                  width: dialSize,
                  height: dialSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size(dialSize, dialSize),
                        painter: _ArcDialPainter(
                          brightness: isOn ? brightness : 0,
                        ),
                      ),
                      // Concentric circles frame around the bulb
                      Container(
                        width: dialSize * 0.75,
                        height: dialSize * 0.75,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFF0F1F5),
                            width: 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: dialSize * 0.62,
                          height: dialSize * 0.62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFF0F1F5),
                              width: 1.2,
                            ),
                          ),
                          child: Center(
                            child: ClipOval(
                              child: Image.asset(
                                deviceImagePath,
                                width: iconSize,
                                height: iconSize,
                                fit: BoxFit.contain,
                                errorBuilder: (_, error, stackTrace) =>
                                    SmartBulbIllustration(isOn: isOn, size: iconSize),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Brightness slider row
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                color: AppColors.textSecondary,
                size: AppDimensions.iconSmall,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 12,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 20,
                    ),
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.border,
                    thumbColor: AppColors.primary,
                  ),
                  child: Slider(
                    value: brightness,
                    min: 0.05,
                    max: 1.0,
                    onChanged: onBrightnessChanged,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 40,
                child: Text(
                  '${(brightness * 100).round()}%',
                  style: AppTextStyles.label,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

// ─── Arc dial painter ─────────────────────────────────────────────────────────

class _ArcDialPainter extends CustomPainter {
  final double brightness; // 0.0 – 1.0 (used as thumb position)

  _ArcDialPainter({required this.brightness});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 20;

    // Arc spans from ~145° to ~395° (Open horseshoe at the bottom)
    const startAngle = 140 * math.pi / 180;
    const sweepAngle = 260 * math.pi / 180;

    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);

    // Warm-to-Cool Gradient Track (Background)
    final trackPaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: const [
          Color(0xFFFFD54F), // Warm Yellow
          Colors.white,      // Neutral
          Color(0xFFD1E0FF), // Cool Blue
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 32
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);

    // Thumb circle at position
    final thumbAngle = startAngle + sweepAngle * brightness;
    final tx = cx + r * math.cos(thumbAngle);
    final ty = cy + r * math.sin(thumbAngle);

    // White thumb with subtle border
    canvas.drawCircle(Offset(tx, ty), 16, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(tx, ty),
      16,
      Paint()
        ..color = const Color(0xFFE2E4EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_ArcDialPainter old) => old.brightness != brightness;
}

// ─── Color tab: color wheel + presets + gradient sliders ─────────────────────

class _ColorTab extends StatefulWidget {
  final String deviceImagePath;

  const _ColorTab({required this.deviceImagePath});

  @override
  State<_ColorTab> createState() => _ColorTabState();
}

class _ColorTabState extends State<_ColorTab> {
  double _hue = 210;
  double _brightness = 0.85;
  double _saturation = 0.90;
  int? _presetIndex;

  // Preset swatches
  static const _presets = [
    Color(0xFFFF4444), // Red
    Color(0xFFFF8C00), // Orange
    Color(0xFFFFD700), // Yellow
    Color(0xFF44DD44), // Green
    Color(0xFF00BFFF), // Sky blue
    Color(0xFF4D6CFF), // Blue (primary)
    Color(0xFF9B59B6), // Purple
    Color(0xFFFF69B4), // Pink
  ];

  Color get _selectedColor =>
      HSVColor.fromAHSV(1, _hue, _saturation, _brightness).toColor();

  void _onWheelPan(Offset localPos, double size) {
    final cx = size / 2;
    final cy = size / 2;
    final dx = localPos.dx - cx;
    final dy = localPos.dy - cy;
    // Only respond if within the ring area
    final dist = math.sqrt(dx * dx + dy * dy);
    final outerR = size / 2 - 4;
    final innerR = outerR * 0.52;
    if (dist < innerR * 0.85 || dist > outerR + 16) return;
    final angle = math.atan2(dy, dx) * 180 / math.pi;
    setState(() {
      _hue = (angle + 360) % 360;
      _presetIndex = null;
    });
  }

  void _selectPreset(int i) {
    final hsv = HSVColor.fromColor(_presets[i]);
    setState(() {
      _hue = hsv.hue;
      _saturation = hsv.saturation;
      _brightness = hsv.value;
      _presetIndex = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Color wheel ──────────────────────────────────────────────────
        Expanded(
          child: Center(
            child: LayoutBuilder(
              builder: (_, constraints) {
                final raw =
                    math.min(constraints.maxWidth, constraints.maxHeight) - 24;
                final size = raw.clamp(190.0, 320.0).toDouble();
                return GestureDetector(
                  onPanUpdate: (d) => _onWheelPan(d.localPosition, size),
                  onTapDown: (d) => _onWheelPan(d.localPosition, size),
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Wheel ring
                        CustomPaint(
                          size: Size(size, size),
                          painter: _ColorWheelPainter(
                            hue: _hue,
                            saturation: _saturation,
                          ),
                        ),
                        // Center color preview circle
                        Container(
                          width: size * 0.44,
                          height: size * 0.44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _selectedColor,
                            boxShadow: [
                              BoxShadow(
                                color: _selectedColor.withAlpha(120),
                                blurRadius: 24,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Concentric circles frame
                              Container(
                                width: size * 0.75,
                                height: size * 0.75,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withAlpha(80),
                                    width: 1.2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: size * 0.62,
                                  height: size * 0.62,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withAlpha(80),
                                      width: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              ClipOval(
                                child: Image.asset(
                                  widget.deviceImagePath,
                                  width: size * 0.38,
                                  height: size * 0.38,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, error, stackTrace) =>
                                      SmartBulbIllustration(
                                        isOn: true,
                                        size: size * 0.38,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // ── Preset swatches ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_presets.length, (i) {
              final selected = _presetIndex == i;
              return GestureDetector(
                onTap: () => _selectPreset(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: selected ? 34 : 28,
                  height: selected ? 34 : 28,
                  decoration: BoxDecoration(
                    color: _presets[i],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: _presets[i].withAlpha(160),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ]
                        : [],
                  ),
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Brightness slider (gradient track) ───────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: _GradientSliderRow(
            label: 'Brightness',
            icon: Icons.wb_sunny_outlined,
            value: _brightness,
            trackColors: [Colors.black, _selectedColor],
            onChanged: (v) => setState(() {
              _brightness = v;
              _presetIndex = null;
            }),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // ── Saturation slider (gradient track) ───────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: _GradientSliderRow(
            label: 'Saturation',
            icon: Icons.contrast,
            value: _saturation,
            trackColors: [Colors.white, _selectedColor],
            onChanged: (v) => setState(() {
              _saturation = v;
              _presetIndex = null;
            }),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

// ─── Gradient slider row ──────────────────────────────────────────────────────

class _GradientSliderRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final double value;
  final List<Color> trackColors;
  final ValueChanged<double> onChanged;

  const _GradientSliderRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.trackColors,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.textSecondary,
          size: AppDimensions.iconSmall,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gradient track with thumb overlay
              SizedBox(
                height: 36,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Gradient bar
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: trackColors),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    // Slider on top (transparent track)
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 8,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 12,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 20,
                        ),
                        activeTrackColor: Colors.transparent,
                        inactiveTrackColor: Colors.transparent,
                        thumbColor: Colors.white,
                        overlayColor: Colors.white24,
                      ),
                      child: Slider(
                        value: value,
                        min: 0.05,
                        max: 1.0,
                        onChanged: onChanged,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 40,
          child: Text(
            '${(value * 100).round()}%',
            style: AppTextStyles.label,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

// ─── Color wheel painter ──────────────────────────────────────────────────────

class _ColorWheelPainter extends CustomPainter {
  final double hue;
  final double saturation;

  _ColorWheelPainter({required this.hue, required this.saturation});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width / 2 - 4;
    final innerR = outerR * 0.52;
    final ringW = outerR - innerR;

    // Draw color ring using sweep gradient segments
    const segments = 360;
    final segAngle = 2 * math.pi / segments;

    for (int i = 0; i < segments; i++) {
      final startA = i * segAngle - math.pi / 2;
      final color = HSVColor.fromAHSV(
        1,
        i.toDouble(),
        saturation,
        1.0,
      ).toColor();
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringW + 1;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: innerR + ringW / 2),
        startA,
        segAngle + 0.01,
        false,
        paint,
      );
    }

    // Tick marks around outer edge
    final tickPaint = Paint()
      ..color = Colors.white.withAlpha(120)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 24; i++) {
      final a = i * 2 * math.pi / 24 - math.pi / 2;
      final r1 = outerR + 4;
      final r2 = outerR + 10;
      canvas.drawLine(
        Offset(cx + r1 * math.cos(a), cy + r1 * math.sin(a)),
        Offset(cx + r2 * math.cos(a), cy + r2 * math.sin(a)),
        tickPaint,
      );
    }

    // Thumb at selected hue
    final thumbAngle = hue * math.pi / 180 - math.pi / 2;
    final thumbR = innerR + ringW / 2;
    final tx = cx + thumbR * math.cos(thumbAngle);
    final ty = cy + thumbR * math.sin(thumbAngle);

    // Thumb outer white ring
    canvas.drawCircle(
      Offset(tx, ty),
      ringW / 2 + 4,
      Paint()..color = Colors.white,
    );
    // Thumb color fill
    canvas.drawCircle(
      Offset(tx, ty),
      ringW / 2,
      Paint()..color = HSVColor.fromAHSV(1, hue, saturation, 1.0).toColor(),
    );
  }

  @override
  bool shouldRepaint(_ColorWheelPainter old) =>
      old.hue != hue || old.saturation != saturation;
}

// ─── Scene tab (placeholder) ──────────────────────────────────────────────────

class _SceneTab extends StatefulWidget {
  const _SceneTab();

  @override
  State<_SceneTab> createState() => _SceneTabState();
}

class _SceneTabState extends State<_SceneTab> {
  int _selected = 0;

  static const _scenes = [
    (Icons.nightlight_outlined, 'Night', Color(0xFF1A237E)),
    (Icons.wb_sunny_outlined, 'Daylight', Color(0xFFFFB300)),
    (Icons.local_cafe_outlined, 'Relax', Color(0xFFFF7043)),
    (Icons.menu_book_outlined, 'Reading', Color(0xFFFFFFFF)),
    (Icons.movie_outlined, 'Movie', Color(0xFF4A148C)),
    (Icons.celebration_outlined, 'Party', Color(0xFFE91E63)),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.1,
        ),
        itemCount: _scenes.length,
        itemBuilder: (_, i) {
          final scene = _scenes[i];
          final selected = _selected == i;
          return GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: selected ? scene.$3.withAlpha(30) : AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                border: Border.all(
                  color: selected ? scene.$3 : AppColors.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    scene.$1,
                    color: selected ? scene.$3 : AppColors.textSecondary,
                    size: AppDimensions.iconLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    scene.$2,
                    style: AppTextStyles.caption.copyWith(
                      color: selected ? scene.$3 : AppColors.textSecondary,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
