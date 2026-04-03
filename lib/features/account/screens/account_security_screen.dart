import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  bool _twoFactor = true;
  bool _biometric = false;
  bool _rememberDevice = true;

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
        title: Text('Account & Security',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),

            // ── Account section ─────────────────────────────────────
            _SectionHeader('Account'),
            _SettingsCard(children: [
              _NavTile(
                icon: Icons.lock_outline,
                label: 'Change Password',
                onTap: () => _showChangePasswordSheet(context),
              ),
              _NavTile(
                icon: Icons.email_outlined,
                label: 'Change Email',
                onTap: () {},
              ),
              _NavTile(
                icon: Icons.phone_outlined,
                label: 'Change Phone Number',
                onTap: () {},
                showDivider: false,
              ),
            ]),

            const SizedBox(height: AppSpacing.md),

            // ── Security section ────────────────────────────────────
            _SectionHeader('Security'),
            _SettingsCard(children: [
              _SwitchTile(
                icon: Icons.verified_user_outlined,
                label: 'Two-Factor Authentication',
                subtitle: 'Add an extra layer of security',
                value: _twoFactor,
                onChanged: (v) => setState(() => _twoFactor = v),
              ),
              _SwitchTile(
                icon: Icons.fingerprint,
                label: 'Biometric Login',
                subtitle: 'Use fingerprint or face ID',
                value: _biometric,
                onChanged: (v) => setState(() => _biometric = v),
              ),
              _SwitchTile(
                icon: Icons.devices_outlined,
                label: 'Remember This Device',
                subtitle: 'Stay logged in on this device',
                value: _rememberDevice,
                onChanged: (v) => setState(() => _rememberDevice = v),
                showDivider: false,
              ),
            ]),

            const SizedBox(height: AppSpacing.md),

            // ── Sessions section ────────────────────────────────────
            _SectionHeader('Active Sessions'),
            _SettingsCard(children: [
              _NavTile(
                icon: Icons.phone_android,
                label: 'This Device',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                  child: Text('Active',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.success)),
                ),
                onTap: () {},
              ),
              _NavTile(
                icon: Icons.laptop_outlined,
                label: 'Web Browser — Chrome',
                trailing: Text('2 days ago',
                    style: AppTextStyles.caption),
                onTap: () {},
                showDivider: false,
              ),
            ]),

            const SizedBox(height: AppSpacing.md),

            // ── Danger zone ─────────────────────────────────────────
            _SectionHeader('Danger Zone'),
            _SettingsCard(children: [
              _NavTile(
                icon: Icons.delete_outline,
                label: 'Delete Account',
                labelColor: AppColors.error,
                iconColor: AppColors.error,
                onTap: () => _showDeleteAccountSheet(context),
                showDivider: false,
              ),
            ]),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordSheet(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: AppSpacing.screenPadding,
            right: AppSpacing.screenPadding,
            top: AppSpacing.md),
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
            Text('Change Password',
                style: AppTextStyles.heading3
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            _PasswordField(controller: currentCtrl, hint: 'Current Password'),
            const SizedBox(height: AppSpacing.sm),
            _PasswordField(controller: newCtrl, hint: 'New Password'),
            const SizedBox(height: AppSpacing.sm),
            _PasswordField(controller: confirmCtrl, hint: 'Confirm New Password'),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill)),
                  elevation: 0,
                ),
                child: Text('Save',
                    style: AppTextStyles.button
                        .copyWith(color: Colors.white)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountSheet(BuildContext context) {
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
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  shape: BoxShape.circle),
              child: const Icon(Icons.delete_outline,
                  color: AppColors.error, size: 32),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Delete Account',
                style: AppTextStyles.heading3
                    .copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'This action is permanent and cannot be undone. All your data will be deleted.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill)),
                  elevation: 0,
                ),
                child: Text('Yes, Delete',
                    style: AppTextStyles.button
                        .copyWith(color: Colors.white)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill)),
                ),
                child: Text('Cancel',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.textPrimary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable widgets ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
          AppSpacing.xs, AppSpacing.screenPadding, AppSpacing.xs),
      child: Text(text,
          style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(children: children),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? labelColor;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool showDivider;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.iconColor,
    this.trailing,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.md),
            child: Row(
              children: [
                Icon(icon,
                    color: iconColor ?? AppColors.textPrimary,
                    size: AppDimensions.iconMedium),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(label,
                      style: AppTextStyles.bodyLarge.copyWith(
                          color: labelColor ?? AppColors.textPrimary)),
                ),
                trailing ??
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
              indent: AppSpacing.md + AppDimensions.iconMedium + AppSpacing.md,
              color: AppColors.border),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showDivider;

  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Icon(icon,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconMedium),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.bodyLarge),
                    Text(subtitle, style: AppTextStyles.caption),
                  ],
                ),
              ),
              Switch(
                  value: value,
                  onChanged: onChanged,
                  activeColor: AppColors.primary),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
              height: 1,
              thickness: 1,
              indent: AppSpacing.md + AppDimensions.iconMedium + AppSpacing.md,
              color: AppColors.border),
      ],
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  const _PasswordField({required this.controller, required this.hint});

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppTextStyles.bodyMedium,
        filled: true,
        fillColor: AppColors.inputFill,
        suffixIcon: IconButton(
          icon: Icon(
              _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: AppColors.textSecondary,
              size: 20),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
