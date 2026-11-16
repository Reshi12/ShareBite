import 'package:flutter/material.dart';

/// ShareBite design tokens. Saffron on warm paper; ink is tinted, never #000.
/// Urbanist carries headings/numbers, Plus Jakarta Sans carries everything else.
abstract class DS {
  // Colour
  static const saffron = Color(0xFFF59E0B); // primary action
  static const saffronDeep = Color(0xFFD97706); // pressed / text on tint
  static const saffronTint = Color(0xFFFFF1D6); // chips, soft fills
  static const paper = Color(0xFFFFFBF5); // screen background
  static const surface = Colors.white;
  static const ink = Color(0xFF231F1A); // primary text
  static const inkSoft = Color(0xFF6B6359); // secondary text
  static const line = Color(0xFFEFE7DA); // hairlines
  static const leaf = Color(0xFF16A34A); // verified / success
  static const leafTint = Color(0xFFE3F6EA);
  static const chili = Color(0xFFDC2626); // ended / error

  // Spacing (4pt grid)
  static const s4 = 4.0, s8 = 8.0, s12 = 12.0, s16 = 16.0, s20 = 20.0, s24 = 24.0, s32 = 32.0;

  // Radius
  static const rSm = 12.0, rMd = 16.0, rLg = 24.0, rPill = 999.0;

  // One elevation system
  static List<BoxShadow> get lift => [
        BoxShadow(
          color: const Color(0xFF8A5A12).withValues(alpha: 0.10),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  // Type
  static TextStyle display(double size, {FontWeight w = FontWeight.w800, Color c = ink}) =>
      TextStyle(
          fontFamily: 'Urbanist',
          fontVariations: [FontVariation('wght', w.value.toDouble())],
          fontSize: size,
          fontWeight: w,
          color: c,
          height: 1.1,
          letterSpacing: -0.4);

  static TextStyle body(double size, {FontWeight w = FontWeight.w500, Color c = ink, double h = 1.4}) =>
      TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontVariations: [FontVariation('wght', w.value.toDouble())],
          fontSize: size,
          fontWeight: w,
          color: c,
          height: h);

  static ThemeData theme() {
    final base = ColorScheme.fromSeed(
      seedColor: saffron,
      primary: saffron,
      onPrimary: ink,
      surface: paper,
      error: chili,
    );
    OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(rMd),
          borderSide: BorderSide(color: c, width: w),
        );
    const pillShape = StadiumBorder();
    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      scaffoldBackgroundColor: paper,
      fontFamily: 'PlusJakartaSans',
      splashFactory: InkSparkle.splashFactory,
      textTheme: TextTheme(
        displayLarge: display(40),
        displayMedium: display(34),
        displaySmall: display(30),
        headlineLarge: display(28),
        headlineMedium: display(24),
        headlineSmall: display(22),
        titleLarge: display(20, w: FontWeight.w700),
        titleMedium: body(16, w: FontWeight.w700),
        titleSmall: body(14, w: FontWeight.w700),
        bodyLarge: body(16),
        bodyMedium: body(14),
        bodySmall: body(12, c: inkSoft),
        labelLarge: body(14, w: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(22, w: FontWeight.w800),
        iconTheme: const IconThemeData(color: ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: ink,
          minimumSize: const Size(0, 54),
          shape: pillShape,
          textStyle: body(16, w: FontWeight.w800),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: ink,
          elevation: 0,
          minimumSize: const Size(0, 54),
          shape: pillShape,
          textStyle: body(16, w: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(0, 54),
          side: const BorderSide(color: line, width: 1.5),
          shape: pillShape,
          textStyle: body(16, w: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: saffronDeep,
          textStyle: body(14, w: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: body(15, c: inkSoft),
        labelStyle: body(15, c: inkSoft),
        floatingLabelStyle: body(13, w: FontWeight.w700, c: saffronDeep),
        helperStyle: body(12, c: inkSoft),
        errorStyle: body(12, w: FontWeight.w600, c: chili),
        border: ob(line),
        enabledBorder: ob(line),
        focusedBorder: ob(saffron, 2),
        errorBorder: ob(chili),
        focusedErrorBorder: ob(chili, 2),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rLg), side: const BorderSide(color: line)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rLg)),
        titleTextStyle: display(22, w: FontWeight.w800),
        contentTextStyle: body(14, c: inkSoft),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(rLg))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: body(14, w: FontWeight.w600, c: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rMd)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: saffron,
        side: const BorderSide(color: line),
        shape: pillShape,
        labelStyle: body(13, w: FontWeight.w700),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: saffron),
      listTileTheme: ListTileThemeData(
        iconColor: ink,
        titleTextStyle: body(15, w: FontWeight.w700),
        subtitleTextStyle: body(13, c: inkSoft),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? saffron : const Color(0xFFD8CFC1)),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? saffron : null),
        checkColor: WidgetStateProperty.all(ink),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(fillColor: WidgetStateProperty.all(saffronDeep)),
      textSelectionTheme: const TextSelectionThemeData(cursorColor: saffronDeep, selectionHandleColor: saffronDeep),
    );
  }
}
