import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Spacing scale — PRD §6.5 (4pt grid).
class S {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const gutter = 16.0;
}

/// Radius scale — PRD §6.4. Nested: inner = outer - padding.
class R {
  static const card = 28.0;
  static const inset = 20.0;
  static const button = 15.0;
  static const field = 12.0;
  static const dialog = 22.0;
  static const pill = 999.0;
}

/// Clay palette for the two themes — PRD §6.2 / §6.7.
class Clay {
  final bool isDark;
  final Color paper;
  final Color paper2;
  final Color surface;
  final Color line;
  final Color ink;
  final Color muted;
  final Color inset;
  final Color signal;
  final Color signalDeep;
  final Color shadow;
  final Color shadowKey;
  final Color glass;
  final Color codeBg;
  final Color codeHead;
  final Color codeInk;
  final Color successText;
  final Color dangerText;

  const Clay._({
    required this.isDark,
    required this.paper,
    required this.paper2,
    required this.surface,
    required this.line,
    required this.ink,
    required this.muted,
    required this.inset,
    required this.signal,
    required this.signalDeep,
    required this.shadow,
    required this.shadowKey,
    required this.glass,
    required this.codeBg,
    required this.codeHead,
    required this.codeInk,
    required this.successText,
    required this.dangerText,
  });

  static const light = Clay._(
    isDark: false,
    paper: Color(0xFFF7F9FD),
    paper2: Color(0xFFEEF2FA),
    surface: Color(0xFFFFFFFF),
    line: Color(0xFFDBE3F2),
    ink: Color(0xFF0B1220),
    muted: Color(0xFF5A6883),
    inset: Color(0xFFEEF2FA),
    signal: Color(0xFF00707F),
    signalDeep: Color(0xFF00A9BD),
    shadow: Color(0x1A10203C),
    shadowKey: Color(0x290B1220),
    glass: Color(0xDBF7F9FD),
    codeBg: Color(0xFF0D1526),
    codeHead: Color(0xFF16213A),
    codeInk: Color(0xFFDBE5F5),
    successText: Color(0xFF16714B),
    dangerText: Color(0xFFB3123F),
  );

  static const dark = Clay._(
    isDark: true,
    paper: Color(0xFF070B14),
    paper2: Color(0xFF162030),
    surface: Color(0xFF162030),
    line: Color(0xFF233044),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFF8B98AB),
    inset: Color(0xFF0F1828),
    signal: Color(0xFF00E5FF),
    signalDeep: Color(0xFF00B8CC),
    shadow: Color(0x8C000000),
    shadowKey: Color(0x59000000),
    glass: Color(0xD6070B14),
    codeBg: Color(0xFF0A1120),
    codeHead: Color(0xFF111D33),
    codeInk: Color(0xFFCBD5E1),
    successText: Color(0xFFCCFF00),
    dangerText: Color(0xFFFF6B8F),
  );

  static Clay of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const accent = Color(0xFF00E5FF);
  static const accent2 = Color(0xFFFF00FF);
  static const accent3 = Color(0xFFCCFF00);
  static const danger = Color(0xFFFF3366);
  static const accentInk = Color(0xFF0B1220);
  static const accentDeep = Color(0xFF00A9BD);
  static const accent2Deep = Color(0xFFB300B3);
  static const accent3Deep = Color(0xFF7E9E00);
  static const dangerDeep = Color(0xFF8C1C38);

  List<BoxShadow> get cardShadow => [
    BoxShadow(color: shadow, blurRadius: 34, offset: const Offset(0, 18)),
    BoxShadow(
      color: shadow.withValues(alpha: isDark ? .28 : .6),
      blurRadius: 12,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: isDark ? const Color(0x14FFFFFF) : const Color(0xFFFFFFFF),
      blurRadius: 0,
      offset: const Offset(0, 1.5),
      spreadRadius: -1,
    ),
  ];
}

/// Typography tokens — PRD §6.3.
class AppText {
  static TextStyle display(double size, Color color) => GoogleFonts.pressStart2p(
    fontSize: size,
    height: 1.35,
    color: color,
    fontStyle: FontStyle.normal,
  );

  static TextStyle head(double size, Color color) =>
      GoogleFonts.silkscreen(fontSize: size, height: 1.3, color: color);

  static TextStyle label(
    double size,
    Color color, {
    double spacing = 1.1,
  }) => GoogleFonts.shareTechMono(
    fontSize: size,
    height: 1.4,
    color: color,
    letterSpacing: spacing,
  );

  static TextStyle body(double size, Color color, {FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.inter(fontSize: size, height: 1.6, color: color, fontWeight: weight);

  static TextStyle mono(double size, Color color) =>
      GoogleFonts.robotoMono(fontSize: size, height: 1.55, color: color);
}

ThemeData buildClayTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? Clay.dark : Clay.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: Clay.accent,
    onPrimary: Clay.accentInk,
    secondary: Clay.accent2,
    onSecondary: Clay.accentInk,
    surface: c.surface,
    onSurface: c.ink,
    error: Clay.danger,
    onError: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.paper,
    splashFactory: NoSplash.splashFactory,
    dividerColor: c.line,
    dialogTheme: DialogThemeData(backgroundColor: c.surface),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.signal,
      selectionColor: Clay.accent.withValues(alpha: .3),
      selectionHandleColor: c.signal,
    ),
  );
}

/// Three soft radial gradients over the paper colour — PRD §6.4.
class ClayBackground extends StatelessWidget {
  final Widget child;
  const ClayBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: c.paper),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!c.isDark) ...[
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.7, -1.05),
                  radius: 1.1,
                  colors: [Color(0xFFDFE9FB), Color(0x00DFE9FB)],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(1.2, -0.6),
                  radius: 1.0,
                  colors: [Color(0xFFE4EEFC), Color(0x00E4EEFC)],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 1.2),
                  radius: 1.0,
                  colors: [Color(0xFFEDF1FA), Color(0xFFEEF2FA)],
                ),
              ),
            ),
          ] else ...[
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.6, -1.1),
                  radius: 1.0,
                  colors: [Color(0xFF1A2A44), Color(0x001A2A44)],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(1.1, -0.4),
                  radius: 0.9,
                  colors: [Color(0xFF1E2A4A), Color(0x001E2A4A)],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 1.2),
                  radius: 1.0,
                  colors: [Color(0xFF0E1E36), Color(0xFF070B14)],
                ),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

/// Date helpers — Indonesian, no intl dependency.
String formatDateId(DateTime d) {
  const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${days[d.weekday - 1]}, ${d.day.toString().padLeft(2, '0')} '
      '${months[d.month - 1]}';
}

String clock(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

String relativeTime(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'BARU SAJA';
  if (diff.inMinutes < 60) return '${diff.inMinutes} MENIT LALU';
  if (diff.inHours < 24) return '${diff.inHours} JAM LALU';
  if (diff.inDays == 1) return 'KEMARIN, ${clock(d)}';
  if (diff.inDays < 30) return '${diff.inDays} HARI LALU';
  return formatDateId(d).toUpperCase();
}
