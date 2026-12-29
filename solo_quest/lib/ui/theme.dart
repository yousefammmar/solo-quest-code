import 'package:flutter/material.dart';

import '../data/settings.dart';

/// Colours sampled from design/themes.pdf.
@immutable
class Tokens extends ThemeExtension<Tokens> {
  const Tokens({
    required this.id,
    required this.dark,
    required this.bg,
    required this.card,
    required this.ink,
    required this.muted,
    required this.outline,
    required this.divider,
    required this.primary,
    required this.soft,
    required this.track,
    required this.link,
    required this.chip,
    required this.onChip,
    required this.danger,
    required this.shadow,
  });

  /// cloud | night | garden | summit | pastel
  final String id;
  final bool dark;
  final Color bg, card, ink, muted, outline, divider, primary, soft, track, link, chip, onChip, danger, shadow;

  static const yellow = Color(0xFFFED45B), onYellow = Color(0xFF17121F);
  static const red = Color(0xFFFF766E), water = Color(0xFF54BCF6), green = Color(0xFF5DC98A);
  static const blue = Color(0xFF4A9BE8), orange = Color(0xFFE88B4A), pink = Color(0xFFF07BA0);
  static const teal = Color(0xFF5CC5C9), prayer = Color(0xFF2F7F6B), amber = Color(0xFFFFB545);
  static const skill = {
    'strength': red,
    'intelligence': blue,
    'focus': Color(0xFFA884F3),
    'discipline': amber,
    'creativity': Color(0xFFF07FB6),
    'vitality': green,
    'social': teal,
  };

  @override
  Tokens copyWith({Color? ink, Color? muted, Color? outline, Color? divider}) => Tokens(
    id: id,
    dark: dark,
    bg: bg,
    card: card,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    outline: outline ?? this.outline,
    divider: divider ?? this.divider,
    primary: primary,
    soft: soft,
    track: track,
    link: link,
    chip: chip,
    onChip: onChip,
    danger: danger,
    shadow: shadow,
  );

