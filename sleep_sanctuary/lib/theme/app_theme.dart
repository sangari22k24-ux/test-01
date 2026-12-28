import 'package:material_ui/material_ui.dart';

class AppColors {
  // Deep calming nighttime palette
  static const Color nightVoid = Color(0xFF070B1A);
  static const Color midnightBlue = Color(0xFF0D1430);
  static const Color twilightBlue = Color(0xFF161F45);
  static const Color cardSurface = Color(0xFF1A2147);
  static const Color cardSurfaceElevated = Color(0xFF232B59);

  // Purple & lavender accents
  static const Color deepPurple = Color(0xFF3E2C6E);
  static const Color royalPurple = Color(0xFF6B4EC2);
  static const Color softViolet = Color(0xFF8C72E5);
  static const Color lavender = Color(0xFFB9A8F9);
  static const Color paleLavender = Color(0xFFDCD4FF);
  static const Color moonlightGold = Color(0xFFF3DE9B);

  // Text colors
  static const Color textPrimary = Color(0xFFF2F1FA);
  static const Color textSecondary = Color(0xFFAFAED1);
  static const Color textMuted = Color(0xFF7D7DA6);

  // Semantic accents (softened for night viewing)
  static const Color calmTeal = Color(0xFF6ED3CF);
  static const Color softRose = Color(0xFFEB8FA8);
  static const Color warmAmber = Color(0xFFF4C97E);
  static const Color sereneGreen = Color(0xFF87D6A7);

  static const Color borderSubtle = Color(0x2EBFB1FA);
  static const Color divider = Color(0x1EFFFFFF);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      nightVoid,
      midnightBlue,
      Color(0xFF1B1942),
      Color(0xFF111533),
    ],
    stops: [0.0, 0.35, 0.72, 1.0],
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2E2761),
      Color(0xFF1C234D),
      Color(0xFF141B3E),
    ],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF7B5DE0),
      Color(0xFF5D46B8),
    ],
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.nightVoid,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lavender,
        onPrimary: AppColors.nightVoid,
        secondary: AppColors.softViolet,
        onSecondary: AppColors.textPrimary,
        surface: AppColors.cardSurface,
        onSurface: AppColors.textPrimary,
        error: AppColors.softRose,
        onError: AppColors.nightVoid,
        outline: AppColors.borderSubtle,
      ),
      textTheme: base.textTheme.copyWith(
        headlineLarge: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.6,
          height: 1.2,
        ),
        headlineMedium: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.4,
          height: 1.25,
        ),
        titleLarge: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          letterSpacing: -0.2,
        ),
        titleMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: const TextStyle(
          fontSize: 15,
          color: AppColors.textPrimary,
          height: 1.45,
        ),
        bodyMedium: const TextStyle(
          fontSize: 13.5,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
        bodySmall: const TextStyle(
          fontSize: 12,
          color: AppColors.textMuted,
          height: 1.35,
        ),
        labelLarge: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF141B3B),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        prefixIconColor: AppColors.lavender,
        suffixIconColor: AppColors.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lavender, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.softRose),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.softRose, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.softViolet,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lavender,
          side: const BorderSide(color: AppColors.borderSubtle),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lavender,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.nightVoid;
          }
          return AppColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.lavender;
          }
          return const Color(0xFF282F59);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.lavender,
        inactiveTrackColor: const Color(0xFF2D3360),
        thumbColor: AppColors.paleLavender,
        overlayColor: AppColors.lavender.withValues(alpha: 0.2),
        trackHeight: 4,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cardSurface,
        selectedColor: AppColors.royalPurple,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: AppColors.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cardSurfaceElevated,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.midnightBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.midnightBlue,
        hourMinuteColor: AppColors.cardSurfaceElevated,
        hourMinuteTextColor: AppColors.paleLavender,
        dialBackgroundColor: AppColors.cardSurface,
        dialHandColor: AppColors.lavender,
        dialTextColor: AppColors.textPrimary,
        entryModeIconColor: AppColors.lavender,
        dayPeriodColor: AppColors.royalPurple,
        dayPeriodTextColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.midnightBlue,
        headerBackgroundColor: AppColors.deepPurple,
        headerForegroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        todayBorder: const BorderSide(color: AppColors.lavender),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0D132B),
        selectedItemColor: AppColors.lavender,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
