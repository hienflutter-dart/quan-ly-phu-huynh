import 'package:flutter/material.dart';

/// Helper responsive đơn giản:
/// - mobile: <600, tablet: 600–1024, desktop: >1024
/// Cung cấp scale cho spacing, kích thước nút, font…
class UiScale {
  final BuildContext context;
  UiScale.of(this.context);

  double get shortest => MediaQuery.sizeOf(context).shortestSide;

  bool get isTablet => shortest >= 600 && shortest < 1024;
  bool get isDesktop => shortest >= 1024;
  bool get isMobile => shortest < 600;

  /// Hệ số scale cho kích thước
  double get s {
    if (isDesktop) return 1.35;
    if (isTablet) return 1.15;
    return 1.0;
  }

  /// Spacing chuẩn (8 * s)
  double get gap => 8 * s;

  /// Kích thước nút bàn phím
  Size get numKeySize => Size(88 * s, 64 * s);

  /// Kích thước ô PIN
  double get pinBox => 56 * s;

  /// Padding khối chính
  EdgeInsets get cardPadding =>
      EdgeInsets.symmetric(horizontal: 24 * s, vertical: 24 * s);

  /// Font scale phụ
  double font(double base) => base * (isDesktop ? 1.2 : isTablet ? 1.08 : 1.0);
}
