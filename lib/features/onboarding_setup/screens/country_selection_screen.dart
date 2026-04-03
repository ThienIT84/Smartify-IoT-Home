import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../widgets/setup_scaffold.dart';
import 'home_name_screen.dart';

/// Step 1/4: Chọn quốc gia.
class CountrySelectionScreen extends StatefulWidget {
  const CountrySelectionScreen({super.key});

  @override
  State<CountrySelectionScreen> createState() => _CountrySelectionScreenState();
}

class _CountrySelectionScreenState extends State<CountrySelectionScreen> {
  final _searchController = TextEditingController();
  String? _selectedCountry;

  final List<Map<String, String>> _countries = [
    {'name': 'Việt Nam', 'flag': '🇻🇳'},
    {'name': 'Afghanistan', 'flag': '🇦🇫'},
    {'name': 'Albania', 'flag': '🇦🇱'},
    {'name': 'Algeria', 'flag': '🇩🇿'},
    {'name': 'Andorra', 'flag': '🇦🇩'},
    {'name': 'Angola', 'flag': '🇦🇴'},
    {'name': 'United Arab Emirates', 'flag': '🇦🇪'},
    {'name': 'United Kingdom', 'flag': '🇬🇧'},
    {'name': 'United States of America', 'flag': '🇺🇸'},
  ];

  List<Map<String, String>> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = _countries;
    _selectedCountry = 'Việt Nam';
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = query.isEmpty
          ? _countries
          : _countries
              .where((c) => c['name']!.toLowerCase().contains(query.toLowerCase()))
              .toList();
    });
  }

  void _continue() {
    if (_selectedCountry != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => HomeNameScreen(country: _selectedCountry!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SetupScaffold(
      currentStep: 1,
      totalSteps: 4,
      onContinue: _selectedCountry != null ? _continue : null,
      onSkip: _continue,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + subtitle
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.xl,
              AppSpacing.screenPadding,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SetupTitle(
                  prefix: 'Chọn ',
                  highlight: 'Quốc gia',
                  suffix: ' Xuất xứ',
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Hãy bắt đầu bằng cách chọn quốc gia nơi ngôi nhà thông minh của bạn tọa lạc.',
                  style: AppTextStyles.subtitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                // Search field
                TextField(
                  controller: _searchController,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm quốc gia...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              _onSearch('');
                            },
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Country list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.sm,
              ),
              itemCount: _filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final country = _filtered[index];
                final isSelected = _selectedCountry == country['name'];
                return _CountryItem(
                  flag: country['flag']!,
                  name: country['name']!,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedCountry = country['name']),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _CountryItem extends StatelessWidget {
  final String flag;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  const _CountryItem({
    required this.flag,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.borderActive : AppColors.border,
            width: isSelected
                ? AppDimensions.cardBorderWidthActive
                : AppDimensions.cardBorderWidth,
          ),
        ),
        child: Row(
          children: [
            // Flag emoji in a rounded container
            Container(
              width: 48,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall / 2),
              ),
              alignment: Alignment.center,
              child: Text(flag, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                name,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check,
                color: AppColors.primary,
                size: AppDimensions.iconMedium,
              ),
          ],
        ),
      ),
    );
  }
}
