import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController(text: 'Andrew Ainsley');
  final _emailCtrl =
      TextEditingController(text: 'andrew.ainsley@yourdomain.com');
  final _phoneCtrl = TextEditingController(text: '+1 111 467 378 399');

  String _gender = 'Male';
  DateTime _birthdate = DateTime(1995, 12, 25);
  String _countryCode = '🇺🇸';

  static const _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthdate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _birthdate = picked);
  }

  void _showGenderSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXLarge)),
      ),
      builder: (_) => _GenderSheet(
        selected: _gender,
        onSelect: (g) {
          setState(() => _gender = g);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _onSave() {
    // TODO: persist to Supabase
    Navigator.pop(context);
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
        title: Text('My Profile',
            style: AppTextStyles.heading3
                .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.lg),

            // ── Avatar ──────────────────────────────────────────────
            Center(child: _AvatarPicker()),

            const SizedBox(height: AppSpacing.xl),

            // ── Full Name ───────────────────────────────────────────
            _FieldLabel('Full Name'),
            const SizedBox(height: AppSpacing.xs),
            _InputField(controller: _nameCtrl, hint: 'Full Name'),

            const SizedBox(height: AppSpacing.md),

            // ── Email ───────────────────────────────────────────────
            _FieldLabel('Email'),
            const SizedBox(height: AppSpacing.xs),
            _InputField(
              controller: _emailCtrl,
              hint: 'Email',
              prefixIcon: const Icon(Icons.email_outlined,
                  color: AppColors.textSecondary, size: 20),
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Phone Number ────────────────────────────────────────
            _FieldLabel('Phone Number'),
            const SizedBox(height: AppSpacing.xs),
            _PhoneField(
              controller: _phoneCtrl,
              countryCode: _countryCode,
              onCountryTap: () {}, // extend later
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Gender ──────────────────────────────────────────────
            _FieldLabel('Gender'),
            const SizedBox(height: AppSpacing.xs),
            _DropdownField(
              value: _gender,
              onTap: _showGenderSheet,
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Birthdate ───────────────────────────────────────────
            _FieldLabel('Birthdate'),
            const SizedBox(height: AppSpacing.xs),
            _DateField(date: _birthdate, onTap: _pickDate),

            const SizedBox(height: AppSpacing.xl),

            // ── Save button ─────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeight,
              child: ElevatedButton(
                onPressed: _onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusPill),
                  ),
                  elevation: 0,
                ),
                child: Text('Save',
                    style: AppTextStyles.button.copyWith(color: Colors.white)),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

// ─── Avatar picker ────────────────────────────────────────────────────────────

class _AvatarPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: AppColors.inputFill,
          child: Icon(Icons.person,
              color: AppColors.textSecondary, size: 56),
        ),
        Positioned(
          bottom: 0,
          right: -4,
          child: GestureDetector(
            onTap: () {}, // TODO: image picker
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.edit, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Reusable field widgets ───────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: AppTextStyles.label
            .copyWith(fontWeight: FontWeight.w600, fontSize: 14));
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Widget? prefixIcon;
  final TextInputType? keyboardType;

  const _InputField({
    required this.controller,
    required this.hint,
    this.prefixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyMedium,
        prefixIcon: prefixIcon,
        filled: true,
        fillColor: AppColors.inputFill,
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
          borderSide: const BorderSide(
              color: AppColors.primary,
              width: AppDimensions.cardBorderWidthActive),
        ),
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String countryCode;
  final VoidCallback onCountryTap;

  const _PhoneField({
    required this.controller,
    required this.countryCode,
    required this.onCountryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      ),
      child: Row(
        children: [
          // Country selector
          GestureDetector(
            onTap: onCountryTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.md),
              child: Row(
                children: [
                  Text(countryCode, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.textSecondary, size: 18),
                ],
              ),
            ),
          ),
          Container(width: 1, height: 24, color: AppColors.borderLight),
          // Phone input
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              style:
                  AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _DropdownField({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(value,
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.textPrimary)),
            ),
            const Icon(Icons.keyboard_arrow_down,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateField({required this.date, required this.onTap});

  String get _formatted =>
      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(_formatted,
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.textPrimary)),
            ),
            const Icon(Icons.calendar_month_outlined,
                color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Gender bottom sheet ──────────────────────────────────────────────────────

class _GenderSheet extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _GenderSheet({required this.selected, required this.onSelect});

  static const _options = ['Male', 'Female', 'Other', 'Prefer not to say'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding, AppSpacing.md,
          AppSpacing.screenPadding, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Select Gender',
              style: AppTextStyles.heading3
                  .copyWith(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.md),
          ..._options.map((g) => _GenderOption(
                label: g,
                selected: g == selected,
                onTap: () => onSelect(g),
              )),
        ],
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenderOption(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md - 2),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: AppTextStyles.bodyLarge.copyWith(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal)),
            ),
            if (selected)
              const Icon(Icons.check_circle,
                  color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
