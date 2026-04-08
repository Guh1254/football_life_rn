// lib/presentation/screens/result/result_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/player.dart';
import '../../../services/achievement_system.dart';
import '../../providers/game_provider.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final outcome = state.lastOutcome ?? '';
    final deltas = state.lastDeltas;
    final newAchs = state.newAchievements;
    final p = state.player;
    final isGood = !outcome.contains('🚨') && !outcome.contains('Lesão grave');

    return Scaffold(
      backgroundColor: AC.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Accent bar
            Container(
              height: 4,
              color: isGood ? AC.green : AC.red,
            ),
            // Header
            Container(
              color: AC.bg2,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text('RESULTADO', style: AT.bebas(24)),
                  const Spacer(),
                  if (p != null)
                    FLChip('OVR ${p.overall}', bg: AC.bg3, textColor: AC.gold),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                child: Column(
                  children: [
                    // Icon
                    Text(isGood ? '⚽' : '🏥', style: const TextStyle(fontSize: 60))
                        .animate()
                        .scale(
                          begin: const Offset(0.3, 0.3),
                          duration: 600.ms,
                          curve: Curves.elasticOut,
                        ),
                    const SizedBox(height: 16),

                    // Outcome text
                    FLCard(
                      child: Text(
                        outcome,
                        style: AT.outfit(15, c: const Color(0xFFD1D5DB), h: 1.65),
                        textAlign: TextAlign.center,
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 20),

                    // Deltas grid
                    if (deltas.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('EFEITOS', style: AT.label),
                      ),
                      const SizedBox(height: 10),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.8,
                        children: deltas
                            .map((d) => _EffectCell(delta: d))
                            .toList(),
                      ).animate().fadeIn(delay: 350.ms),
                      const SizedBox(height: 20),
                    ],

                    // New achievements
                    if (newAchs.isNotEmpty) ...[
                      FLCard(
                        borderColor: AC.gold.withOpacity(0.4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('🏆 CONQUISTA DESBLOQUEADA!',
                                style: AT.bebas(14, c: AC.gold)),
                            const SizedBox(height: 8),
                            ...newAchs.map((id) {
                              final def = AchievementSystem.byId(id);
                              if (def == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '${def.emoji} ${def.title}',
                                  style: AT.outfit(13),
                                ),
                              );
                            }),
                          ],
                        ),
                      ).animate().fadeIn(delay: 450.ms),
                      const SizedBox(height: 16),
                    ],

                    // Continue button
                    PrimaryButton(
                      label: 'CONTINUAR →',
                      onTap: () =>
                          ref.read(gameProvider.notifier).continueFromResult(),
                    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EffectCell extends StatelessWidget {
  final AttrDelta delta;
  const _EffectCell({required this.delta});

  @override
  Widget build(BuildContext context) {
    final color = delta.isPositive ? AC.green : AC.red;
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(
          delta.label,
          style: AT.outfit(
            11,
            c: delta.isPositive
                ? AC.greenL
                : const Color(0xFFFCA5A5),
            w: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ).animate().scale(begin: const Offset(0.8, 0.8)).fadeIn();
  }
}
