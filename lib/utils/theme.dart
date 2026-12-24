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
  /// Шрифты текста и заголовков. Файлы подключены в pubspec.yaml.
  static const _font = 'Golos Text';
  static const _titleFont = 'Montserrat';

  /// Цвета логотипа, одинаковые в обеих темах.
  static const brand = Color(0xFF0B5D45);
  static const sun = Color(0xFFC8F169);
  static const onSun = Color(0xFF0D261C);

  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0B5D45),
      onPrimary: Colors.white,
      secondary: Color(0xFF0B5D45),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD6E8DD),
      onSecondaryContainer: Color(0xFF0D261C),
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0D261C),
      onSurfaceVariant: Color(0xFF48645A),
      outline: Color(0xFFC2D6CA),
      outlineVariant: Color(0xFFC2D6CA),
    ),
    background: const Color(0xFFEDF4EF),
    colors: const AppColors(
      hero: Color(0xFF0B5D45),
      tint: Color(0xFFD6E8DD),
      sun: sun,
    ),
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8FE0BC),
      onPrimary: Color(0xFF08170F),
      secondary: Color(0xFF8FE0BC),
      onSecondary: Color(0xFF08170F),
      secondaryContainer: Color(0xFF1D3D30),
      onSecondaryContainer: Color(0xFFE8F5EE),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF08170F),
      surface: Color(0xFF12291F),
      onSurface: Color(0xFFE8F5EE),
      onSurfaceVariant: Color(0xFF9FBCAF),
      outline: Color(0xFF2A4B3D),
      outlineVariant: Color(0xFF2A4B3D),
    ),
    background: const Color(0xFF08170F),
    colors: const AppColors(
      hero: Color(0xFF0E4B39),
      tint: Color(0xFF1D3D30),
      sun: sun,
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
      textTheme: const TextTheme(
        // Название приложения и главная сумма.
        displaySmall: TextStyle(
          fontFamily: _titleFont,
          fontSize: 38,
          fontWeight: FontWeight.w700,
        ),
        // Заголовки разделов.
        titleLarge: TextStyle(
          fontFamily: _titleFont,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
        // Суммы на карточках и в списках.
        headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      scaffoldBackgroundColor: background,
      extensions: [colors],
      appBarTheme: AppBarThemeData(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _titleFont,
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
        backgroundColor: sun,
        foregroundColor: onSun,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.brightness == Brightness.light
            ? scheme.onSurface
            : scheme.surface,
        contentTextStyle: const TextStyle(
          fontFamily: _font,
          color: Colors.white,
        ),
        actionTextColor: sun,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: colors.tint,
        // Мельче обычного: «Операциялар» должно помещаться в одну строку.
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: _font,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
            color: scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