  @override
  Tokens lerp(covariant Tokens? o, double t) {
    if (o == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Tokens(
      id: t < .5 ? id : o.id,
      dark: t < .5 ? dark : o.dark,
      bg: c(bg, o.bg),
      card: c(card, o.card),
      ink: c(ink, o.ink),
      muted: c(muted, o.muted),
      outline: c(outline, o.outline),
      divider: c(divider, o.divider),
      primary: c(primary, o.primary),
      soft: c(soft, o.soft),
      track: c(track, o.track),
      link: c(link, o.link),
      chip: c(chip, o.chip),
      onChip: c(onChip, o.onChip),
      danger: c(danger, o.danger),
      shadow: c(shadow, o.shadow),
    );
  }
}

Tokens _light(String id, int bg, int card, int ink, int muted, int divider, int primary, int soft, int track, int link) => Tokens(
  id: id,
  dark: false,
  bg: Color(bg),
  card: Color(card),
  ink: Color(ink),
  muted: Color(muted),
  outline: const Color(0xFF17121F),
  divider: Color(divider),
  primary: Color(primary),
  soft: Color(soft),
  track: Color(track),
  link: Color(link),
  chip: Color(ink),
  onChip: const Color(0xFFFFFFFF),
  danger: const Color(0xFFFFE1E3),
  shadow: Color(ink).withValues(alpha: .16),
);

Tokens _dark(String id, int bg, int card, int outline, int soft, int track, int primary, int link, int muted) => Tokens(
  id: id,
  dark: true,
  bg: Color(bg),
  card: Color(card),
  ink: const Color(0xFFF3F1FE),
  muted: Color(muted),
  outline: Color(outline),
  divider: Color(track),
  primary: Color(primary),
  soft: Color(soft),
  track: Color(track),
  link: Color(link),
  chip: const Color(0xFFF3F1FE),
  onChip: Color(bg),
  danger: const Color(0xFF55263A),
  shadow: const Color(0x33000000),
);

const themeIds = ['cloud', 'night', 'garden', 'summit', 'pastel'];

final _themes = <String, (Tokens, Tokens)>{
  'cloud': (
    _light('cloud', 0xFFEBF5FF, 0xFFFFFFFF, 0xFF182341, 0xFF4F5B82, 0xFFDCE8F6, 0xFF8D74E9, 0xFFE7DEFD, 0xFFDBE8F8, 0xFF5A41B8),
    _dark('cloud', 0xFF0E1626, 0xFF18233A, 0xFF31446A, 0xFF33305F, 0xFF25334F, 0xFF9C86F2, 0xFFBBABFF, 0xFFA9B6D6),
  ),
  // Violet Night is a night theme in both modes.
  'night': (
    _dark('night', 0xFF0F0C21, 0xFF1B1738, 0xFF31275A, 0xFF32275F, 0xFF2D2650, 0xFFA66CFF, 0xFFB98CFF, 0xFFB3A8D9),
    _dark('night', 0xFF0F0C21, 0xFF1B1738, 0xFF31275A, 0xFF32275F, 0xFF2D2650, 0xFFA66CFF, 0xFFB98CFF, 0xFFB3A8D9),
  ),
  'garden': (
    _light('garden', 0xFFF4F7E6, 0xFFFFFDF4, 0xFF1E3327, 0xFF4F6656, 0xFFE4E9D5, 0xFF50AE70, 0xFFD5ECD2, 0xFFE2EAD3, 0xFF2B6B45),
    _dark('garden', 0xFF0D1A13, 0xFF16281D, 0xFF2D4B38, 0xFF24482F, 0xFF223A2B, 0xFF5CBF7D, 0xFF8EDBA7, 0xFFA8C4B0),
  ),
  'summit': (
    _light('summit', 0xFFFFF2DF, 0xFFFFFCF5, 0xFF1D2C4E, 0xFF5F5A6E, 0xFFF4E4CA, 0xFFFF9A2E, 0xFFFFE0AA, 0xFFF6E5C7, 0xFF9C4708),
    _dark('summit', 0xFF141A2E, 0xFF1F2842, 0xFF3D4767, 0xFF5B3F1D, 0xFF303A56, 0xFFFFA340, 0xFFFFBE75, 0xFFB9BED2),
  ),
  'pastel': (
    _light('pastel', 0xFFFFF3F7, 0xFFFFFFFF, 0xFF2C2147, 0xFF65587C, 0xFFF3E5EE, 0xFFF17DA2, 0xFFF3E0FD, 0xFFF5E4EE, 0xFF7236A6),
    _dark('pastel', 0xFF1D1327, 0xFF2B1D39, 0xFF4B3460, 0xFF4A2D5C, 0xFF3D2A4D, 0xFFF58BB0, 0xFFE0AEFF, 0xFFC9B4D6),
  ),
};

Tokens tokensFor(String id, {required bool dark}) {
  final p = _themes[id] ?? _themes['cloud']!;
  return dark ? p.$2 : p.$1;
}

ThemeData buildTheme(AppSettings s, Brightness platform, {bool highContrast = false, bool arabic = false}) {
  final dark = s.brightness == 'dark' || (s.brightness == 'system' && platform == Brightness.dark);
  var t = tokensFor(s.theme, dark: dark);
  if (highContrast) {
    t = t.copyWith(
      ink: t.dark ? Colors.white : Colors.black,
      muted: t.dark ? const Color(0xFFE6E2F5) : const Color(0xFF2A2F42),
      outline: t.dark ? Colors.white : Colors.black,
      divider: t.muted,
    );
  }
  return ThemeData(
    useMaterial3: true,
    brightness: t.dark ? Brightness.dark : Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: t.primary,
      brightness: t.dark ? Brightness.dark : Brightness.light,
      primary: t.link,
      surface: t.card,
      onSurface: t.ink,
    ),
    scaffoldBackgroundColor: t.bg,
    fontFamily: arabic ? 'Cairo' : 'Nunito',
    fontFamilyFallback: const ['Cairo', 'Nunito'],
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(cursorColor: t.link, selectionHandleColor: t.link),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.chip,
      actionTextColor: t.dark ? const Color(0xFF5A41B8) : Tokens.yellow,
      contentTextStyle: TextStyle(color: t.onChip, fontFamily: arabic ? 'Cairo' : 'Nunito', fontWeight: FontWeight.w700, fontSize: 14),
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: t.outline, width: 1.75),
      ),
    ),
    extensions: [t],
  );
}

extension Look on BuildContext {
  Tokens get t => Theme.of(this).extension<Tokens>()!;
  bool get arabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Rounded heading face.
  TextStyle h(double size, {Color? c, int w = 600, double? height}) => _h(size, c, (w + (arabic ? 200 : 100)).clamp(100, arabic ? 800 : 700), height);

  // One step up matches the designs; Cairo looks lighter still and needs two.
  TextStyle _h(double size, Color? c, int w, double? height) => TextStyle(
    fontFamily: arabic ? 'Cairo' : 'Fredoka',
    fontFamilyFallback: const ['Cairo'],
    fontSize: size,
    height: height ?? (arabic ? 1.4 : 1.2),
    fontWeight: FontWeight.values[w ~/ 100 - 1],
    fontVariations: [FontVariation('wght', w.toDouble())],
    color: c ?? t.ink,
  );

  /// Body face.
  TextStyle b(double size, {Color? c, int w = 700, double? height}) => TextStyle(
    fontFamily: arabic ? 'Cairo' : 'Nunito',
    fontFamilyFallback: const ['Cairo'],
    fontSize: size,
    height: height ?? 1.35,
    fontWeight: FontWeight.values[w ~/ 100 - 1],
    fontVariations: [FontVariation('wght', w.toDouble())],
    color: c ?? t.ink,
  );
}
