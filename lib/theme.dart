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
    background: Color(0xFF111110),
    surface: Color(0xFF1B1B19),
    surfaceHigh: Color(0xFF282826),
    outline: Color(0xFF31312E),
    muted: Color(0xFF9E9E96),
    text: Color(0xFFF4F4F0),
    shadow: Color(0x00000000),
    mountain: Color(0xFF4A5568),
  );

  static const light = AppPalette._(
    background: Color(0xFFFAFAF8),
    surface: Colors.white,
    surfaceHigh: Color(0xFFF0EFEB),
    outline: Color(0xFFE7E5DF),
    muted: Color(0xFF6E6E68),
    text: Color(0xFF1B1B19),
    shadow: Color(0x00000000),
    mountain: Color(0xFFB4BECD),
  );
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors => Theme.of(this).brightness == Brightness.dark
      ? AppPalette.dark
      : AppPalette.light;
}

/// Accents shared by both modes.
abstract final class AppColors {
  /// The one highlight colour, used sparingly.
  static const accent = Color(0xFFE4572E);
  static const accentDark = Color(0xFFB23F1C);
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
    colors: [Color(0xFF262624), Color(0xFF1B1B19)],
  );

  static Color darken(Color color) => Color.lerp(color, Colors.black, .35)!;
}

/// Raised card: lit from above, with a thick lower edge and a soft shadow.
/// A flat card with a hairline border.
BoxDecoration cardDecoration(BuildContext context, {Color? border}) {
  final colors = context.colors;
  return BoxDecoration(
    color: colors.surface,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: border ?? colors.outline,
      width: border == null ? 1 : 1.5,
    ),
  );
}

/// Colours of the main button, when a screen overrides the accent.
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
