import 'package:material_ui/material_ui.dart';

/// Yalla Coda design system: "candy night" palette, Fredoka type,
/// glossy toy-like surfaces.
class YC {
  // Backgrounds
  static const bgTop = Color(0xFF1E1250);
  static const bgBottom = Color(0xFF0A0920);
  static const bg = Color(0xFF120D33);

  // Glass surfaces
  static const glass = Color(0x14FFFFFF);
  static const glassStrong = Color(0x22FFFFFF);
  static const glassBorder = Color(0x26FFFFFF);
  static const surface = Color(0xFF1F1850);
  static const surfaceHigh = Color(0xFF2A2166);

  // Brand + seat colours
  static const aqua = Color(0xFF1FD1C1);
  static const violet = Color(0xFF9B6BFF);
  static const coral = Color(0xFFFF5E7E);
  static const sunny = Color(0xFFFFC23D);
  static const orange = Color(0xFFFF8A3D);
  static const coin = Color(0xFFFFD045);
  static const gem = Color(0xFFD08CFF);
  static const text = Color(0xFFF5F3FF);
  static const muted = Color(0xFFADA6D6);
  static const ink = Color(0xFF1C1640);

  // Aliases kept for older code paths.
  static const teal = aqua;
  static const amber = sunny;
  static const line = glassBorder;

  /// Token colour of each board seat (seat 0 = the human player).
  static const seatColors = [aqua, violet, coral, sunny];

  static const fontFamily = 'Fredoka';

  static const bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bg, bgBottom],
    stops: [0, 0.55, 1],
  );

  static const playGradient = [Color(0xFFFFC93C), Color(0xFFFF7A3D)];
  static const aquaGradient = [Color(0xFF3BE8D6), Color(0xFF14A8C9)];
  static const violetGradient = [Color(0xFFB794FF), Color(0xFF7448F5)];
  static const coralGradient = [Color(0xFFFF8BA0), Color(0xFFF2416B)];

  static TextStyle display(
    double size, {
    Color color = text,
    FontWeight weight = FontWeight.w700,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.1,
  );

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: aqua,
      brightness: Brightness.dark,
    ).copyWith(primary: aqua, secondary: coral, surface: surface);

    final base = ThemeData(brightness: Brightness.dark, fontFamily: fontFamily);
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: base.textTheme.apply(
        bodyColor: text,
        displayColor: text,
        fontFamily: fontFamily,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x1AFFFFFF),
        labelStyle: const TextStyle(color: muted),
        prefixIconColor: muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: aqua, width: 2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceHigh,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: text,
          fontSize: 15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: aqua,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        // Android gets the modern fade-forward; iOS keeps its native slide.
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Fade + gentle zoom route used between the main screens.
Route<T> softRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 420),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, anim, _, child) {
    final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(curved),
        child: child,
      ),
    );
  },
);

/// 1234567 -> "1,234,567"
String fmtNum(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// 1234567 -> "1.2M"
String fmtCompact(int n) {
  String trim(double v) =>
      v.toStringAsFixed(v >= 100 || v == v.roundToDouble() ? 0 : 1);
  if (n >= 1000000000) return '${trim(n / 1000000000)}B';
  if (n >= 1000000) return '${trim(n / 1000000)}M';
  if (n >= 10000) return '${trim(n / 1000)}K';
  return fmtNum(n);
}
