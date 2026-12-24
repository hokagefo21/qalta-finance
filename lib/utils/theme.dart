import 'package:material_ui/material_ui.dart';

/// Цвета, которых нет в стандартной ColorScheme.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.hero, required this.tint, required this.sun});

  final Color hero;
  final Color tint;
  final Color sun;

  @override
  AppColors copyWith({Color? hero, Color? tint, Color? sun}) => AppColors(
    hero: hero ?? this.hero,
    tint: tint ?? this.tint,
    sun: sun ?? this.sun,
  );

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          hero: Color.lerp(hero, other.hero, t)!,
          tint: Color.lerp(tint, other.tint, t)!,
          sun: Color.lerp(sun, other.sun, t)!,
        );
}

/// Весь внешний вид собран здесь: новый дизайн меняет этот файл, а не экраны.
abstract final class AppTheme {
  /// Файл шрифта с этим именем подключён в pubspec.yaml.
  static const _font = 'Onest';
  static const _sun = Color(0xFFFFC93C);
  static const _onSun = Color(0xFF0E2233);

  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B4F6C),
      onPrimary: Colors.white,
      secondary: Color(0xFF0B4F6C),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD9E6ED),
      onSecondaryContainer: Color(0xFF0E2233),
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0E2233),
      onSurfaceVariant: Color(0xFF4A6072),
      outline: Color(0xFFC4D4DE),
      outlineVariant: Color(0xFFC4D4DE),
    ),
    background: const Color(0xFFEAF1F5),
    colors: const AppColors(
      hero: Color(0xFF0B4F6C),
      tint: Color(0xFFD9E6ED),
      sun: _sun,
    ),
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8FD0EC),
      onPrimary: Color(0xFF0A1822),
      secondary: Color(0xFF8FD0EC),
      onSecondary: Color(0xFF0A1822),
      secondaryContainer: Color(0xFF1E3A4B),
      onSecondaryContainer: Color(0xFFEAF3F8),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF0A1822),
      surface: Color(0xFF132836),
      onSurface: Color(0xFFEAF3F8),
      onSurfaceVariant: Color(0xFFA3B8C6),
      outline: Color(0xFF2B4859),
      outlineVariant: Color(0xFF2B4859),
    ),
    background: const Color(0xFF0A1822),
    colors: const AppColors(
      hero: Color(0xFF0F4A63),
      tint: Color(0xFF1E3A4B),
      sun: _sun,
    ),
  );

  static ThemeData _build(
    ColorScheme scheme, {
    required Color background,
    required AppColors colors,
  }) {
    final radius = BorderRadius.circular(14);
    return ThemeData(
      colorScheme: scheme,
      fontFamily: _font,
      scaffoldBackgroundColor: background,
      extensions: [colors],
      appBarTheme: AppBarThemeData(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _sun,
        foregroundColor: _onSun,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: colors.tint,
      ),
    );
  }
}
