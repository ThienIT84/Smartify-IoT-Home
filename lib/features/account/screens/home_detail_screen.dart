import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'room_management_screen.dart';
import 'add_member_screen.dart';
import 'member_detail_screen.dart';

class HomeDetailScreen extends StatefulWidget {
  final String homeName;
  const HomeDetailScreen({super.key, required this.homeName});

  @override
  State<HomeDetailScreen> createState() => _HomeDetailScreenState();
}

class _HomeDetailScreenState extends State<HomeDetailScreen> {
  late String _homeName;
  List<String> _rooms = [
    'Living Room', 'Bedroom', 'Bathroom', 'Kitchen', 'Dining Room', 'Backyard',
  ];
  List<HomeMember> _members = const [
    HomeMember(name: 'Andrew Ainsley (You)', email: 'andrew.ainsley@yourdom...', role: 'Owner', avatarColor: Colors.brown),
    HomeMember(name: 'Jenny Wilson', email: 'jenny.wilson@yourdomain...', role: 'Admin', avatarColor: Color(0xFFE57373)),
    HomeMember(name: 'Robert Hawkins', email: 'robert.hawkins@yourdo...', role: 'Member', avatarColor: Color(0xFF7986CB)),
  ];

  @override
  void initState() {
    super.initState();
    _homeName = widget.homeName;
  }

  void _openRoomManagement() async {
    final updated = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(builder: (_) => RoomManagementScreen(rooms: _rooms)),
    );
    if (updated != null) setState(() => _rooms = updated);
  }

  void _openAddMember() async {
    final newMember = await Navigator.push<HomeMember>(
      context,
      MaterialPageRoute(builder: (_) => const AddMemberScreen()),
    );
    if (newMember != null) {
      setState(() => _members = [..._members, newMember]);
    }
  }

  void _openMemberDetail(int index) async {
    final result = await Navigator.push<MemberDetailResult>(
      context,
      MaterialPageRoute(
          builder: (_) => MemberDetailScreen(member: _members[index])),
    );
    if (result == MemberDetailResult.removed) {
      setState(() {
        final list = List<HomeMember>.from(_members);
        list.removeAt(index);
        _members = list;
      });
    }
  }

  void _showEditHomeNameSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _HomeNameSheet(
        initialName: _homeName,
        onSave: (name) {
          setState(() => _homeName = name);
          Navigator.pop(context);
        },
      ),
    );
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
        title: Text(_homeName,
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert,
                color: AppColors.textSecondary, size: AppDimensions.iconMedium),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            // ── Info card ───────────────────────────────────────────
            _InfoCard(
              items: [
                _InfoItem(
                  label: 'Home Name',
                  value: _homeName,
                  onTap: _showEditHomeNameSheet,
                ),
                _InfoItem(
                  label: 'Room Management',
                  value: '${_rooms.length} Room(s)',
                  onTap: _openRoomManagement,
                ),
                _InfoItem(label: 'Device Management', value: '37 Device(s)'),
                _InfoItem(label: 'Location', value: '701 7th Ave...'),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Members card ────────────────────────────────────────
            _MembersCard(
              members: _members,
              onAddTap: _openAddMember,
              onMemberTap: _openMemberDetail,
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Delete Home ─────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: OutlinedButton(
                onPressed: () => _confirmDelete(context),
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
                child: Text('Delete Home',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.error)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _DeleteHomeConfirmSheet(
        homeName: _homeName,
        onConfirm: () {
          Navigator.pop(context); // close confirm sheet
          _showDeleteSuccess();
        },
      ),
    );
  }

  void _showDeleteSuccess() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _DeleteHomeSuccessSheet(homeName: _homeName),
    );
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        Navigator.of(context).pop(); // close success sheet
        Navigator.of(context).pop(); // back to HomeManagementScreen
      }
    });
  }
}

