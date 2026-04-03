import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'add_member_screen.dart';

// Result returned to HomeDetailScreen
enum MemberDetailResult { removed }

class MemberDetailScreen extends StatefulWidget {
  final HomeMember member;
  const MemberDetailScreen({super.key, required this.member});

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> {
  late String _role;

  @override
  void initState() {
    super.initState();
    _role = widget.member.role;
  }

  // ── Set Role bottom sheet ─────────────────────────────────────────────────
  void _showSetRoleSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _SetRoleSheet(
        currentRole: _role,
        memberName: widget.member.name,
        onSave: (role) {
          setState(() => _role = role);
          Navigator.pop(context);
        },
      ),
    );
  }

  // ── Remove Member flow ────────────────────────────────────────────────────
  void _showRemoveConfirm() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _RemoveConfirmSheet(
        memberName: widget.member.name,
        onConfirm: () {
          Navigator.pop(context); // close confirm sheet
          _showRemoveSuccess();
        },
      ),
    );
  }

  void _showRemoveSuccess() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _RemoveSuccessSheet(memberName: widget.member.name),
    );
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        Navigator.of(context).pop(); // close success sheet
        Navigator.of(context).pop(MemberDetailResult.removed);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final isOwner = member.role == 'Owner';

    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Home Member',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textSecondary,
                size: AppDimensions.iconMedium),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            // ── Profile card ──────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Column(
                children: [
                  // Avatar + name + email
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md, AppSpacing.lg,
                        AppSpacing.md, AppSpacing.md),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor:
                              member.avatarColor.withOpacity(0.25),
                          child: Icon(Icons.person,
                              color: member.avatarColor,
                              size: AppDimensions.iconXLarge),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(member.name,
                            style: AppTextStyles.heading3.copyWith(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(member.email,
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),

                  const Divider(
                      height: 1, thickness: 1, color: AppColors.border),

                  // Role row
                  InkWell(
                    onTap: isOwner ? null : _showSetRoleSheet,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md + 2),
                      child: Row(
                        children: [
                          Text('Role',
                              style: AppTextStyles.label.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500)),
                          const Spacer(),
                          Text(_role,
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 14)),
                          if (!isOwner) ...[
                            const SizedBox(width: AppSpacing.xs),
                            const Icon(Icons.chevron_right,
                                color: AppColors.textTertiary,
                                size: AppDimensions.iconMedium),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Remove Member button (hidden for Owner) ───────────
            if (!isOwner)
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: OutlinedButton(
                  onPressed: _showRemoveConfirm,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(
                        color: AppColors.error,
                        width: AppDimensions.cardBorderWidth),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusPill),
                    ),
                  ),
                  child: Text('Remove Member',
                      style: AppTextStyles.button
                          .copyWith(color: AppColors.error)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Set Role bottom sheet ────────────────────────────────────────────────────

class _SetRoleSheet extends StatefulWidget {
  final String currentRole;
  final String memberName;
  final ValueChanged<String> onSave;
  const _SetRoleSheet(
      {required this.currentRole,
      required this.memberName,
      required this.onSave});

  @override
  State<_SetRoleSheet> createState() => _SetRoleSheetState();
}

class _SetRoleSheetState extends State<_SetRoleSheet> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentRole;
  }

  static const _roles = [
    _RoleInfo('Admin', 'Manage devices & rooms, manage members, & manage smart scenes'),
    _RoleInfo('Member', 'Use devices, use smart scenes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Text('Set Role',
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),

          const SizedBox(height: AppSpacing.xs),

          Text('for ${widget.memberName}',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),

          const SizedBox(height: AppSpacing.md),

          Container(
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: Column(
              children: _roles.map((r) {
                final isLast = r == _roles.last;
                return Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium),
                      onTap: () => setState(() => _selected = r.label),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Radio<String>(
                              value: r.label,
                              groupValue: _selected,
                              onChanged: (v) =>
                                  setState(() => _selected = v!),
                              activeColor: AppColors.primary,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(r.label,
                                      style: AppTextStyles.label.copyWith(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(r.description,
                                      style: AppTextStyles.caption.copyWith(
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Divider(
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                          color: AppColors.border),
                  ],
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      backgroundColor: AppColors.primaryLight,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Cancel',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.primary)),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: () => widget.onSave(_selected),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Save', style: AppTextStyles.button),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoleInfo {
  final String label;
  final String description;
  const _RoleInfo(this.label, this.description);
}

// ─── Remove confirm sheet ─────────────────────────────────────────────────────

class _RemoveConfirmSheet extends StatelessWidget {
  final String memberName;
  final VoidCallback onConfirm;
  const _RemoveConfirmSheet(
      {required this.memberName, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Text('Remove Member',
              style: AppTextStyles.heading3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error)),

          const Divider(height: AppSpacing.lg, color: AppColors.border),

          Text(
            'Are you sure you want to remove\n"$memberName" ?',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge
                .copyWith(fontWeight: FontWeight.w500, fontSize: 15),
          ),

          const SizedBox(height: AppSpacing.lg),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      backgroundColor: AppColors.primaryLight,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Cancel',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.primary)),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SizedBox(
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Yes, Remove', style: AppTextStyles.button),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Remove success sheet ─────────────────────────────────────────────────────

class _RemoveSuccessSheet extends StatelessWidget {
  final String memberName;
  const _RemoveSuccessSheet({required this.memberName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: 64, height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check,
                color: Colors.white, size: AppDimensions.iconLarge),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '"$memberName" has been removed!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge
                .copyWith(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
