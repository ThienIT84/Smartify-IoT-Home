import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'home_detail_screen.dart';
import 'create_home_screen.dart';
import 'join_home_screen.dart';

class HomeManagementScreen extends StatefulWidget {
  const HomeManagementScreen({super.key});

  @override
  State<HomeManagementScreen> createState() => _HomeManagementScreenState();
}

class _HomeManagementScreenState extends State<HomeManagementScreen> {
  final List<String> _homes = [
    'My Home',
    'My Apartment',
    'My Office',
    "My Parents' House",
    'My Garden',
  ];

  void _openCreateHome() async {
    final newName = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const CreateHomeScreen()),
    );
    if (newName != null && newName.isNotEmpty) {
      setState(() => _homes.add(newName));
    }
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
        title: Text('Home Management',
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
            // ── Home list card ────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _homes.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  thickness: 1,
                  indent: AppSpacing.md,
                  endIndent: AppSpacing.md,
                  color: AppColors.border,
                ),
                itemBuilder: (context, index) =>
                    _HomeTile(name: _homes[index]),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Create a Home ─────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _openCreateHome,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text('Create a Home', style: AppTextStyles.button),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Join a Home ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: OutlinedButton(
                onPressed: () async {
                  final joined = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const JoinHomeScanScreen()),
                  );
                  if (joined != null && joined.isNotEmpty) {
                    setState(() => _homes.add(joined));
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(
                      color: AppColors.primary,
                      width: AppDimensions.cardBorderWidth),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text('Join a Home',
                    style: AppTextStyles.button
                        .copyWith(color: AppColors.primary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Home tile ────────────────────────────────────────────────────────────────

class _HomeTile extends StatelessWidget {
  final String name;
  const _HomeTile({required this.name});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HomeDetailScreen(homeName: name)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md + 2),
        child: Row(
          children: [
            Expanded(
              child: Text(name,
                  style: AppTextStyles.label
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w500)),
            ),
            const Icon(Icons.chevron_right,
                color: AppColors.textTertiary,
                size: AppDimensions.iconMedium),
          ],
        ),
      ),
    );
  }
}
