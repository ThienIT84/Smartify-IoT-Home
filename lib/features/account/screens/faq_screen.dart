import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _selectedCategory = 'General';
  String _search = '';
  int? _expandedIndex;

  static const _categories = ['General', 'Account', 'Services', 'Home', 'Device'];

  static const _faqs = {
    'General': [
      _FaqItem('What is Smartify?',
          'Smartify is a user-friendly smart home application that enables seamless control and automation of connected devices, enhancing your living experience through innovative technology.'),
      _FaqItem('How do I add a new device?',
          'Go to the Dashboard, tap the "+" button, and follow the device setup wizard to connect your new smart device.'),
      _FaqItem('How do I create an automation?',
          'Navigate to the Smart tab, tap "Create Automation", then define your trigger conditions and actions.'),
      _FaqItem("What's the 'Tap-to-Run' feature?",
          'Tap-to-Run lets you manually trigger a scene or automation with a single tap from the Smart tab.'),
      _FaqItem('Can I use Smartify offline?',
          'Basic device control works offline via local network. Cloud features like history and remote access require internet.'),
      _FaqItem('How can I reset my password?',
          'Go to Account → Account & Security → Change Password, or use "Forgot Password" on the login screen.'),
    ],
    'Account': [
      _FaqItem('How do I change my email?',
          'Go to Account → Account & Security → Change Email and follow the verification steps.'),
      _FaqItem('Can I have multiple homes?',
          'Yes, you can create or join multiple homes from Account → Home Management.'),
      _FaqItem('How do I delete my account?',
          'Go to Account → Account & Security → Delete Account. This action is permanent.'),
    ],
    'Services': [
      _FaqItem('What voice assistants are supported?',
          'Smartify supports Google Assistant, Amazon Alexa, Microsoft Cortana, Samsung Bixby, and Naver Clova.'),
      _FaqItem('Is my data secure?',
          'Yes, all data is encrypted in transit and at rest. We use Supabase with Row Level Security policies.'),
    ],
    'Home': [
      _FaqItem('How do I add rooms?',
          'Go to Account → Home Management → select your home → Room Management → Add Room.'),
      _FaqItem('How do I invite members?',
          'Open your home details, tap the "+" next to Members, and invite via email or QR code.'),
    ],
    'Device': [
      _FaqItem('Why is my device offline?',
          'Check that the device is powered on and connected to the same Wi-Fi network as your phone.'),
      _FaqItem('How do I remove a device?',
          'Long press the device card on the Dashboard and select "Remove Device".'),
    ],
  };

  List<_FaqItem> get _filtered {
    final list = _faqs[_selectedCategory] ?? [];
    if (_search.isEmpty) return list;
    return list
        .where((f) =>
            f.question.toLowerCase().contains(_search.toLowerCase()) ||
            f.answer.toLowerCase().contains(_search.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      
      appBar: AppBar(
        
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: AppDimensions.iconMedium),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('FAQ',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────────────
          Container(
            color: AppColors.backgroundWhite,
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                AppSpacing.sm, AppSpacing.screenPadding, AppSpacing.sm),
            child: TextField(
              onChanged: (v) => setState(() {
                _search = v;
                _expandedIndex = null;
              }),
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: AppTextStyles.bodyMedium,
                prefixIcon: const Icon(Icons.search,
                    color: AppColors.textTertiary, size: 20),
                filled: true,
                fillColor: AppColors.inputFill,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMedium),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),

          // ── Category chips ──────────────────────────────────────
          Container(
            color: AppColors.backgroundWhite,
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding),
              child: Row(
                children: _categories.map((cat) {
                  final selected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedCategory = cat;
                        _expandedIndex = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs + 2),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(
                              AppDimensions.radiusPill),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(cat,
                            style: AppTextStyles.label.copyWith(
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontSize: 13)),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // ── FAQ list ────────────────────────────────────────────
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) {
                final faq = items[i];
                final expanded = _expandedIndex == i;
                return GestureDetector(
                  onTap: () => setState(
                      () => _expandedIndex = expanded ? null : i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(faq.question,
                                  style: AppTextStyles.label.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                            ),
                            Icon(
                              expanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.textSecondary,
                              size: AppDimensions.iconMedium,
                            ),
                          ],
                        ),
                        if (expanded) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(faq.answer,
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.textSecondary,
                                      height: 1.6)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;
  const _FaqItem(this.question, this.answer);
}
