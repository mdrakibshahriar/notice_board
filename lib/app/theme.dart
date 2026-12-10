import 'package:material_ui/material_ui.dart';

const primaryColor = Color(0xFF0891B2);
const tintColor = Color(0xFFE6F6FA);
const inkColor = Color(0xFF0F2530);
const errorColor = Color(0xFFE5484D);

class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;

  @override
  AppSpacing copyWith({double? xs, double? sm, double? md, double? lg}) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) {
      return this;
    }
    return AppSpacing(
      xs: xs + (other.xs - xs) * t,
      sm: sm + (other.sm - sm) * t,
      md: md + (other.md - md) * t,
      lg: lg + (other.lg - lg) * t,
    );
  }
}

const appSpacing = AppSpacing(xs: 4, sm: 8, md: 16, lg: 24);

final lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: primaryColor,
    primary: primaryColor,
    surface: Colors.white,
    onSurface: inkColor,
    error: errorColor,
  ),
  scaffoldBackgroundColor: tintColor,
  extensions: const [appSpacing],
);

final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: primaryColor,
    brightness: Brightness.dark,
    primary: primaryColor,
    surface: inkColor,
    onSurface: Colors.white,
    error: errorColor,
  ),
  scaffoldBackgroundColor: const Color(0xFF081A20),
  extensions: const [appSpacing],
);
