import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared visual language for the app: deep emerald, warm ivory, and gold.
class RaudhatulJannahTheme {
  static const Color primaryEmerald = Color(0xFF0B6B5E);
  static const Color secondaryGreen = Color(0xFF2E8065);
  static const Color accentGold = Color(0xFFC5A04A);
  static const Color bgLight = Color(0xFFF6F7F2);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E2B27);
  static const Color textSecondary = Color(0xFF68766F);

  static const Color bgDark = Color(0xFF0B1514);
  static const Color surfaceDark = Color(0xFF142220);
  static const Color darkPrimary = Color(0xFF55C4A7);
  static const Color darkGold = Color(0xFFE0C06F);

  static final ThemeData lightTheme = _buildTheme(brightness: Brightness.light);
  static final ThemeData darkTheme = _buildTheme(brightness: Brightness.dark);

  static ThemeData _buildTheme({required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? darkPrimary : primaryEmerald;
    final gold = isDark ? darkGold : accentGold;
    final background = isDark ? bgDark : bgLight;
    final surface = isDark ? surfaceDark : surfaceLight;
    final foreground = isDark ? const Color(0xFFE8EFEB) : textPrimary;
    final mutedForeground = isDark ? const Color(0xFFACBDB5) : textSecondary;
    final outline = isDark ? const Color(0xFF2D423D) : const Color(0xFFE3E9E3);
    final scheme = ColorScheme.fromSeed(
      seedColor: primaryEmerald,
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? const Color(0xFF08231D) : Colors.white,
      secondary: isDark ? const Color(0xFF7AC7A5) : secondaryGreen,
      onSecondary: isDark ? const Color(0xFF10251D) : Colors.white,
      tertiary: gold,
      onTertiary: isDark ? const Color(0xFF2A210D) : Colors.white,
      surface: surface,
      onSurface: foreground,
      error: const Color(0xFFB93838),
      onError: Colors.white,
    );
    final bodyFont = GoogleFonts.interTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: foreground, displayColor: foreground);
    final textTheme = bodyFont.copyWith(
      headlineLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: foreground,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: foreground,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: foreground,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: foreground,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: foreground,
      ),
      titleSmall: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        height: 1.5,
        color: foreground,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        height: 1.45,
        color: foreground,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        height: 1.4,
        color: mutedForeground,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: foreground,
      ),
    );
    final roundedButtonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: outline),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      textTheme: textTheme,
      dividerColor: outline,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
        iconTheme: IconThemeData(color: primary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0 : 0.035),
        margin: const EdgeInsets.all(4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF192A27) : const Color(0xFFFCFDFB),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.7),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFB93838)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFB93838), width: 1.7),
        ),
        labelStyle:
            TextStyle(color: mutedForeground, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: mutedForeground.withValues(alpha: 0.8)),
        prefixIconColor: mutedForeground,
        suffixIconColor: mutedForeground,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: gold.withValues(alpha: 0.48)),
        ),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14,
          height: 1.5,
          color: mutedForeground,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        showDragHandle: true,
        dragHandleColor: mutedForeground.withValues(alpha: 0.35),
        dragHandleSize: const Size(38, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor:
            isDark ? const Color(0xFF243A35) : const Color(0xFF183B32),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: isDark ? darkGold : const Color(0xFFE9CE83),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: outline),
        ),
        textStyle: GoogleFonts.inter(fontSize: 14, color: foreground),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: gold.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : mutedForeground,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : mutedForeground,
            size: 23,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: outline,
          disabledForegroundColor: mutedForeground,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: roundedButtonShape,
          textStyle:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: roundedButtonShape,
          textStyle:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary.withValues(alpha: 0.65)),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: roundedButtonShape,
          textStyle:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: primary,
        textColor: foreground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ThemeData(brightness: brightness).chipTheme.copyWith(
            backgroundColor:
                isDark ? const Color(0xFF1B302B) : const Color(0xFFEDF4EE),
            selectedColor: primary.withValues(alpha: 0.16),
            secondarySelectedColor: gold.withValues(alpha: 0.2),
            side: BorderSide(color: outline),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            labelStyle:
                TextStyle(color: foreground, fontWeight: FontWeight.w500),
            secondaryLabelStyle:
                TextStyle(color: foreground, fontWeight: FontWeight.w600),
          ),
      dividerTheme: DividerThemeData(
        color: outline,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: primary.withValues(alpha: 0.12),
        circularTrackColor: primary.withValues(alpha: 0.12),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return mutedForeground;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return outline;
        }),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: primary,
        headerForegroundColor: scheme.onPrimary,
        todayForegroundColor: WidgetStatePropertyAll(primary),
        todayBorder: BorderSide(color: primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: surface,
        dialBackgroundColor: primary.withValues(alpha: 0.1),
        dialHandColor: primary,
        hourMinuteColor: primary.withValues(alpha: 0.12),
        hourMinuteTextColor: foreground,
        dayPeriodColor: primary.withValues(alpha: 0.14),
        dayPeriodTextColor: foreground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }
}

class MajelisStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const MajelisStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B6B5E), Color(0xFF16483F)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: RaudhatulJannahTheme.accentGold.withValues(alpha: 0.42)),
          boxShadow: [
            BoxShadow(
              color:
                  RaudhatulJannahTheme.primaryEmerald.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.84),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(icon, color: const Color(0xFFE0C06F), size: 20),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppColors {
  static const emeraldPrimary = RaudhatulJannahTheme.primaryEmerald;
  static const emeraldDark = Color(0xFF084D43);
  static const greenSecondary = RaudhatulJannahTheme.secondaryGreen;
  static const goldLuxury = RaudhatulJannahTheme.accentGold;
  static const goldSoft = Color(0xFFF4E6A1);

  static const lightBg = RaudhatulJannahTheme.bgLight;
  static const lightCard = RaudhatulJannahTheme.surfaceLight;
  static const textPrimary = RaudhatulJannahTheme.textPrimary;
  static const textSecondary = RaudhatulJannahTheme.textSecondary;

  static const darkBg = RaudhatulJannahTheme.bgDark;
  static const darkCard = RaudhatulJannahTheme.surfaceDark;

  static const success = Color(0xFF21845A);
  static const warning = Color(0xFFB67A12);
  static const danger = Color(0xFFB93838);
}

class AppTheme {
  static ThemeData lightTheme() => RaudhatulJannahTheme.lightTheme;
  static ThemeData darkTheme() => RaudhatulJannahTheme.darkTheme;
}
