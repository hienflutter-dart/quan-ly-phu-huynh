import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Gradient nền giống ảnh (tím -> lam)
  static const Color gradientStart = Color(0xFF8E59FF);
  static const Color gradientEnd   = Color(0xFF4B79FF);

  // Màu bề mặt thẻ/nút
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1F2440);
  static const Color hint = Color(0xFF6B7280);
  static const Color brand = Color(0xFF2ECC71); // xanh nút Đăng nhập
  static const Color danger = Color(0xFFE74C3C); // nút xóa
  static const Color info = Color(0xFF2F86EB);
}

class AppTheme {
  static ThemeData theme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
      secondary: AppColors.info,
    ),
    textTheme: GoogleFonts.quicksandTextTheme().copyWith(
      bodyMedium: GoogleFonts.quicksand(
          fontSize: 16, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
      titleLarge: GoogleFonts.quicksand(
          fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );

  // Widget nền gradient bọc quanh body để dùng ở mọi trang
  static Widget gradientBackground({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child,
    );
  }

  // Thẻ trắng bo tròn + bóng nhẹ
  static BoxDecoration cardDecoration = BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 6)),
    ],
  );
}
