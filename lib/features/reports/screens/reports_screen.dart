import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'voltage_monitor_screen.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';
import '../../../services/supabase_service.dart';

import '../../../features/dashboard/dashboard_provider.dart';
import '../../../core/models/pzem_data.dart';
import 'dart:async';

// ─── Period options ───────────────────────────────────────────────────────────

enum _Period {
  today('Today'),
  thisWeek('This Week'),
  lastMonth('Last month'),
  last3Months('Last 3 months'),
  last6Months('Last 6 months'),
  thisYear('This year'),
  lastYear('Last year'),
  allTime('All time'),
  custom('Custom range..');

  final String label;
  const _Period(this.label);
}

// ─── Mock chart data per period ───────────────────────────────────────────────

class _ChartData {
  final List<String> labels;
  final List<double> values;
  const _ChartData(this.labels, this.values);
}

const _chartDataMap = {
  _Period.today: _ChartData(
    ['6am', '9am', '12pm', '3pm', '6pm', '9pm'],
    [0.4, 0.8, 1.2, 0.9, 1.5, 2.1],
  ),
  _Period.thisWeek: _ChartData(
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    [3.2, 4.1, 2.8, 5.0, 3.7, 6.2, 4.5],
  ),
  _Period.lastMonth: _ChartData(
    ['W1', 'W2', 'W3', 'W4'],
    [62.0, 74.5, 58.3, 81.2],
  ),
  _Period.last3Months: _ChartData(
    ['Oct', 'Nov', 'Dec'],
    [785.48, 820.0, 958.75],
  ),
  _Period.last6Months: _ChartData(
    ['Jul', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec'],
    [680.0, 720.5, 760.2, 785.48, 820.0, 740.0],
  ),
  _Period.thisYear: _ChartData(
    [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ],
    [
      820.0, 740.0, 910.0, 680.0, 950.0, 880.0,
      760.0, 800.0, 870.0, 785.0, 820.0, 958.0,
    ],
  ),
  _Period.lastYear: _ChartData(
    [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ],
    [
      750.0, 690.0, 840.0, 620.0, 880.0, 810.0,
      700.0, 740.0, 800.0, 720.0, 760.0, 890.0,
    ],
  ),
  _Period.allTime: _ChartData(
    ['2020', '2021', '2022', '2023', '2024'],
    [8200.0, 9100.0, 8750.0, 9500.0, 9580.0],
  ),
  _Period.custom: _ChartData(
    ['Jul', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec'],
    [680.0, 720.5, 760.2, 785.48, 820.0, 740.0],
  ),
};

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _Period _period = _Period.today;
  int _selectedBarIndex = 0;
  List<PzemData> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() => _isLoading = true);
    try {
      final data = await SupabaseService.instance.getPowerMetricsHistory(
        deviceId: '00000000-0000-0000-0000-000000000001',
        limit: 50,
      );
      if (mounted) {
        setState(() {
          _history = data.map((e) => PzemData.fromJson(e)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching history: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  _ChartData get _data {
    if (_history.isEmpty) return _chartDataMap[_period] ?? _chartDataMap[_Period.today]!;
    
    // Last 6 points for "Today" visualization
    final subset = _history.take(6).toList().reversed.toList();
    final labels = subset.map((e) => '${e.timestamp.hour}:${e.timestamp.minute}').toList();
    final values = subset.map((e) => e.power).toList(); // Use Watts for detail
    
    return _ChartData(labels, values);
  }

  double get _prevMonth => 958.75;


  Future<void> _openPeriodSheet() async {
    final result = await showModalBottomSheet<_Period>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PeriodSheet(selected: _period),
    );
    if (result != null && mounted) {
      if (result == _Period.custom) {
        await _openCustomDateSheet();
      } else {
        setState(() {
          _period = result;
          _selectedBarIndex = 0;
        });
      }
    }
  }

  Future<void> _openCustomDateSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _CustomDateSheet(),
    );
    if (mounted) {
      setState(() {
        _period = _Period.custom;
        _selectedBarIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: Row(
                  children: [
                    Text(
                      'My Home',
                      style: AppTextStyles.heading2.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    const Spacer(),
                    Icon(
                      Icons.calendar_today_outlined,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Icon(
                      Icons.more_vert,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Summary cards ─────────────────────────────────────────
              ValueListenableBuilder<PzemData>(
                valueListenable: DashboardProvider.instance.mqttService.pzemData,
                builder: (context, currentPzem, _) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            label: 'Current Power',
                            value: currentPzem.power,
                            unit: 'W',
                            icon: Icons.bolt,
                            iconBg: const Color(0xFFFF9800),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _SummaryCard(
                            label: 'Energy (Total)',
                            value: currentPzem.energy,
                            unit: 'kWh',
                            icon: Icons.bolt,
                            iconBg: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),


              const SizedBox(height: AppSpacing.md),

              // ── Statistics card ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusLarge,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(6),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + period button
                      Row(
                        children: [
                          Text(
                            'Statistics',
                            style: AppTextStyles.label.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _openPeriodSheet,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusPill,
                                ),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _period.label,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Bar chart
                      _BarChart(
                        data: _data,
                        selectedIndex: _selectedBarIndex,
                        onBarTap: (i) => setState(() => _selectedBarIndex = i),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Devices section ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Row(
                  children: [
                    Text(
                      'Devices',
                      style: AppTextStyles.label.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.more_vert,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // ── Device grid ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ValueListenableBuilder<PzemData>(
                      valueListenable: DashboardProvider.instance.mqttService.pzemData,
                      builder: (context, pzem, _) {
                        // Scaling: energy is in Wh, convert to kWh for display
                        final kwhValue = pzem.energy / 1000.0;
                        return _DeviceCard(
                          name: 'Smart Lamp',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const VoltageMonitorScreen(),
                              ),
                            );
                          },
                          count: '${pzem.power.toStringAsFixed(1)} W',
                          kwh: kwhValue,
                          cost: kwhValue * 0.15,
                          icon: Icons.lightbulb_outline,
                        );


                      },
                    ),
                    const _DeviceCard(
                      name: 'Smart VI CCTV',
                      count: '3 devices',
                      kwh: 125.73,
                      cost: 18.86,
                      icon: Icons.videocam_outlined,
                    ),
                    const _DeviceCard(
                      name: 'Smart Camera',
                      count: '2 devices',
                      kwh: 106.45,
                      cost: 15.97,
                      icon: Icons.camera_alt_outlined,
                    ),
                    const _DeviceCard(
                      name: 'Smart Plug',
                      count: '5 devices',
                      kwh: 98.24,
                      cost: 14.74,
                      icon: Icons.power_outlined,
                    ),
                  ],
                ),
              ),


              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Summary card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final IconData icon;
  final Color iconBg;

  const _SummaryCard({
    required this.label,
    required this.value,
    this.unit = 'kWh',
    required this.icon,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value.toStringAsFixed(1),
                        style: AppTextStyles.heading3.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                        ),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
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

// ─── Bar chart ────────────────────────────────────────────────────────────────


class _BarChart extends StatelessWidget {
  final _ChartData data;
  final int selectedIndex;
  final ValueChanged<int> onBarTap;

  const _BarChart({
    required this.data,
    required this.selectedIndex,
    required this.onBarTap,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = data.values.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(data.values.length, (i) {
          final ratio = maxVal > 0 ? data.values[i] / maxVal : 0.0;
          final isSelected = i == selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => onBarTap(i),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Tooltip above selected bar
                  if (isSelected)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            data.values[i] >= 100
                                ? data.values[i].toStringAsFixed(0)
                                : data.values[i].toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            'kWh',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 8,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox(height: 34),

                  // Bar
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FractionallySizedBox(
                        heightFactor: ratio.clamp(0.05, 1.0),
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : const Color(0xFFB3C5FF),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Label
                  Text(
                    data.labels[i],
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Device card ──────────────────────────────────────────────────────────────

class _DeviceCard extends StatelessWidget {
  final String name;
  final String count;
  final double kwh;
  final double cost;
  final IconData icon;
  final VoidCallback? onTap;

  const _DeviceCard({
    required this.name,
    required this.count,
    required this.kwh,
    required this.cost,
    required this.icon,
    this.onTap,
  });


  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(6),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Icon + kWh row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              icon == Icons.lightbulb_outline
                  ? const SmartBulbIllustration(isOn: true, size: 28)
                  : Icon(icon, color: AppColors.textSecondary, size: 28),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: kwh.toStringAsFixed(2),
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const TextSpan(
                          text: ' kWh',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${cost.toStringAsFixed(2)}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // Name + count + arrow
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.label.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(count, style: AppTextStyles.caption),
                  ],
                ),
              ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textTertiary,
                    size: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

  }
}



// ─── Period bottom sheet ──────────────────────────────────────────────────────

class _PeriodSheet extends StatelessWidget {
  final _Period selected;
  const _PeriodSheet({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...List.generate(_Period.values.length, (i) {
            final p = _Period.values[i];
            final isSelected = p == selected;
            final isLast = i == _Period.values.length - 1;
            return Column(
              children: [
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: AppSpacing.md + 2,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.label,
                            style: AppTextStyles.label.copyWith(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check,
                            color: AppColors.primary,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                ),
                if (isLast) const SizedBox(height: AppSpacing.lg),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ─── Custom date bottom sheet (calendar) ─────────────────────────────────────

class _CustomDateSheet extends StatefulWidget {
  const _CustomDateSheet();

  @override
  State<_CustomDateSheet> createState() => _CustomDateSheetState();
}

class _CustomDateSheetState extends State<_CustomDateSheet> {
  DateTime _displayMonth = DateTime(2024, 12);
  DateTime? _selected;

  static const _weekDays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  void _prevMonth() => setState(() {
    _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1);
  });

  void _nextMonth() => setState(() {
    _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1);
  });

  List<DateTime?> _buildCalendarDays() {
    final first = DateTime(_displayMonth.year, _displayMonth.month, 1);
    // Monday=1 ... Sunday=7; weekday returns 1-7
    final startOffset = (first.weekday - 1) % 7;
    final daysInMonth = DateTime(
      _displayMonth.year,
      _displayMonth.month + 1,
      0,
    ).day;
    final cells = <DateTime?>[];
    for (int i = 0; i < startOffset; i++) {
      // Previous month filler days
      cells.add(
        DateTime(
          _displayMonth.year,
          _displayMonth.month - 1,
          DateTime(_displayMonth.year, _displayMonth.month, 0).day -
              startOffset +
              i +
              1,
        ),
      );
    }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_displayMonth.year, _displayMonth.month, d));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final cells = _buildCalendarDays();
    final monthLabel =
        '${_monthNames[_displayMonth.month - 1]} ${_displayMonth.year}';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXLarge),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Select Custom Date',
            style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),

          // Calendar card
          Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundGrey,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                // Month nav
                Row(
                  children: [
                    GestureDetector(
                      onTap: _prevMonth,
                      child: const Icon(
                        Icons.chevron_left,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        monthLabel,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _nextMonth,
                      child: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: AppSpacing.sm),

                // Weekday headers
                Row(
                  children: _weekDays
                      .map(
                        (d) => Expanded(
                          child: Text(
                            d,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Day grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1,
                  ),
                  itemCount: cells.length,
                  itemBuilder: (_, i) {
                    final day = cells[i];
                    if (day == null) return const SizedBox();
                    final isCurrentMonth = day.month == _displayMonth.month;
                    final isSelected =
                        _selected != null &&
                        day.year == _selected!.year &&
                        day.month == _selected!.month &&
                        day.day == _selected!.day;

                    return GestureDetector(
                      onTap: isCurrentMonth
                          ? () => setState(() => _selected = day)
                          : null,
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${day.day}',
                          style: AppTextStyles.caption.copyWith(
                            color: isSelected
                                ? Colors.white
                                : isCurrentMonth
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Confirm button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
              ),
              child: const Text(
                'Confirm',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
