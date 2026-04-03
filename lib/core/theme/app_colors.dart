import 'package:flutter/material.dart';

/// Centralized color definitions - đồng bộ với Smartify design system.
class AppColors {
  AppColors._();

  // ── Primary ──────────────────────────────────────────────────────────────
  // Màu xanh chủ đạo từ Smartify design kit (#2E5BFF)
  static const Color primary = Color(0xFF2E5BFF);
  static const Color primaryLight = Color(0xFFEEF1FF);   // tint nhạt cho bg icon và buttons
  static const Color primaryFaint = Color(0xFFF5F7FF);   // spinner track, badge bg

  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const Color backgroundWhite = Colors.white;     
  static const Color backgroundGrey = Color(0xFFF9FAFB); 
  static const Color surface = Colors.white;             

  // Input fill — xám cực nhẹ
  static const Color inputFill = Color(0xFFF8FAFC);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF1E293B); // Slate 800
  static const Color textSecondary = Color(0xFF64748B); // Slate 500
  static const Color textTertiary  = Color(0xFF94A3B8); // Slate 400
  static const Color textLink      = primary;           // clickable text

  // Person icon màu xanh xám (signup title)
  static const Color iconPerson = Color(0xFF6B8EAE);

  // ── Borders ──────────────────────────────────────────────────────────────
  static const Color border       = Color(0xFFE2E8F0); 
  static const Color borderLight  = Color(0xFFF1F5F9); 
  static const Color borderActive = primary;

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color error   = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // ── Social ───────────────────────────────────────────────────────────────
  static const Color google   = Color(0xFF4285F4);
  static const Color apple    = Color(0xFF000000);
  static const Color facebook = Color(0xFF1877F2);
  static const Color twitter  = Color(0xFF1DA1F2);

  // ── Semantic aliases (backward compat) ───────────────────────────────────
  /// Alias cho màn hình cần background xám (onboarding, setup)
  static const Color background = backgroundGrey;
}
