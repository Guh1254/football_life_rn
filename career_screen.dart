// lib/presentation/screens/career/career_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/card/ut_card.dart';

class CareerScreen extends ConsumerWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).player;
    if (p == null) return const SizedBox.shrink();

    final tiers = ['D', 'C', 'B', 'A', 'S', 'EU'];
    final tierLabels = {
      'D': 'Várzea/Amateur',
      'C': 'Série C',
      'B': 'Série B',
      'A': 'Série A',
      'S': 'Libertadores',
      'EU': 'Liga Europeia',
    };
    final tierIdx = tiers.indexOf(p.career.leagueTier).clamp(0, 5);

    return Scaffold(
      backgroundColor: AC.bg,
      appBar: AppBar(
        backgroundColor: AC.bg2,
        elevation: 0,
        leading: BackButton(
          color: AC.textSec,
          onPressed: () => ref.read(gameProvider.notifier).goToGame(),
        ),
        title: Text('CARREIRA', style: AT.bebas(22)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Card preview
            Center(
              child: UTCard(player: p),
            ).animate().scale(
              begin: const Offset(0.9, 0.9),
              duration: 500.ms,
              curve: Curves.elasticOut,
            ),
            const SizedBox(height: 20),

            // Current club
            FLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TIME ATUAL', style: AT.label),
                  const SizedBox(height: 6),
                  Text(
                    p.career.teamName.isNotEmpty
                        ? p.career.teamName
                        : '— Sem time —',
                    style: AT.bebas(24),
                  ),
                  Text(
                    '${tierLabels[p.career.leagueTier] ?? ""} · Temporada ${p.career.season}',
                    style: AT.outfit(12, c: AC.textMut),
                  ),
                  const SizedBox(height: 14),
                  Text('SALÁRIO MENSAL', style: AT.label),
                  const SizedBox(height: 4),
                  Text(_fmt(p.career.salario), style: AT.bebas(22, c: AC.green)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Stats grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: [
                _statTile('⚽ Gols', '${p.career.gols}', AC.orange),
                _statTile('🎯 Assistências', '${p.career.assistencias}', AC.blue),
                _statTile('🎮 Jogos', '${p.career.jogos}', AC.green),
                _statTile('🏆 Títulos', '${p.career.titulos}', AC.gold),
                _statTile('📅 Temporadas', '${p.career.season}', AC.purple),
                _statTile('💎 Patrimônio', _fmt(p.dinheiro), AC.gold),
              ],
            ),
            const SizedBox(height: 12),

            // Journey
            FLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('JORNADA ATÉ O TOPO', style: AT.label),
                  const SizedBox(height: 12),
                  ...tiers.asMap().entries.map((e) {
                    final isPast = e.key < tierIdx;
                    final isCurr = e.key == tierIdx;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isPast
                                  ? AC.green
                                  : isCurr
                                      ? AC.gold
                                      : AC.bg4,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            tierLabels[e.value]!,
                            style: AT.outfit(
                              13,
                              c: isCurr
                                  ? AC.gold
                                  : isPast
                                      ? AC.textMut
                                      : AC.textDim,
                              w: isCurr
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                          if (isCurr) ...[
                            const Spacer(),
                            Text('← VOCÊ',
                                style: AT.outfit(
                                  10,
                                  c: AC.gold,
                                  w: FontWeight.w700,
                                )),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Transfers
            if (p.career.transfers.isNotEmpty)
              FLCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('✈️ TRANSFERÊNCIAS', style: AT.label),
                    const SizedBox(height: 10),
                    ...p.career.transfers.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Text(
                              '[${t.age}a]',
                              style: AT.outfit(12, c: AC.textMut),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${t.fromTeam} → ${t.toTeam}',
                                style: AT.outfit(13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String val, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AC.bg3,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AC.bg4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                style: AT.outfit(11, c: AC.textMut, w: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(val, style: AT.bebas(20, c: color)),
          ],
        ),
      );

  String _fmt(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }
}
