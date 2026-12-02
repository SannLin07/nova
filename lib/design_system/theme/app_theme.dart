import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF080B16);
  static const secondaryBackground = Color(0xFF10172A);
  static const surface = Color(0xFF151E35);
  static const elevatedSurface = Color(0xFF1D2742);
  static const primary = Color(0xFF8B6CFF);
  static const secondary = Color(0xFFB39AFF);
  static const cyan = Color(0xFF58DDF5);
  static const pink = Color(0xFFF28BD8);
  static const gold = Color(0xFFFFD479);
  static const text = Color(0xFFF5F3FF);
  static const textSecondary = Color(0xFF929BB7);
  static const success = Color(0xFF5DE0A1);
  static const warning = Color(0xFFFFC76B);
  static const error = Color(0xFFFF718A);
  static const heroStart = Color(0xFF272039);
  static const heroMiddle = Color(0xFF211C38);
  static const heroEnd = Color(0xFF171B32);
  static const peachPlanet = Color(0xFFF0B493);
  static const lavenderPlanet = Color(0xFF7460C1);
  static const focusSurface = Color(0xFF1B2030);
  static const speechSurface = Color(0xFF38304D);
  static const captionSurface = Color(0xFF262A42);
  static const selectedSurface = Color(0xFF2B2642);
  static const avatarSurface = Color(0xFF39304F);
  static const sidebar = Color(0xFF10121F);
  static const encouragementSurface = Color(0xFF1C1B2C);
  static const navigationSurface = Color(0xFF111525);
  static const onPrimary = Color(0xFF151024);
  static const softText = Color(0xFFB4AEC9);
  static const lavenderText = Color(0xFFC5B6FF);
  static const speechText = Color(0xFFE0D9F7);
  static const captionText = Color(0xFFD3CEE4);
  static const avatarText = Color(0xFFD9CBFF);
  static const celebrationText = Color(0xFFE7DCFF);
  static const selectedText = Color(0xFFC0ADFF);
  static const navigationText = Color(0xFFCEBEFF);
}

abstract final class AppSpacing {
  static const xs = 4.0,
      sm = 8.0,
      md = 12.0,
      lg = 16.0,
      xl = 20.0,
      xxl = 24.0,
      section = 32.0,
      page = 40.0,
      hero = 48.0;
}

abstract final class AppRadius {
  static const small = 8.0,
      medium = 12.0,
      large = 16.0,
      card = 24.0,
      hero = 32.0;
}

abstract final class AppTypography {
  static const display = TextStyle(
    fontSize: 48,
    height: 1.1,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.8,
  );
  static const headline = TextStyle(
    fontSize: 32,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -1,
  );
  static const title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -.5,
  );
  static const body = TextStyle(fontSize: 14, height: 1.6);
  static const label = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
  static const caption = TextStyle(fontSize: 11, height: 1.5);
}

abstract final class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8)),
  ];
}

abstract final class AppGradients {
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.heroStart, AppColors.heroMiddle, AppColors.heroEnd],
  );
}

@immutable
class NovaTheme extends ThemeExtension<NovaTheme> {
  const NovaTheme({
    required this.background,
    required this.surface,
    required this.elevated,
    required this.text,
    required this.muted,
    required this.border,
    required this.hero,
    required this.space,
  });
  final Color background, surface, elevated, text, muted, border;
  final Gradient hero, space;
  static NovaTheme of(BuildContext context) =>
      Theme.of(context).extension<NovaTheme>() ?? dark;
  static const dark = NovaTheme(
    background: AppColors.background,
    surface: AppColors.surface,
    elevated: AppColors.elevatedSurface,
    text: AppColors.text,
    muted: AppColors.textSecondary,
    border: Color(0x1AFFFFFF),
    hero: AppGradients.hero,
    space: RadialGradient(
      center: Alignment(.5, -.7),
      radius: 1.4,
      colors: [Color(0xFF211A3B), AppColors.background],
    ),
  );
  static const light = NovaTheme(
    background: Color(0xFFF6F5FC),
    surface: Color(0xFFFFFFFF),
    elevated: Color(0xFFECE9F7),
    text: Color(0xFF20223A),
    muted: Color(0xFF61677F),
    border: Color(0x180F1634),
    hero: LinearGradient(colors: [Color(0xFFEDE7FF), Color(0xFFE8EDF9)]),
    space: RadialGradient(
      center: Alignment(.5, -.7),
      radius: 1.4,
      colors: [Color(0xFFE9E1FB), Color(0xFFF6F5FC)],
    ),
  );
  @override
  NovaTheme copyWith({
    Color? background,
    Color? surface,
    Color? elevated,
    Color? text,
    Color? muted,
    Color? border,
    Gradient? hero,
    Gradient? space,
  }) => NovaTheme(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    elevated: elevated ?? this.elevated,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    border: border ?? this.border,
    hero: hero ?? this.hero,
    space: space ?? this.space,
  );
  @override
  NovaTheme lerp(covariant NovaTheme? other, double t) {
    if (other == null) {
      return this;
    }
    return NovaTheme(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      hero: Gradient.lerp(hero, other.hero, t)!,
      space: Gradient.lerp(space, other.space, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData build(Brightness brightness, {Color? accent, Color? sky}) {
    final dark = brightness == Brightness.dark;
    final base = dark ? NovaTheme.dark : NovaTheme.light;
    final seed = accent ?? AppColors.primary;
    final worldSky = sky ?? const Color(0xFF211A3B);
    final p = accent == null
        ? base
        : base.copyWith(
            background: Color.lerp(
              base.background,
              dark ? worldSky : seed,
              dark ? .20 : .035,
            ),
            surface: Color.lerp(
              base.surface,
              dark ? worldSky : seed,
              dark ? .20 : .025,
            ),
            elevated: Color.lerp(base.elevated, seed, dark ? .10 : .08),
            hero: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(base.surface, seed, dark ? .18 : .13)!,
                Color.lerp(base.background, worldSky, dark ? .28 : .04)!,
              ],
            ),
            space: RadialGradient(
              center: const Alignment(.5, -.7),
              radius: 1.4,
              colors: [
                dark ? worldSky : Color.lerp(base.background, seed, .10)!,
                base.background,
              ],
            ),
          );
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: p.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        surface: p.surface,
        error: AppColors.error,
      ),
      extensions: [p],
      fontFamily: 'Arial',
      textTheme: TextTheme(
        displayLarge: AppTypography.display.copyWith(color: p.text),
        headlineLarge: AppTypography.headline.copyWith(color: p.text),
        titleLarge: AppTypography.title.copyWith(color: p.text),
        bodyMedium: AppTypography.body.copyWith(color: p.text),
        bodySmall: AppTypography.caption.copyWith(color: p.muted),
      ),
      tooltipTheme: const TooltipThemeData(
        waitDuration: Duration(milliseconds: 300),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.elevated.withValues(alpha: .5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.elevated,
        contentTextStyle: TextStyle(color: p.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        indicatorColor: seed.withValues(alpha: .2),
      ),
    );
  }
}
