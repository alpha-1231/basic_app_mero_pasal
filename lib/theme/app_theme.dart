import 'package:flutter/material.dart';

/// Glassmorphism color palette inspired by frosted glass design.
class AppColors {
  // Ambient Blue Background
  static const Color bgBlue = Color(0xFFE8F0FE);
  static const Color bgBlueDark = Color(0xFFC5D8F0);

  // Cream Cards
  static const Color cream = Color(0xFFFFF8F0);
  static const Color creamGlass = Color(0xCCFFF8F0);
  static const Color creamBorder = Color(0xFFE8DCC8);

  // Dark Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF4A4A68);
  static const Color textTertiary = Color(0xFF8888A0);

  // Light Orange Top Bar
  static const Color orangeBar = Color.fromARGB(255, 185, 225, 151);
  static const Color orangeBarLight = Color.fromARGB(255, 172, 255, 116);
  static const Color orangeAccent = Color.fromARGB(255, 255, 170, 0);

  // Primary Action Blue
  static const Color primary = Color(0xFF4A90D9);
  static const Color primaryLight = Color(0xFF7AB3E8);

  // Status
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFB347);
  static const Color error = Color(0xFFFF3B30);
  static const Color inactive = Color(0xFFC7C7CC);

  // Bookmark
  static const Color bookmark = Color(0xFFFFB347);

  // Glass overlay
  static Color glassBg = Colors.white.withValues(alpha: 0.65);
  static Color glassBgStrong = Colors.white.withValues(alpha: 0.80);

  // Shadows
  static Color shadow = const Color(0x1A000000);
  static Color shadowStrong = const Color(0x33000000);
}

/// Text styles for glassmorphism design.
class AppTextStyles {
  static const TextStyle displayLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 1.1,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );
  static const TextStyle titleLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.4,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.normal,
    color: AppColors.textTertiary,
    height: 1.3,
  );
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    height: 1.3,
  );
}

/// Spacing.
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
}

/// Border radius.
class AppRadius {
  static const double sm = 10.0;
  static const double md = 14.0;
  static const double lg = 18.0;
  static const double xl = 22.0;
  static const double circular = 9999.0;
}

/// Glassmorphism shadows.
class AppShadows {
  static BoxShadow card = BoxShadow(
      color: AppColors.shadow, blurRadius: 12, offset: const Offset(0, 4));
  static BoxShadow floating = BoxShadow(
      color: AppColors.shadowStrong,
      blurRadius: 20,
      offset: const Offset(0, 8));
}

/// Time-based greeting.
class TimeGreeting {
  static String getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    if (h < 21) return 'Good Evening';
    return 'Good Night';
  }

  static String getCurrentDate() {
    final now = DateTime.now();
    const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${w[now.weekday - 1]}, ${m[now.month - 1]} ${now.day}';
  }
}
