import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class CctvControlScreen extends StatefulWidget {
  final String deviceName;
  final String roomName;
  final String deviceImagePath;

  const CctvControlScreen({
    super.key,
    this.deviceName = 'Smart V1 CCTV',
    this.roomName = 'Living Room',
    this.deviceImagePath = 'assets/images/smart_v1_cctv.png',
  });

  @override
  State<CctvControlScreen> createState() => _CctvControlScreenState();
}

class _CctvControlScreenState extends State<CctvControlScreen> {
  bool _isOn = true;

  static const _actions = <_ControlActionItem>[
    _ControlActionItem(Icons.play_circle_outline, 'Playback'),
    _ControlActionItem(Icons.camera_alt_outlined, 'Snapshot'),
    _ControlActionItem(Icons.mic_none_rounded, 'Speak'),
    _ControlActionItem(Icons.videocam_outlined, 'Record'),
    _ControlActionItem(Icons.photo_library_outlined, 'Gallery'),
    _ControlActionItem(Icons.lock_outline, 'Private Mo...'),
    _ControlActionItem(Icons.nights_stay_outlined, 'Night Mode'),
    _ControlActionItem(Icons.grid_view_rounded, 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final previewHeight = (screenWidth - AppSpacing.screenPadding * 2) * 0.58;
    final cameraHeight = previewHeight.clamp(220.0, 330.0).toDouble();
    final controlSize = screenWidth < 390 ? 76.0 : 86.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Control Device', style: AppTextStyles.heading3),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Icon(
              Icons.more_vert,
              color: AppColors.textPrimary,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Center(
                      child: Image.asset(
                        widget.deviceImagePath,
                        width: 34,
                        height: 34,
                        fit: BoxFit.contain,
                        errorBuilder: (_, error, stackTrace) => const Icon(
                          Icons.videocam_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.deviceName,
                          style: AppTextStyles.heading3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.roomName,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Switch(
                    value: _isOn,
                    activeThumbColor: AppColors.primary,
                    onChanged: (value) => setState(() => _isOn = value),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                child: SizedBox(
                  height: cameraHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        'https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1200&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stackTrace) => Container(
                          color: const Color(0xFFF1F3F8),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.videocam,
                            size: 72,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        left: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(165),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.circle,
                                size: 10,
                                color: Color(0xFFFF6B6B),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Live',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 14,
                        bottom: 14,
                        child: Row(
                          children: const [
                            _VideoQuickIcon(icon: Icons.hd_outlined),
                            SizedBox(width: 8),
                            _VideoQuickIcon(icon: Icons.volume_up_rounded),
                            SizedBox(width: 8),
                            _VideoQuickIcon(icon: Icons.crop_free_rounded),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              GridView.builder(
                itemCount: _actions.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 16,
                ),
                itemBuilder: (_, index) {
                  final action = _actions[index];
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(action.icon, size: 36, color: AppColors.textPrimary),
                      const SizedBox(height: 8),
                      Text(
                        action.label,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CircleMediaButton(
                    icon: Icons.chevron_left_rounded,
                    filled: false,
                    size: controlSize,
                    iconSize: controlSize * 0.5,
                  ),
                  SizedBox(width: screenWidth < 390 ? 18 : 24),
                  _CircleMediaButton(
                    icon: _isOn
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    filled: true,
                    size: controlSize,
                    iconSize: controlSize * 0.5,
                    onTap: () => setState(() => _isOn = !_isOn),
                  ),
                  SizedBox(width: screenWidth < 390 ? 18 : 24),
                  _CircleMediaButton(
                    icon: Icons.chevron_right_rounded,
                    filled: false,
                    size: controlSize,
                    iconSize: controlSize * 0.5,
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

class _VideoQuickIcon extends StatelessWidget {
  final IconData icon;

  const _VideoQuickIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(80),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}

class _CircleMediaButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final double size;
  final double iconSize;
  final VoidCallback? onTap;

  const _CircleMediaButton({
    required this.icon,
    required this.filled,
    this.size = 92,
    this.iconSize = 46,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.primary : const Color(0xFFF1F3F8),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: filled ? Colors.white : AppColors.textPrimary,
            size: iconSize,
          ),
        ),
      ),
    );
  }
}

class _ControlActionItem {
  final IconData icon;
  final String label;

  const _ControlActionItem(this.icon, this.label);
}
