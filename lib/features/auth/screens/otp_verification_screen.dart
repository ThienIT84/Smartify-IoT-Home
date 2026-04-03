import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_dimensions.dart';
import 'reset_password_screen.dart';

/// Bước 2: Nhập mã OTP 4 chữ số — custom numpad như design.
class OtpVerificationScreen extends StatefulWidget {
  final String email;

  const OtpVerificationScreen({super.key, required this.email});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<String> _digits = [];
  static const int _otpLength = 4;
  static const int _resendSeconds = 60;

  int _countdown = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown <= 0) {
        t.cancel();
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _onKey(String key) {
    if (key == '⌫') {
      if (_digits.isNotEmpty) setState(() => _digits.removeLast());
      return;
    }
    if (_digits.length >= _otpLength) return;
    setState(() => _digits.add(key));

    // Auto-submit khi đủ 4 chữ số
    if (_digits.length == _otpLength) {
      Future.delayed(const Duration(milliseconds: 200), _verify);
    }
  }

  void _verify() {
    final otp = _digits.join();
    // Supabase OTP verification sẽ được xử lý ở đây
    // Hiện tại navigate thẳng để demo flow
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(
          email: widget.email,
          otp: otp,
        ),
      ),
    );
  }

  void _resend() {
    if (_countdown > 0) return;
    setState(() => _digits.clear());
    _startCountdown();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã gửi lại mã OTP')),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.md,
                AppSpacing.screenPadding,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                      size: AppDimensions.iconMedium,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const Text('Enter OTP Code 🔒',
                      style: AppTextStyles.heading1),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Please check your email inbox for a message from Smartify. Enter the one-time verification code below.',
                    style: AppTextStyles.subtitle,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // ── OTP boxes ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(_otpLength, (i) {
                  final filled = i < _digits.length;
                  final active = i == _digits.length;
                  return Container(
                    width: 64,
                    height: 64,
                    margin: const EdgeInsets.only(right: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMedium),
                      border: Border.all(
                        color: active
                            ? AppColors.borderActive
                            : AppColors.border,
                        width: active
                            ? AppDimensions.cardBorderWidthActive
                            : AppDimensions.cardBorderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: filled
                        ? Text(
                            _digits[i],
                            style: AppTextStyles.heading2,
                          )
                        : null,
                  );
                }),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Resend countdown ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding),
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTextStyles.bodyMedium,
                      children: [
                        const TextSpan(text: 'You can resend the code in '),
                        TextSpan(
                          text: '$_countdown seconds',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: _resend,
                    child: Text(
                      'Resend code',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: _countdown == 0
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ── Custom numpad ─────────────────────────────────────────────────
            _Numpad(onKey: _onKey),

            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

// ─── Custom numpad ────────────────────────────────────────────────────────────

class _Numpad extends StatelessWidget {
  final ValueChanged<String> onKey;

  const _Numpad({required this.onKey});

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['*', '0', '⌫'],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding),
      child: Column(
        children: _keys.map((row) {
          return Padding(
            padding:
                const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: row.map((key) => _NumKey(label: key, onTap: onKey)).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String label;
  final ValueChanged<String> onTap;

  const _NumKey({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isBackspace = label == '⌫';
    final isStar = label == '*';

    return GestureDetector(
      onTap: () => onTap(label),
      child: SizedBox(
        width: 80,
        height: 56,
        child: Center(
          child: isBackspace
              ? const Icon(
                  Icons.backspace_outlined,
                  color: AppColors.textPrimary,
                  size: AppDimensions.iconMedium,
                )
              : isStar
                  ? const SizedBox.shrink()
                  : Text(
                      label,
                      style: AppTextStyles.heading3.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
        ),
      ),
    );
  }
}
