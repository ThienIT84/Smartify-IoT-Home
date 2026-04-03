import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class AdditionalSettingsScreen extends StatefulWidget {
  const AdditionalSettingsScreen({super.key});

  @override
  State<AdditionalSettingsScreen> createState() =>
      _AdditionalSettingsScreenState();
}

class _AdditionalSettingsScreenState extends State<AdditionalSettingsScreen> {
  String _tempUnit = 'Celsius';
  String _cacheSize = '15.6 MB';
  bool _clearingCache = false;

  void _showTempUnitSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
            AppSpacing.md, AppSpacing.screenPadding, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Temperature Units',
                style: AppTextStyles.heading3
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            ...['Celsius', 'Fahrenheit', 'Kelvin'].map((unit) => InkWell(
                  onTap: () {
                    setState(() => _tempUnit = unit);
                    Navigator.pop(context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md - 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(unit,
                              style: AppTextStyles.bodyLarge.copyWith(
                                  color: _tempUnit == unit
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                  fontWeight: _tempUnit == unit
                                      ? FontWeight.w600
                                      : FontWeight.normal)),
                        ),
                        if (_tempUnit == unit)
                          const Icon(Icons.check_circle,
                              color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _clearCache() async {
    setState(() => _clearingCache = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      _cacheSize = '0 KB';
      _clearingCache = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache cleared successfully'),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 2),
        ),
      );
    }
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
        title: Text('Additional Settings',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _SettingsTile(
            label: 'Temperature Units',
            trailing: _tempUnit,
            onTap: _showTempUnitSheet,
          ),
          _SettingsTile(
            label: 'Clear Cache',
            trailing: _clearingCache ? null : _cacheSize,
            trailingWidget: _clearingCache
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.primary))
                : null,
            onTap: _clearCache,
          ),
          _SettingsTile(
            label: 'Experimental Features',
            onTap: () {},
          ),
          _SettingsTile(
            label: 'System Permissions',
            onTap: () {},
          ),
          _SettingsTile(
            label: 'Legal Information',
            onTap: () {},
          ),
          _SettingsTile(
            label: 'Check for Updates',
            onTap: () {},
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String label;
  final String? trailing;
  final Widget? trailingWidget;
  final VoidCallback onTap;
  final bool showDivider;

  const _SettingsTile({
    required this.label,
    required this.onTap,
    this.trailing,
    this.trailingWidget,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md + 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(label,
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: AppColors.textPrimary)),
                ),
                if (trailingWidget != null) trailingWidget!,
                if (trailing != null)
                  Text(trailing!,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                const SizedBox(width: AppSpacing.xs),
                const Icon(Icons.chevron_right,
                    color: AppColors.textTertiary,
                    size: AppDimensions.iconMedium),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(
              height: 1,
              thickness: 1,
              indent: AppSpacing.screenPadding,
              color: AppColors.border),
      ],
    );
  }
}
