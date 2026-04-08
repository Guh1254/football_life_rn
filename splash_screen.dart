// lib/presentation/screens/splash/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/game_provider.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AC.bg,
      body: Container(
        decoration: const BoxDecoration(gradient: RadialGradient(colors: [Color(0xFF0D2210), AC.bg], center: Alignment.topCenter, radius: 1.4)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Text('⚽', style: const TextStyle(fontSize: 72))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: 0, end: -10, duration: 1400.ms, curve: Curves.easeInOut),
                const SizedBox(height: 20),
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(colors: [Colors.white, AC.gold, AC.orange, Colors.white]).createShader(b),
                  child: Text('FOOTBALL\nLIFE', textAlign: TextAlign.center, style: AT.bebas(64, ls: 6)),
                ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.85, 0.85)),
                const SizedBox(height: 12),
                Text('DO PELADO AO ESTÁDIO DO MUNDO', style: AT.bebas(13, c: AC.textMut, ls: 3))
                    .animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 10),
                Text('Cada escolha molda sua carreira.', style: AT.outfit(14, c: AC.textSec), textAlign: TextAlign.center)
                    .animate().fadeIn(delay: 600.ms),
                const Spacer(),
                // Feature chips
                Wrap(
                  spacing: 8, runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: ['🌍 8 idiomas', '🤖 IA narrativa', '50+ eventos', '🏆 Conquistas', '💾 Auto-save']
                      .map((t) => FLChip(t, bg: AC.bg3, textColor: AC.textSec))
                      .toList(),
                ).animate().fadeIn(delay: 700.ms),
                const SizedBox(height: 32),
                PrimaryButton(label: 'COMEÇAR NOVA CARREIRA ⚽', onTap: () => ref.read(gameProvider.notifier).goTo(AppScreen.create))
                    .animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
