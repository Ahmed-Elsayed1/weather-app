import 'package:flutter/material.dart';

/// Central palette for app-owned colors that are not supplied by [ColorScheme].
abstract final class AppColors {
  static const primary = Color(0xFF1E63E9);
  static const primaryAction = Color(0xFF1764E8);
  static const primaryDisabled = Color(0xFF4F66A0);
  static const primaryIcon = Color(0xFF2563EB);
  static const illustrationAccent = Color(0xFF2F7DF6);

  static const headerGradientStart = Color(0xFF2C66E7);
  static const headerGradientMiddle = Color(0xFF86A8F2);
  static const headerGradientEnd = Color(0xFF84A6F1);

  static const surface = Color(0xFFFFFFFF);
  static const scaffoldBackground = Color(0xFFF4F8FF);
  static const pageBackground = Color(0xFFEAF3FF);
  static const cardShadow = Color(0x1A1E3A5F);

  static const textPrimary = Color(0xFF111827);
  static const textHeading = Color(0xFF15233F);
  static const textSecondary = Color(0xFF374151);
  static const textMuted = Color(0xFF4B5563);
  static const textMetric = Color(0xFF344054);
  static const textErrorBody = Color(0xFF3B4963);

  static const accent = Color(0xFFFFB020);

  static const tipBackground = Color(0xFFEFF5FF);
  static const tipBorder = Color(0xFFE5EEFF);
  static const tipTitle = Color(0xFF163B7A);
  static const tipMessage = Color(0xFF2B3A55);

  static const successBackground = Color(0xFFEAF8EC);
  static const successBorder = Color(0xFFD3EFD9);
  static const successIcon = Color(0xFF4CAF50);
  static const successTitle = Color(0xFF245E2B);
  static const successMessage = Color(0xFF2D4433);

  static const warningBackground = Color(0xFFFFF7E3);
  static const warningBorder = Color(0xFFFFE2A8);
  static const warningIcon = Color(0xFFF6A609);
  static const warningBannerIcon = Color(0xFFB26A00);
  static const warningTitle = Color(0xFF7A4B00);
  static const warningMessage = Color(0xFF3D3324);
}
