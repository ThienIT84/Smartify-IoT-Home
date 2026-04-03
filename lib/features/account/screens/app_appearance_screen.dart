import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class AppAppearanceScreen extends StatefulWidget {
  const AppAppearanceScreen({super.key});

  @override
  State<AppAppearanceScreen> createState() => _AppAppearanceScreenState();
}

class _AppAppearanceScreenState extends State<AppAppearanceScreen> {
  String _theme = 'Light';
  String _language = 'English (US)';

  static const _themes = ['System Default', 'Light', 'Dark'];

  void _showThemeDialog() {
    String temp = _theme;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge)),
          title: Text('Choose Theme',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(color: AppColors.border),
              ..._themes.map((t) => RadioListTile<String>(
                    value: t,
                    groupValue: temp,
                    onChanged: (v) => setDialogState(() => temp = v!),
                    title: Text(t, style: AppTextStyles.bodyLarge),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  )),
              const Divider(color: AppColors.border),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.inputFill,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusPill)),
                      padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md - 4),
                    ),
                    child: Text('Cancel',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => _theme = temp);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusPill)),
                      padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md - 4),
                    ),
                    child: Text('OK',
                        style: AppTextStyles.button
                            .copyWith(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openLanguageScreen() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
          builder: (_) => AppLanguageScreen(selected: _language)),
    );
    if (result != null) setState(() => _language = result);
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
        title: Text('App Appearance',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _AppearanceTile(
            label: 'Theme',
            value: _theme,
            onTap: _showThemeDialog,
          ),
          _AppearanceTile(
            label: 'App Language',
            value: _language,
            onTap: _openLanguageScreen,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

// ─── App Language full screen ─────────────────────────────────────────────────

class AppLanguageScreen extends StatefulWidget {
  final String selected;
  const AppLanguageScreen({super.key, required this.selected});

  @override
  State<AppLanguageScreen> createState() => _AppLanguageScreenState();
}

class _AppLanguageScreenState extends State<AppLanguageScreen> {
  late String _selected;

  static const _languages = [
    _LangItem('English (US)', '🇺🇸'),
    _LangItem('English (UK)', '🇬🇧'),
    _LangItem('Mandarin', '🇨🇳'),
    _LangItem('Spanish', '🇪🇸'),
    _LangItem('Hindi', '🇮🇳'),
    _LangItem('French', '🇫🇷'),
    _LangItem('Arabic', '🇦🇪'),
    _LangItem('Russian', '🇷🇺'),
    _LangItem('Japanese', '🇯🇵'),
    _LangItem('Vietnamese', '🇻🇳'),
    _LangItem('Korean', '🇰🇷'),
  ];

  @override
  void initState() {
    super.initState();
    _selected = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context, _selected),
        ),
        title: Text('App Language',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        itemCount: _languages.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, i) {
          final lang = _languages[i];
          final isSelected = lang.name == _selected;
          return GestureDetector(
            onTap: () {
              setState(() => _selected = lang.name);
              Navigator.pop(context, lang.name);
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : Colors.transparent,
                  width: AppDimensions.cardBorderWidthActive,
                ),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.md),
              child: Row(
                children: [
                  Text(lang.flag,
                      style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(lang.name,
                        style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal)),
                  ),
                  if (isSelected)
                    const Icon(Icons.check,
                        color: AppColors.primary,
                        size: AppDimensions.iconMedium),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _LangItem {
  final String name;
  final String flag;
  const _LangItem(this.name, this.flag);
}

// ─── Tile ─────────────────────────────────────────────────────────────────────

class _AppearanceTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool showDivider;

  const _AppearanceTile({
    required this.label,
    required this.value,
    required this.onTap,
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
                Text(value,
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
