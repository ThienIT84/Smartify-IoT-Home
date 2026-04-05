import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../features/dashboard/dashboard_provider.dart';
import '../../../core/models/pzem_data.dart';
import 'dart:async';

class VoltageMonitorScreen extends StatefulWidget {
  const VoltageMonitorScreen({super.key});

  @override
  State<VoltageMonitorScreen> createState() => _VoltageMonitorScreenState();
}

class _VoltageMonitorScreenState extends State<VoltageMonitorScreen> {
  final List<double> _voltageHistory = [];
  static const int _maxHistorySize = 30;

  @override
  void initState() {
    super.initState();
    DashboardProvider.instance.mqttService.pzemData.addListener(_updateHistory);
  }

  @override
  void dispose() {
    DashboardProvider.instance.mqttService.pzemData.removeListener(_updateHistory);
    super.dispose();
  }

  void _updateHistory() {
    if (!mounted) return;
    setState(() {
      _voltageHistory.add(DashboardProvider.instance.mqttService.pzemData.value.voltage);
      if (_voltageHistory.length > _maxHistorySize) {
        _voltageHistory.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Real-time Device Monitor', style: TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: ValueListenableBuilder<PzemData>(
        valueListenable: DashboardProvider.instance.mqttService.pzemData,
        builder: (context, pzem, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              children: [
                // ── Main Power Display (Hero) ──
                _buildPowerHeroCard(pzem),
                const SizedBox(height: AppSpacing.lg),

                // ── Real-time Voltage Waveform (Grid Quality) ──
                _buildWaveformCard(),
                const SizedBox(height: AppSpacing.lg),

                // ── 6-Metric Detailed Grid ──
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.1,
                  children: [
                    _buildMetricCard(
                      'Voltage',
                      '${pzem.voltage.toStringAsFixed(1)} V',
                      Icons.bolt_rounded,
                      const Color(0xFF6366F1), // Indigo
                    ),
                    _buildMetricCard(
                      'Current',
                      '${pzem.current.toStringAsFixed(3)} A',
                      Icons.electric_bolt_rounded,
                      const Color(0xFFF59E0B), // Amber
                    ),
                    _buildMetricCard(
                      'Power',
                      '${pzem.power.toStringAsFixed(1)} W',
                      Icons.speed_rounded,
                      const Color(0xFF10B981), // Emerald
                    ),
                    _buildMetricCard(
                      'Energy',
                      '${pzem.energy.toStringAsFixed(0)} Wh',
                      Icons.battery_charging_full_rounded,
                      const Color(0xFF8B5CF6), // Violet
                    ),
                    _buildMetricCard(
                      'Frequency',
                      '${pzem.frequency.toStringAsFixed(1)} Hz',
                      Icons.waves_rounded,
                      const Color(0xFFEF4444), // Red
                    ),
                    _buildMetricCard(
                      'Power Factor',
                      pzem.powerFactor.toStringAsFixed(2),
                      Icons.settings_input_component_rounded,
                      const Color(0xFF06B6D4), // Cyan
                    ),
                  ],
                ),
                
                const SizedBox(height: AppSpacing.xl),
                _buildStatusSection(pzem),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPowerHeroCard(PzemData pzem) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F172A),
            const Color(0xFF1E293B).withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'CURRENT POWER CONSUMPTION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF10B981),
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            pzem.power.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 68,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -2,
            ),
          ),
          const Text(
            'WATTS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white54,
              letterSpacing: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveformCard() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.show_chart_rounded, size: 16, color: Color(0xFF6366F1)),
              const SizedBox(width: 8),
              const Text(
                'Voltage Stability (30s Window)',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              ValueListenableBuilder<PzemData>(
                valueListenable: DashboardProvider.instance.mqttService.pzemData,
                builder: (context, pzem, _) => Text(
                  '${pzem.voltage.toStringAsFixed(1)}V',
                  style: const TextStyle(
                    color: Color(0xFF6366F1), 
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            height: 80,
            width: double.infinity,
            child: CustomPaint(
              painter: _OscilloscopePainter(
                data: _voltageHistory,
                color: const Color(0xFF6366F1),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.label.copyWith(
              fontSize: 17, 
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection(PzemData pzem) {
    final isEfficient = pzem.powerFactor > 0.8;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isEfficient ? const Color(0xFFF0FDF4) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isEfficient ? const Color(0xFFBBF7D0) : const Color(0xFFFFEDD5)),
      ),
      child: Row(
        children: [
          Icon(
            isEfficient ? Icons.eco_rounded : Icons.info_outline_rounded,
            color: isEfficient ? const Color(0xFF16A34A) : const Color(0xFFEA580C),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEfficient ? 'High Efficiency' : 'Low Efficiency Detected',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isEfficient ? const Color(0xFF166534) : const Color(0xFF9A3412),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isEfficient 
                    ? 'Your device is operating with a high Power Factor. Power loss is minimal.'
                    : 'A low Power Factor (PF < 0.80) indicates reactive power loss in the circuit.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isEfficient ? const Color(0xFF166534).withOpacity(0.8) : const Color(0xFF9A3412).withOpacity(0.8),
                    height: 1.4,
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

class _OscilloscopePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _OscilloscopePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final glowPaint = Paint()
      ..color = color.withOpacity(0.4)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = Path();
    final double stepX = size.width / 29;

    double getY(double val) {
      if (data.length < 2) return size.height / 2;
      
      // Dynamic scaling for the wave to avoid flatlines
      final minVal = data.reduce((a, b) => a < b ? a : b);
      final maxVal = data.reduce((a, b) => a > b ? a : b);
      final range = (maxVal - minVal).clamp(5.0, 100.0);
      
      final normalized = (val - (minVal - 2.0)) / (range + 4.0);
      return size.height * (1 - normalized.clamp(0.1, 0.9));
    }

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = getY(data[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_OscilloscopePainter oldDelegate) => true;
}
