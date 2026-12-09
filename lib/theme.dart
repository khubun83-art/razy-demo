import 'package:flutter/material.dart';

/// Fonts: Sarabun for reading, Mitr for titles and buttons, JetBrains Mono
/// for code (Sarabun fills in Thai letters it lacks).
const codeFont = 'JetBrainsMono';
const codeFontFallback = ['Sarabun', 'monospace'];

/// Surfaces and text that change with the phone's light or dark mode.
class AppPalette {
  const AppPalette._({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.outline,
    required this.muted,
    required this.text,
    required this.shadow,
    required this.mountain,
  });

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color outline;
  final Color muted;
  final Color text;
  final Color shadow;
  final Color mountain;

  static const dark = AppPalette._(
    background: Color(0xFF0E0F22),
    surface: Color(0xFF191B36),
    surfaceHigh: Color(0xFF25284A),
    outline: Color(0xFF343860),
    muted: Color(0xFF9CA3C7),
    text: Colors.white,
    shadow: Color(0x80000000),
    mountain: Color(0xFF3B3F7A),
  );

  static const light = AppPalette._(
    background: Color(0xFFF5F7FF),
    surface: Colors.white,
    surfaceHigh: Color(0xFFE4E8F5),
    outline: Color(0xFFD3DAEE),
    muted: Color(0xFF5F6B85),
    text: Color(0xFF15213A),
    shadow: Color(0x241E2A5A),
    mountain: Color(0xFF9FB0EC),
  );
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors => Theme.of(this).brightness == Brightness.dark
      ? AppPalette.dark
      : AppPalette.light;
}

/// Accents shared by both modes.
abstract final class AppColors {
  static const purple = Color(0xFF8B5CF6);
  static const purpleDark = Color(0xFF5B34B8);
  static const cyan = Color(0xFF0EA5C9);
  static const green = Color(0xFF22C55E);
  static const orange = Color(0xFFFB923C);
  static const pink = Color(0xFFF43F5E);
  static const yellow = Color(0xFFFACC15);
  static const codeBackground = Color(0xFF07081A);
  static const codeText = Color(0xFFE6E8F5);
  static const logo = 'image/Friendly blue-purple robot on transparency.png';

  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF0891B2)],
  );

  static Color darken(Color color) => Color.lerp(color, Colors.black, .35)!;
}

/// Raised card: lit from above, with a thick lower edge and a soft shadow.
BoxDecoration cardDecoration(BuildContext context, {Color? border}) {
  final colors = context.colors;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.lerp(colors.surface, Colors.white, dark ? .08 : 0)!,
        Color.lerp(colors.surface, colors.outline, dark ? 0 : .35)!,
      ],
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: border ?? Colors.white.withValues(alpha: dark ? .08 : .9),
      width: 2,
    ),
    boxShadow: [
      BoxShadow(
        color: dark ? const Color(0xFF05060F) : const Color(0xFFBBC4E0),
        offset: const Offset(0, 5),
      ),
      BoxShadow(
        color: colors.shadow,
        blurRadius: 18,
        offset: const Offset(0, 12),
      ),
    ],
  );
}

/// Colours of the raised button, when a screen overrides the purple one.
class ButtonTone extends ThemeExtension<ButtonTone> {
  const ButtonTone(this.face, this.edge, this.label);

  final Color face;
  final Color edge;
  final Color label;

  @override
  ButtonTone copyWith() => this;

  @override
  ButtonTone lerp(ButtonTone? other, double t) => this;
}

/// Black and white look for the screens before sign-in.
class MonoTone extends StatelessWidget {
  const MonoTone({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final paper = dark ? Colors.black : Colors.white;
    final ink = dark ? Colors.white : Colors.black;
    final field = Color.lerp(paper, ink, .08)!;
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        scaffoldBackgroundColor: paper,
        appBarTheme: base.appBarTheme.copyWith(
          backgroundColor: paper,
          foregroundColor: ink,
        ),
        colorScheme:
            (dark ? const ColorScheme.dark() : const ColorScheme.light())
                .copyWith(primary: ink, onPrimary: paper, surface: paper),
        inputDecorationTheme: base.inputDecorationTheme.copyWith(
          fillColor: field,
        ),
        extensions: [ButtonTone(ink, const Color(0xFF8A8A8A), paper)],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: child,
      ),
    );
  }
}
