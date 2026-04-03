import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../device_setup/widgets/smart_bulb_painter.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        title: const Text('Notification', style: AppTextStyles.heading3),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Icon(
              Icons.settings_outlined,
              color: AppColors.textPrimary,
              size: AppDimensions.iconMedium,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Tab bar pill ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              0,
            ),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              ),
              child: TabBar(
                controller: _tab,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textPrimary,
                labelStyle: AppTextStyles.label,
                unselectedLabelStyle: AppTextStyles.label,
                tabs: const [
                  Tab(text: 'General'),
                  Tab(text: 'Smart Home'),
                ],
              ),
            ),
          ),

          // ── Tab content ───────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: const [_GeneralTab(), _SmartHomeTab()],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _NotifItem {
  final IconData icon;
  final String title;
  final String emoji;
  final String body;
  final String time;
  final bool unread;

  const _NotifItem({
    required this.icon,
    required this.title,
    required this.emoji,
    required this.body,
    required this.time,
    this.unread = false,
  });
}

// ─── General tab ─────────────────────────────────────────────────────────────

class _GeneralTab extends StatelessWidget {
  const _GeneralTab();

  static const _today = [
    _NotifItem(
      icon: Icons.shield_outlined,
      title: 'Account Security Alert',
      emoji: '🔒',
      body:
          "We've noticed some unusual activity on your account. Please review your recent logins and update your password if necessary.",
      time: '09:41 AM',
      unread: true,
    ),
    _NotifItem(
      icon: Icons.info_outline,
      title: 'System Update Available',
      emoji: '🔄',
      body:
          'A new system update is ready for installation. It includes performance improvements and bug fixes.',
      time: '08:46 AM',
      unread: true,
    ),
  ];

  static const _yesterday = [
    _NotifItem(
      icon: Icons.lock_outline,
      title: 'Password Reset Successful',
      emoji: '✅',
      body:
          "Your password has been successfully reset. If you didn't request this change, please contact support immediately.",
      time: '20:30 PM',
    ),
    _NotifItem(
      icon: Icons.star_outline,
      title: 'Exciting New Feature',
      emoji: '🆕',
      body:
          "We've just launched a new feature that will enhance your user experience. Check it out now!",
      time: '16:29 PM',
    ),
    _NotifItem(
      icon: Icons.calendar_today_outlined,
      title: 'Event Reminder',
      emoji: '📅',
      body: 'You have an upcoming event scheduled for tomorrow at 10:00 AM.',
      time: '12:00 PM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.md,
      ),
      children: [
        _SectionLabel(label: 'Today'),
        ..._today.map((n) => _NotifTile(item: n)),
        const SizedBox(height: AppSpacing.sm),
        _SectionLabel(label: 'Yesterday'),
        ..._yesterday.map((n) => _NotifTile(item: n)),
      ],
    );
  }
}

// ─── Smart Home tab ───────────────────────────────────────────────────────────

class _SmartHomeTab extends StatelessWidget {
  const _SmartHomeTab();

  static const _today = [
    _NotifItem(
      icon: Icons.lightbulb_outline,
      title: 'Smart Bulb Turned On',
      emoji: '💡',
      body: 'Living room light was turned on via MQTT relay command.',
      time: '09:15 AM',
      unread: true,
    ),
    _NotifItem(
      icon: Icons.electric_meter_outlined,
      title: 'High Power Usage Detected',
      emoji: '⚡',
      body:
          'Power consumption exceeded 2000W. Please check your connected devices.',
      time: '08:30 AM',
      unread: true,
    ),
  ];

  static const _yesterday = [
    _NotifItem(
      icon: Icons.sensors_outlined,
      title: 'MQTT Broker Connected',
      emoji: '📡',
      body: 'Successfully connected to Mosquitto broker at 192.168.1.x.',
      time: '19:45 PM',
    ),
    _NotifItem(
      icon: Icons.warning_amber_outlined,
      title: 'Anomaly Detected',
      emoji: '🚨',
      body:
          'AI detected unusual energy consumption pattern. Review your usage report.',
      time: '14:20 PM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.md,
      ),
      children: [
        _SectionLabel(label: 'Today'),
        ..._today.map((n) => _NotifTile(item: n)),
        const SizedBox(height: AppSpacing.sm),
        _SectionLabel(label: 'Yesterday'),
        ..._yesterday.map((n) => _NotifTile(item: n)),
      ],
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.xs),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

// ─── Notification tile ────────────────────────────────────────────────────────

class _NotifTile extends StatelessWidget {
  final _NotifItem item;
  const _NotifTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: item.icon == Icons.lightbulb_outline
                  ? const Center(
                      child: SmartBulbIllustration(isOn: true, size: 26),
                    )
                  : Icon(
                      item.icon,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconSmall + 2,
                    ),
            ),

            const SizedBox(width: AppSpacing.md),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + emoji + unread dot
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.title} ${item.emoji}',
                          style: AppTextStyles.label,
                        ),
                      ),
                      if (item.unread)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(
                            left: AppSpacing.xs,
                            top: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(item.time, style: AppTextStyles.caption),
                ],
              ),
            ),

            // Arrow
            const Padding(
              padding: EdgeInsets.only(left: AppSpacing.xs, top: 2),
              child: Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
