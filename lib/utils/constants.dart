import 'package:flutter/material.dart';

/// App-wide constants
class AppConstants {
  // App info
  static const String appName = 'Training Drills';

  // Storage keys
  static const String favoritesKey = 'favorites';
  static const String bookmarksBoxName = 'bookmarks';
  static const String recentBoxName = 'recent';
  static const String settingsKey = 'settings';

  // Limits
  static const int maxRecentItems = 20;

  // Animation durations
  static const Duration sidebarAnimDuration = Duration(milliseconds: 200);
  static const Duration pageTransitionDuration = Duration(milliseconds: 150);
}

/// Professional Minimal Grayscale palette
class AppColors {
  // Core grayscale
  static const Color primary = Color(0xFF18181B);      // Zinc 900
  static const Color primaryLight = Color(0xFF3F3F46); // Zinc 700
  static const Color secondary = Color(0xFF71717A);    // Zinc 500

  // Single accent
  static const Color accent = Color(0xFF2563EB);       // Blue accent

  // Backgrounds
  static const Color background = Color(0xFFFAFAFA);   // Zinc 50
  static const Color surface = Color(0xFFFFFFFF);      // White
  static const Color surfaceAlt = Color(0xFFF4F4F5);   // Zinc 100

  // Text
  static const Color textPrimary = Color(0xFF09090B);  // Zinc 950
  static const Color textSecondary = Color(0xFF52525B);// Zinc 600
  static const Color textMuted = Color(0xFFA1A1AA);    // Zinc 400

  // Borders
  static const Color border = Color(0xFFE4E4E7);       // Zinc 200
  static const Color borderLight = Color(0xFFF4F4F5);  // Zinc 100

  // States
  static const Color favoriteActive = Color(0xFF18181B);  // Dark fill
  static const Color favoriteInactive = Color(0xFFD4D4D8);// Zinc 300

  // Sidebar
  static const Color sidebarBackground = Color(0xFFFFFFFF);
  static const Color sidebarDivider = Color(0xFFF4F4F5);

  // Semantic
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
}

/// Border radius constants
class AppRadius {
  static const double xs = 6.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 9999.0;
}

/// Spacing constants
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

/// Responsive breakpoints (Material Design 3)
class AppBreakpoints {
  /// Compact (mobile phones)
  static const double compact = 600.0;

  /// Medium (tablets, foldables)
  static const double medium = 840.0;

  /// Expanded (desktop, large tablets)
  static const double expanded = 1200.0;

  /// Max content width for readability
  static const double maxContentWidth = 1400.0;

  /// Sidebar widths per breakpoint
  static const double sidebarCompact = 260.0;
  static const double sidebarMedium = 280.0;
  static const double sidebarExpanded = 320.0;

  /// Get responsive padding based on screen width
  static double getPadding(double width) {
    if (width < 400) return AppSpacing.sm;  // Very narrow phones (~360dp)
    if (width < compact) return AppSpacing.md; // Standard phones
    return AppSpacing.md;
  }

  /// Get responsive grid spacing based on screen width
  static double getGridSpacing(double width) {
    if (width < 400) return AppSpacing.sm;  // Tighter on narrow phones
    return AppSpacing.md;
  }

  /// Get card aspect ratio based on screen width
  /// Taller cards on phones to show more items on tall screens
  static double getCardAspectRatio(double width) {
    if (width < 400) return 0.70;  // Taller cards for narrow phones
    if (width < compact) return 0.72;  // Slightly taller for phones
    return 0.75;  // Standard for tablets/desktop
  }
}
