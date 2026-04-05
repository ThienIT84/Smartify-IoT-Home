import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

Future<void> showScheduleBottomSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _ScheduleBottomSheet(),
  );
}

class _ScheduleBottomSheet extends StatefulWidget {
  const _ScheduleBottomSheet();

  @override
  State<_ScheduleBottomSheet> createState() => _ScheduleBottomSheetState();
}

class _ScheduleBottomSheetState extends State<_ScheduleBottomSheet> {
  int _selectedTab = 0; // 0 = Fixed Time, 1 = Countdown

  // Fixed Time States
  bool _onScheduleEnabled = false;
  TimeOfDay _onTime = const TimeOfDay(hour: 18, minute: 0);

  bool _offScheduleEnabled = false;
  TimeOfDay _offTime = const TimeOfDay(hour: 23, minute: 30);

  // Countdown States
  final TextEditingController _daysController = TextEditingController(text: '0');
  final TextEditingController _hoursController = TextEditingController(text: '0');
  final TextEditingController _minsController = TextEditingController(text: '30');

  @override
  void dispose() {
    _daysController.dispose();
    _hoursController.dispose();
    _minsController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(BuildContext context, bool isTurnOn) async {
    final initialTime = isTurnOn ? _onTime : _offTime;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      setState(() {
        if (isTurnOn) {
          _onTime = pickedTime;
          _onScheduleEnabled = true; // Auto-enable when set
        } else {
          _offTime = pickedTime;
          _offScheduleEnabled = true;
        }
      });
    }
  }

  void _onSaveAndClose() {
    // Here we'd typically save the settings to the backend or provider
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Schedule updated successfully!'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // Ensures the bottom sheet respects the device bottom inset (e.g. keyboard)
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomInset),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding, vertical: AppSpacing.md),
      decoration: const BoxDecoration(
        color: Color(0xFFF9F9F9),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E4EA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Title
            const Text(
              'Schedule Timer',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Custom Segmented Control
            Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEFEFEF),
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: _selectedTab == 0 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                          boxShadow: _selectedTab == 0
                              ? [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4, offset: const Offset(0, 2))]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Fixed Time',
                          style: AppTextStyles.label.copyWith(
                            color: _selectedTab == 0 ? AppColors.primary : AppColors.textSecondary,
                            fontWeight: _selectedTab == 0 ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: _selectedTab == 1 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                          boxShadow: _selectedTab == 1
                              ? [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 4, offset: const Offset(0, 2))]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Countdown',
                          style: AppTextStyles.label.copyWith(
                            color: _selectedTab == 1 ? AppColors.primary : AppColors.textSecondary,
                            fontWeight: _selectedTab == 1 ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Tab Content
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _selectedTab == 0 ? _buildFixedTimeView() : _buildCountdownView(),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildFixedTimeView() {
    return Column(
      key: const ValueKey('FixedTime'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildScheduleCard(
          title: 'Turn ON at',
          time: _onTime,
          isEnabled: _onScheduleEnabled,
          icon: Icons.wb_sunny_rounded,
          iconColor: const Color(0xFFFFB300),
          onToggle: (val) => setState(() => _onScheduleEnabled = val),
          onTapTime: () => _selectTime(context, true),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildScheduleCard(
          title: 'Turn OFF at',
          time: _offTime,
          isEnabled: _offScheduleEnabled,
          icon: Icons.nightlight_round,
          iconColor: const Color(0xFF64748B),
          onToggle: (val) => setState(() => _offScheduleEnabled = val),
          onTapTime: () => _selectTime(context, false),
        ),
        const SizedBox(height: AppSpacing.xl),
        _buildSaveButton('Save Schedule'),
      ],
    );
  }

  Widget _buildScheduleCard({
    required String title,
    required TimeOfDay time,
    required bool isEnabled,
    required IconData icon,
    required Color iconColor,
    required ValueChanged<bool> onToggle,
    required VoidCallback onTapTime,
  }) {
    return Container(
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
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isEnabled ? iconColor.withAlpha(20) : const Color(0xFFF0F1F5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isEnabled ? iconColor : AppColors.textTertiary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
                GestureDetector(
                  onTap: onTapTime,
                  child: Row(
                    children: [
                      Text(
                        time.format(context),
                        style: AppTextStyles.heading2.copyWith(
                          color: isEnabled ? AppColors.textPrimary : AppColors.textTertiary,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.edit_rounded,
                        size: 16,
                        color: isEnabled ? AppColors.primary : AppColors.textTertiary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: onToggle,
            activeColor: Colors.white,
            activeTrackColor: AppColors.primary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE2E4EA),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownView() {
    return Column(
      key: const ValueKey('Countdown'),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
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
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTimeInput('Days', _daysController),
              const Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textTertiary)),
              _buildTimeInput('Hours', _hoursController),
              const Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textTertiary)),
              _buildTimeInput('Mins', _minsController),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _buildSaveButton('Start Timer'),
      ],
    );
  }

  Widget _buildTimeInput(String label, TextEditingController controller) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading2.copyWith(fontSize: 24),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSaveButton(String text) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
          elevation: 0,
        ),
        onPressed: _onSaveAndClose,
        child: Text(
          text,
          style: AppTextStyles.label.copyWith(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }
}
