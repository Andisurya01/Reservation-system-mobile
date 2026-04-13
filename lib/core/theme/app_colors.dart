import 'package:flutter/material.dart';

/// Semua warna diextract dari desain Figma
/// Gunakan class ini — jangan hardcode color di widget
abstract class AppColors {
  // ─── Primary Brand ────────────────────────────────────────────────────────
  static const primary = Color(0xFF2563EB);       // Blue utama (tombol, link, aksen)
  static const primaryLight = Color(0xFFEFF6FF);  // Background tint biru muda
  static const primaryDark = Color(0xFF1D4ED8);   // Hover/pressed state

  // ─── Background ───────────────────────────────────────────────────────────
  static const background = Color(0xFFF8FAFC);    // Background halaman utama
  static const surface = Color(0xFFFFFFFF);        // Card, input background
  static const surfaceVariant = Color(0xFFF1F5F9); // Divider, subtle bg

  // ─── Text ─────────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFF0F172A);   // Heading, label utama
  static const textSecondary = Color(0xFF64748B); // Subtitle, placeholder
  static const textHint = Color(0xFF94A3B8);      // Placeholder input

  // ─── Border ───────────────────────────────────────────────────────────────
  static const border = Color(0xFFE2E8F0);         // Border input default
  static const borderFocus = Color(0xFF2563EB);    // Border input focus
  static const borderError = Color(0xFFEF4444);    // Border input error

  // ─── Status ───────────────────────────────────────────────────────────────
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEF2F2);
  static const success = Color(0xFF22C55E);
  static const successLight = Color(0xFFF0FDF4);
  static const warning = Color(0xFFF59E0B);

  // ─── Password Strength ────────────────────────────────────────────────────
  static const strengthWeak = Color(0xFFEF4444);
  static const strengthMedium = Color(0xFFF59E0B);
  static const strengthStrong = Color(0xFF22C55E);

  // ─── Social Login ─────────────────────────────────────────────────────────
  static const googleBorder = Color(0xFFE2E8F0);
  static const githubBorder = Color(0xFFE2E8F0);

  // ─── Disabled ─────────────────────────────────────────────────────────────
  static const disabled = Color(0xFFCBD5E1);
  static const disabledText = Color(0xFF94A3B8);

  // ─── Icon ─────────────────────────────────────────────────────────────────
  static const iconPrimary = Color(0xFF2563EB);
  static const iconSecondary = Color(0xFF64748B);
}