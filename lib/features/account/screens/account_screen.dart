import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'home_management_screen.dart';
import 'voice_assistants_screen.dart';
import 'edit_profile_screen.dart';
import 'notification_settings_screen.dart';
import 'account_security_screen.dart';
import 'linked_accounts_screen.dart';
import 'app_appearance_screen.dart';
import 'additional_settings_screen.dart';
import 'data_analytics_screen.dart';
import 'help_support_screen.dart';

class AccountScreen extends StatelessWidget {
  final VoidCallback onLogout;
  const AccountScreen({super.key, required this.onLogout});

  static const _generalItems = [
    _MenuItem(Icons.home_outlined, 'Home Management'),
    _MenuItem(Icons.mic_outlined, 'Voice Assistants'),
    _MenuItem(Icons.notifications_outlined, 'Notifications'),
    _MenuItem(Icons.shield_outlined, 'Account & Security'),
    _MenuItem(Icons.swap_vert, 'Linked Accounts'),
    _MenuItem(Icons.remove_red_eye_outlined, 'App Appearance'),
    _MenuItem(Icons.settings_outlined, 'Additional Settings'),
  ];

  static const _supportItems = [
    _MenuItem(Icons.bar_chart_outlined, 'Data & Analytics'),
    _MenuItem(Icons.description_outlined, 'Help & Support'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding, AppSpacing.md,
                  AppSpacing.screenPadding, 0),
              child: Row(
                children: [
                  Text('My Home',
                      style: AppTextStyles.heading2
                          .copyWith(fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.textPrimary, size: 20),
                  const Spacer(),
                  Icon(Icons.crop_square_outlined,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium),
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.more_vert,
                      color: AppColors.textSecondary,
                      size: AppDimensions.iconMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Profile row ──────────────────────────────────
                    _ProfileRow(),
                    const Divider(height: 1, thickness: 1, color: AppColors.border),
                    const SizedBox(height: AppSpacing.sm),

                    // ── General section ──────────────────────────────
                    _SectionLabel('General'),
                    ..._generalItems.map((item) => _MenuTile(item: item)),

                    const SizedBox(height: AppSpacing.sm),

                    // ── Support section ──────────────────────────────
                    _SectionLabel('Support'),
                    ..._supportItems.map((item) => _MenuTile(item: item)),

                    const SizedBox(height: AppSpacing.sm),
                    const Divider(height: 1, thickness: 1, color: AppColors.border),

                    // ── Logout ───────────────────────────────────────
                    InkWell(
                      onTap: onLogout,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                            vertical: AppSpacing.md + 2),
                        child: Row(
                          children: [
                            const Icon(Icons.logout,
                                color: Color(0xFFE53935), size: 22),
                            const SizedBox(width: AppSpacing.md),
                            Text('Logout',
                                style: AppTextStyles.label.copyWith(
                                    color: const Color(0xFFE53935),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Profile row ──────────────────────────────────────────────────────────────

class _ProfileRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const EditProfileScreen())),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.inputFill,
              child: Icon(Icons.person, color: AppColors.textSecondary, size: 30),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Andrew Ainsley',
                      style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text('andrew.ainsley@yourdomain.com',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary, size: AppDimensions.iconMedium),
          ],
        ),
      ),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding, AppSpacing.sm,
          AppSpacing.screenPadding, AppSpacing.xs),
      child: Text(text,
          style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
    );
  }
}

// ─── Menu tile ────────────────────────────────────────────────────────────────

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  void _onTap(BuildContext context) {
    if (item.label == 'Home Management') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const HomeManagementScreen()));
    } else if (item.label == 'Voice Assistants') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const VoiceAssistantsScreen()));
    } else if (item.label == 'Notifications') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()));
    } else if (item.label == 'Account & Security') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AccountSecurityScreen()));
    } else if (item.label == 'Linked Accounts') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const LinkedAccountsScreen()));
    } else if (item.label == 'App Appearance') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AppAppearanceScreen()));
    } else if (item.label == 'Additional Settings') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const AdditionalSettingsScreen()));
    } else if (item.label == 'Data & Analytics') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const DataAnalyticsScreen()));
    } else if (item.label == 'Help & Support') {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => const HelpSupportScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1, thickness: 1,
            indent: AppSpacing.screenPadding, color: AppColors.border),
        InkWell(
          onTap: () => _onTap(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md + 2),
            child: Row(
              children: [
                Icon(item.icon,
                    color: AppColors.textPrimary, size: AppDimensions.iconMedium),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(item.label,
                      style: AppTextStyles.label
                          .copyWith(fontSize: 15, fontWeight: FontWeight.w500)),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.textTertiary,
                    size: AppDimensions.iconMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────

class _MenuItem {
  final IconData icon;
  final String label;
  const _MenuItem(this.icon, this.label);
}
