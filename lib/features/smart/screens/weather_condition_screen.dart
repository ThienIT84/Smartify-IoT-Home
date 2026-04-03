import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'automation_builder_screen.dart';
import 'weather_config_screens.dart';

// ─── When Weather Changes list screen ────────────────────────────────────────
// Returns ConditionData? via Navigator.pop — use with await Navigator.push

class WeatherConditionForBuilder extends StatelessWidget {
  const WeatherConditionForBuilder({super.key});

  static const _options = [
    _WeatherOpt(Icons.thermostat_outlined, Color(0xFFE53935), 'Temperature'),
    _WeatherOpt(Icons.water_drop_outlined, Color(0xFF42A5F5), 'Humidity'),
    _WeatherOpt(Icons.wb_sunny_outlined, Color(0xFFFFB300), 'Weather'),
    _WeatherOpt(Icons.wb_twilight_outlined, Color(0xFFFFB300), 'Sunrise / Sunset'),
    _WeatherOpt(Icons.air_outlined, Color(0xFF42A5F5), 'Wind Speed'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(null),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('When Weather Changes', style: AppTextStyles.heading3),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _options.length,
            separatorBuilder: (_, __) => const Divider(
                height: 1, thickness: 1, indent: 56, color: AppColors.border),
            itemBuilder: (ctx, i) {
              final opt = _options[i];
              return InkWell(
                onTap: () => _navigate(context, opt),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: opt.color.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(opt.icon, color: opt.color, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(opt.label,
                            style: AppTextStyles.label.copyWith(fontSize: 15)),
                      ),
                      const Icon(Icons.chevron_right,
                          color: AppColors.textTertiary,
                          size: AppDimensions.iconMedium),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _navigate(BuildContext context, _WeatherOpt opt) async {
    Widget screen;
    switch (opt.label) {
      case 'Humidity':
        screen = RadioConditionScreen(
          title: 'Humidity',
          icon: opt.icon,
          color: opt.color,
          options: const ['Dry', 'Comfortable', 'Moist'],
        );
        break;
      case 'Weather':
        screen = RadioConditionScreen(
          title: 'Weather',
          icon: opt.icon,
          color: opt.color,
          options: const ['Sunny', 'Cloudy', 'Rainy', 'Snowy', 'Hazy'],
        );
        break;
      case 'Sunrise / Sunset':
        screen = RadioConditionScreen(
          title: 'Sunrise / Sunset',
          icon: opt.icon,
          color: opt.color,
          options: const ['Sunset', 'Sunrise'],
        );
        break;
      case 'Wind Speed':
        screen = SliderConditionScreen(
          title: 'Wind Speed',
          icon: opt.icon,
          color: opt.color,
          unit: 'm/s',
          min: 0,
          max: 62,
          initial: 45,
        );
        break;
      default: // Temperature
        screen = SliderConditionScreen(
          title: 'Temperature',
          icon: opt.icon,
          color: opt.color,
          unit: '°C',
          min: -50,
          max: 50,
          initial: 20,
        );
    }

    // Push config screen and wait for result
    final result = await Navigator.of(context).push<ConditionData>(
      MaterialPageRoute(builder: (_) => screen),
    );

    // If user confirmed, pop this screen with the result
    if (result != null && context.mounted) {
      Navigator.of(context).pop(result);
    }
  }
}

class _WeatherOpt {
  final IconData icon;
  final Color color;
  final String label;
  const _WeatherOpt(this.icon, this.color, this.label);
}