// ─── Info card ────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1, thickness: 1,
          indent: AppSpacing.md, endIndent: AppSpacing.md,
          color: AppColors.border,
        ),
        itemBuilder: (_, i) => _InfoTile(item: items[i]),
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  final VoidCallback? onTap;
  const _InfoItem({required this.label, required this.value, this.onTap});
}

class _InfoTile extends StatelessWidget {
  final _InfoItem item;
  const _InfoTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md + 2),
        child: Row(
          children: [
            Text(item.label,
                style: AppTextStyles.label
                    .copyWith(fontSize: 15, fontWeight: FontWeight.w500)),
            const Spacer(),
            Text(item.value,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium),
          ],
        ),
      ),
    );
  }
}

// ─── Members card ─────────────────────────────────────────────────────────────

class _MembersCard extends StatelessWidget {
  final List<HomeMember> members;
  final VoidCallback onAddTap;
  final void Function(int index) onMemberTap;
  const _MembersCard({required this.members, required this.onAddTap, required this.onMemberTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Column(
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
            child: Row(
              children: [
                Text('Home Members (${members.length})',
                    style: AppTextStyles.label.copyWith(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const Spacer(),
                GestureDetector(
                  onTap: onAddTap,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add,
                        color: Colors.white, size: AppDimensions.iconMedium),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1,
              indent: AppSpacing.md, endIndent: AppSpacing.md,
              color: AppColors.border),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: members.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1, thickness: 1,
              indent: AppSpacing.md + 48, endIndent: AppSpacing.md,
              color: AppColors.border,
            ),
            itemBuilder: (_, i) => _MemberTile(
              member: members[i],
              onTap: () => onMemberTap(i),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final HomeMember member;
  final VoidCallback onTap;
  const _MemberTile({required this.member, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm + 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: member.avatarColor.withOpacity(0.3),
              child: Icon(Icons.person,
                  color: member.avatarColor, size: AppDimensions.iconMedium),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name,
                      style: AppTextStyles.label.copyWith(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(member.email,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Text(member.role,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium),
          ],
        ),
      ),
    );
  }
}

// ─── Home Name bottom sheet ───────────────────────────────────────────────────

class _HomeNameSheet extends StatefulWidget {
  final String initialName;
  final ValueChanged<String> onSave;
  const _HomeNameSheet({required this.initialName, required this.onSave});

  @override
  State<_HomeNameSheet> createState() => _HomeNameSheetState();
}

class _HomeNameSheetState extends State<_HomeNameSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg + bottom),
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

          Text('Home Name',
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),

          const SizedBox(height: AppSpacing.lg),

          // Text field
          TextField(
            controller: _ctrl,
            autofocus: true,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.md),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Buttons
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
                    onPressed: () {
                      final name = _ctrl.text.trim();
                      if (name.isNotEmpty) widget.onSave(name);
                    },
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

// ─── Delete Home confirm sheet ────────────────────────────────────────────────

class _DeleteHomeConfirmSheet extends StatelessWidget {
  final String homeName;
  final VoidCallback onConfirm;
  const _DeleteHomeConfirmSheet(
      {required this.homeName, required this.onConfirm});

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

          Text('Delete Home',
              style: AppTextStyles.heading3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error)),

          const Divider(height: AppSpacing.lg, color: AppColors.border),

          Text(
            'Are you sure you want to delete this home?',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge
                .copyWith(fontWeight: FontWeight.w600, fontSize: 15),
          ),

          const SizedBox(height: AppSpacing.sm),

          Text(
            'After the home is deleted, all members will be\nremoved, and all devices will be unpaired.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary, fontSize: 13),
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
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusPill),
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
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusPill),
                      ),
                    ),
                    child: Text('Yes, Delete', style: AppTextStyles.button),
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

// ─── Delete Home success sheet ────────────────────────────────────────────────

class _DeleteHomeSuccessSheet extends StatelessWidget {
  final String homeName;
  const _DeleteHomeSuccessSheet({required this.homeName});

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
            '"$homeName" has been successfully deleted!',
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
