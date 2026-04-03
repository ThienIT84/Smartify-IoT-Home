import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class HomeMember {
  final String name;
  final String email;
  final String role;
  final Color avatarColor;
  const HomeMember({
    required this.name,
    required this.email,
    required this.role,
    required this.avatarColor,
  });
}

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  // Tab: 0 = Invite via Email, 1 = Invite via QR Code
  int _tab = 0;
  String _selectedRole = 'Member';
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _sendInvite() {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) return;

    // Derive a display name from email (part before @)
    final namePart = email.split('@').first;
    final displayName = namePart
        .split(RegExp(r'[._]'))
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    final newMember = HomeMember(
      name: displayName,
      email: '${email.length > 22 ? '${email.substring(0, 22)}...' : email}',
      role: _selectedRole,
      avatarColor: const Color(0xFFFFB74D),
    );

    _showInviteSentSheet(email, newMember);
  }

  void _showInviteSentSheet(String email, HomeMember member) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _InviteSentSheet(email: email),
    );

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        Navigator.of(context).pop(); // close sheet
        Navigator.of(context).pop(member); // return member to HomeDetailScreen
      }
    });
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
        title: Text('Add Member',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Tab switcher ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              ),
              child: Row(
                children: [
                  _TabButton(
                    label: 'Invite via Email',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _TabButton(
                    label: 'Invite via QR Code',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _tab == 0 ? _buildEmailTab() : _buildQrTab(),
          ),

          // ── Bottom action button ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
            child: SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _tab == 0 ? _sendInvite : _showShareSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text(
                  _tab == 0 ? 'Send Invite' : 'Share Invite',
                  style: AppTextStyles.button,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email',
                style: AppTextStyles.label
                    .copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: AppSpacing.sm),

            // Email field
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.inputFill,
                prefixIcon: const Icon(Icons.email_outlined,
                    color: AppColors.textSecondary,
                    size: AppDimensions.iconMedium),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.md),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Text('Select Role',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textSecondary, fontSize: 13)),

            const SizedBox(height: AppSpacing.sm),

            // Role options
            _RoleOption(
              label: 'Admin',
              description:
                  'Manage devices & rooms, manage members, & manage smart scenes',
              selected: _selectedRole == 'Admin',
              onTap: () => setState(() => _selectedRole = 'Admin'),
            ),

            const Divider(height: 1, color: AppColors.border),

            _RoleOption(
              label: 'Member',
              description: 'Use devices, use smart scenes',
              selected: _selectedRole == 'Member',
              onTap: () => setState(() => _selectedRole = 'Member'),
            ),
          ],
        ),
      ),
    );
  }

  // Invitation code — mock, replace with real generation later
  static const _inviteCode = 'F6Z9K4X7';

  void _showShareSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => const _ShareSheet(),
    );
  }

  Widget _buildQrTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        children: [
          // ── QR card ─────────────────────────────────────────────
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                // QR code — drawn with CustomPaint (no external package)
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.border),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: CustomPaint(
                    painter: _QrPainter(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(_inviteCode,
                    style: AppTextStyles.heading3.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3)),
                const SizedBox(height: 4),
                Text('Invitation Code',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── Role selection ───────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(top: AppSpacing.sm, bottom: 4),
                  child: Text('Select Role',
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary, fontSize: 13)),
                ),
                _RoleOption(
                  label: 'Admin',
                  description:
                      'Manage devices & rooms, manage members, & manage smart scenes',
                  selected: _selectedRole == 'Admin',
                  onTap: () => setState(() => _selectedRole = 'Admin'),
                ),
                const Divider(height: 1, color: AppColors.border),
                _RoleOption(
                  label: 'Member',
                  description: 'Use devices, use smart scenes',
                  selected: _selectedRole == 'Member',
                  onTap: () => setState(() => _selectedRole = 'Member'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

// ─── Tab button ───────────────────────────────────────────────────────────────

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.buttonSmall.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Role option ──────────────────────────────────────────────────────────────

class _RoleOption extends StatelessWidget {
  final String label;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  const _RoleOption({
    required this.label,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<bool>(
              value: true,
              groupValue: selected,
              onChanged: (_) => onTap(),
              activeColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppTextStyles.label.copyWith(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(description,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Invite sent bottom sheet ─────────────────────────────────────────────────

class _InviteSentSheet extends StatelessWidget {
  final String email;
  const _InviteSentSheet({required this.email});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check,
                color: Colors.white, size: AppDimensions.iconLarge),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'An invitation has been sent to\n"$email"',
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

// ─── QR painter (mock pattern, no external package) ──────────────────────────

class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final cell = size.width / 21;

    // Simplified QR-like pattern — 3 finder squares + random fill
    void drawFinder(double ox, double oy) {
      canvas.drawRect(Rect.fromLTWH(ox, oy, cell * 7, cell * 7), paint);
      canvas.drawRect(
          Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5),
          Paint()..color = Colors.white);
      canvas.drawRect(
          Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3),
          paint);
    }

    drawFinder(0, 0);
    drawFinder(size.width - cell * 7, 0);
    drawFinder(0, size.height - cell * 7);

    // Data area dots
    final rng = [
      [8, 2], [10, 2], [12, 3], [9, 4], [11, 5], [13, 4],
      [8, 6], [10, 7], [12, 6], [14, 7], [9, 8], [11, 9],
      [13, 8], [15, 9], [8, 10], [10, 11], [12, 10], [14, 11],
      [16, 10], [9, 12], [11, 13], [13, 12], [15, 13], [17, 12],
      [2, 9], [3, 11], [4, 10], [5, 12], [6, 11], [2, 13],
      [4, 14], [3, 15], [5, 16], [6, 15], [2, 17], [4, 18],
      [8, 14], [10, 15], [12, 14], [14, 15], [16, 14], [18, 15],
      [9, 16], [11, 17], [13, 16], [15, 17], [17, 16], [19, 17],
      [8, 18], [10, 19], [12, 18], [14, 19], [16, 18], [18, 19],
    ];
    for (final p in rng) {
      canvas.drawRect(
          Rect.fromLTWH(p[0] * cell, p[1] * cell, cell * 0.9, cell * 0.9),
          paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Share bottom sheet ───────────────────────────────────────────────────────

class _ShareSheet extends StatelessWidget {
  const _ShareSheet();

  static const _recentPeople = [
    _SharePerson('Jenny\nWilson', Color(0xFFE57373), Icons.chat_bubble),
    _SharePerson('Kristin\nWatson', Color(0xFF7986CB), Icons.facebook),
    _SharePerson('Clinton\nMcclure', Color(0xFF4DB6AC), Icons.camera_alt),
    _SharePerson('Sarah\nWilona', Color(0xFFFFB74D), Icons.chat_bubble),
    _SharePerson('Alex\nHers', Color(0xFF81C784), Icons.send),
  ];

  static const _socialApps = [
    _SocialApp('WhatsApp', Color(0xFF25D366), Icons.chat_bubble),
    _SocialApp('Facebook', Color(0xFF1877F2), Icons.facebook),
    _SocialApp('Instagram', Color(0xFFE1306C), Icons.camera_alt),
    _SocialApp('Telegram', Color(0xFF0088CC), Icons.send),
    _SocialApp('Twitter', Color(0xFF1DA1F2), Icons.flutter_dash),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Center(
            child: Text('Share',
                style: AppTextStyles.heading3
                    .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          ),

          const SizedBox(height: AppSpacing.md),

          // Recent people
          Text('Recent people',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: AppSpacing.sm),

          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _recentPeople.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppSpacing.md),
              itemBuilder: (_, i) => _PersonItem(person: _recentPeople[i]),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Social media
          Text('Social media',
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: AppSpacing.sm),

          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _socialApps.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppSpacing.md),
              itemBuilder: (_, i) => _AppItem(app: _socialApps[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SharePerson {
  final String name;
  final Color color;
  final IconData badge;
  const _SharePerson(this.name, this.color, this.badge);
}

class _PersonItem extends StatelessWidget {
  final _SharePerson person;
  const _PersonItem({required this.person});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: SizedBox(
        width: 60,
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: person.color.withOpacity(0.25),
                  child: Icon(Icons.person,
                      color: person.color, size: AppDimensions.iconLarge),
                ),
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      color: person.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Icon(person.badge,
                        color: Colors.white, size: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(person.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textPrimary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _SocialApp {
  final String name;
  final Color color;
  final IconData icon;
  const _SocialApp(this.name, this.color, this.icon);
}

class _AppItem extends StatelessWidget {
  final _SocialApp app;
  const _AppItem({required this.app});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: app.color,
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Icon(app.icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 6),
            Text(app.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.textPrimary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
