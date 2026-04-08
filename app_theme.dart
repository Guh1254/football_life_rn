// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AC { // App Colors
  static const bg      = Color(0xFF09090F);
  static const bg2     = Color(0xFF0D1117);
  static const bg3     = Color(0xFF111827);
  static const bg4     = Color(0xFF1F2937);
  static const bg5     = Color(0xFF374151);
  static const green   = Color(0xFF16A34A);
  static const greenL  = Color(0xFF86EFAC);
  static const gold    = Color(0xFFFBBF24);
  static const red     = Color(0xFFEF4444);
  static const blue    = Color(0xFF3B82F6);
  static const purple  = Color(0xFFA78BFA);
  static const orange  = Color(0xFFF97316);
  static const text    = Color(0xFFE8E8F0);
  static const textSec = Color(0xFF9CA3AF);
  static const textMut = Color(0xFF6B7280);
  static const textDim = Color(0xFF374151);
}

class AT { // App Text Styles
  static TextStyle bebas(double sz, {Color c = AC.text, double ls = 2}) =>
      TextStyle(fontFamily: 'BebasNeue', fontSize: sz, color: c, letterSpacing: ls);

  static TextStyle outfit(double sz, {Color c = AC.text, FontWeight w = FontWeight.w400, double? h}) =>
      GoogleFonts.outfit(fontSize: sz, color: c, fontWeight: w, height: h);

  static final label = outfit(11, c: AC.textMut, w: FontWeight.w700);
}

class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AC.bg,
    colorScheme: const ColorScheme.dark(
      primary: AC.green, secondary: AC.gold, surface: AC.bg3, error: AC.red,
    ),
    cardTheme: CardTheme(
      color: AC.bg3, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AC.bg4)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AC.green, foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: AT.bebas(18),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: AC.bg3,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AC.bg4)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AC.bg4)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AC.green, width: 1.5)),
      hintStyle: const TextStyle(color: AC.textDim),
    ),
    dividerColor: AC.bg4,
    iconTheme: const IconThemeData(color: AC.textSec),
  );
}

// ─────────────────────────────────────────────
//  SHARED WIDGETS
// ─────────────────────────────────────────────

// Gradient text
class GradText extends StatelessWidget {
  final String text;
  final double size;
  final List<Color> colors;
  final TextAlign? align;
  const GradText(this.text, {super.key, this.size = 32, this.colors = const [Colors.white, AC.gold, AC.orange], this.align});

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (b) => LinearGradient(colors: colors).createShader(b),
    child: Text(text, textAlign: align, style: AT.bebas(size)),
  );
}

// Chip/badge
class FLChip extends StatelessWidget {
  final String label;
  final Color bg, textColor;
  const FLChip(this.label, {super.key, this.bg = AC.bg4, this.textColor = AC.textSec});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: AT.outfit(11, c: textColor, w: FontWeight.w700)),
  );
}

// Section card
class FLCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  const FLCard({super.key, required this.child, this.padding, this.borderColor});

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AC.bg3,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor ?? AC.bg4),
    ),
    child: child,
  );
}

// Stat bar
class StatBar extends StatelessWidget {
  final String label;
  final String emoji;
  final int value;
  final Color color;
  final int max;
  const StatBar({super.key, required this.label, required this.emoji, required this.value, required this.color, this.max = 100});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(children: [
      Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Expanded(child: Text(label.toUpperCase(), style: AT.outfit(11, c: AC.textMut, w: FontWeight.w700))),
        Text('$value', style: AT.bebas(18, c: color)),
      ]),
      const SizedBox(height: 4),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value / max),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(
            value: v.clamp(0.0, 1.0),
            backgroundColor: AC.bg4,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 7,
          ),
        ),
      ),
    ]),
  );
}

// Continue / primary button
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const PrimaryButton({super.key, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color ?? AC.green, (color ?? AC.green).withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: (color ?? AC.green).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Text(label, textAlign: TextAlign.center, style: AT.bebas(20)),
    ),
  );
}
