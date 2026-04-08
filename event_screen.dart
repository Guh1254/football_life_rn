// lib/presentation/screens/event/event_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/game_event.dart';
import '../../providers/game_provider.dart';

class EventScreen extends ConsumerWidget {
  const EventScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final ev = state.currentEvent;
    final p = state.player;
    if (ev == null || p == null) return const SizedBox.shrink();

    final phaseColor = _phaseColor(p.fase);
    final phaseLabel = {'infancia': 'INFÂNCIA', 'base': 'BASE', 'profissional': 'PROFISSIONAL', 'veterano': 'VETERANO'}[p.fase] ?? 'EVENTO';

    return Scaffold(
      backgroundColor: AC.bg,
      body: SafeArea(child: Column(children: [
        Container(height: 4, decoration: BoxDecoration(gradient: LinearGradient(colors: [phaseColor.withOpacity(0), phaseColor, phaseColor.withOpacity(0)]))),
        Container(color: AC.bg2, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), child: Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), decoration: BoxDecoration(color: phaseColor.withOpacity(0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: phaseColor.withOpacity(0.35))),
            child: Text(phaseLabel, style: AT.bebas(11, c: phaseColor, ls: 2))),
          const SizedBox(width: 12),
          Expanded(child: Text('${ev.emoji} ${ev.title}', style: AT.bebas(20), maxLines: 1, overflow: TextOverflow.ellipsis)),
          Text('${p.idade.toInt()}a', style: AT.outfit(12, c: AC.textMut)),
        ])),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Advisor
            if (ev.advisor != null) Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFF0D1A12), borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)), border: Border.all(color: AC.green.withOpacity(0.3))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 30, height: 30, decoration: BoxDecoration(color: AC.green.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: AC.green.withOpacity(0.4))), child: const Center(child: Text('🤖', style: TextStyle(fontSize: 14)))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('CONSELHEIRO', style: AT.outfit(9, c: AC.green, w: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(ev.advisor!, style: AT.outfit(13, c: AC.greenL), height: 1.55),
                ])),
              ]),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1),

            const SizedBox(height: 14),
            // Description
            FLCard(child: Text(ev.desc, style: AT.outfit(15, c: const Color(0xFFD1D5DB)), height: 1.65))
                .animate().fadeIn(delay: 150.ms),
            const SizedBox(height: 20),
            Text('SUAS ESCOLHAS', style: AT.label),
            const SizedBox(height: 10),
            ...ev.choices.asMap().entries.map((entry) {
              final i = entry.key; final ch = entry.value;
              return _ChoiceCard(choice: ch, index: i, onTap: () => ref.read(gameProvider.notifier).resolveEventChoice(ch))
                  .animate(delay: Duration(milliseconds: 250 + i * 100)).fadeIn().slideY(begin: 0.12);
            }),
          ]),
        )),
      ])),
    );
  }

  Color _phaseColor(String f) {
    switch (f) { case 'infancia': return AC.green; case 'base': return AC.blue; case 'profissional': return AC.gold; case 'veterano': return AC.orange; default: return AC.textMut; }
  }
}

class _ChoiceCard extends StatefulWidget {
  final EventChoice choice; final int index; final VoidCallback onTap;
  const _ChoiceCard({required this.choice, required this.index, required this.onTap});
  @override State<_ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<_ChoiceCard> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final letters = ['A', 'B', 'C', 'D'];
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(duration: 120.ms, transform: Matrix4.identity()..scale(_pressed ? 0.97 : 1.0),
        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _pressed ? AC.bg4 : AC.bg3, borderRadius: BorderRadius.circular(16), border: Border.all(color: _pressed ? AC.green.withOpacity(0.5) : AC.bg4, width: _pressed ? 1.5 : 1)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(color: AC.bg4, borderRadius: BorderRadius.circular(8)), child: Center(child: Text(letters[widget.index], style: AT.bebas(18, c: AC.textMut)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.choice.label, style: AT.outfit(15, w: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(widget.choice.desc, style: AT.outfit(12, c: AC.textMut), height: 1.4),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 4, children: [
              FLChip(widget.choice.tag, bg: AC.green.withOpacity(0.15), textColor: AC.greenL),
              if (widget.choice.risk != null) FLChip('⚠️ Risco', bg: AC.red.withOpacity(0.15), textColor: const Color(0xFFFCA5A5)),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 4, runSpacing: 3, children: widget.choice.effect.toDeltas().map((d) =>
              Text(d.label, style: AT.outfit(10, c: d.isPositive ? AC.greenL : const Color(0xFFFCA5A5), w: FontWeight.w600))
            ).toList()),
          ])),
          const Icon(Icons.arrow_forward_ios, color: AC.bg5, size: 14),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  RESULT SCREEN
// ─────────────────────────────────────────────

// lib/presentation/screens/result/result_screen.dart
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final outcome = state.lastOutcome ?? '';
    final deltas = state.lastDeltas;
    final newAchievements = state.newAchievements;

    final isGood = !outcome.contains('🚨') && !outcome.contains('Lesão grave');

    return Scaffold(
      backgroundColor: AC.bg,
      body: SafeArea(child: Column(children: [
        Container(height: 4, color: isGood ? AC.green : AC.red),
        Container(color: AC.bg2, padding: const EdgeInsets.all(16), child: Row(children: [
          Text('RESULTADO', style: AT.bebas(24)),
          const Spacer(),
          if (state.player != null) FLChip('OVR ${state.player!.overall}', bg: AC.bg3, textColor: AC.gold),
        ])),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          child: Column(children: [
            Text(isGood ? '⚽' : '🏥', style: const TextStyle(fontSize: 56))
                .animate().scale(begin: const Offset(0.3, 0.3), duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            FLCard(child: Text(outcome, style: AT.outfit(15, c: const Color(0xFFD1D5DB), h: 1.65), textAlign: TextAlign.center))
                .animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 20),
            if (deltas.isNotEmpty) ...[
              Text('EFEITOS', style: AT.label), const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.8,
                children: deltas.map((d) => _EffectCell(delta: d)).toList(),
              ).animate().fadeIn(delay: 350.ms),
              const SizedBox(height: 20),
            ],
            if (newAchievements.isNotEmpty) ...[
              FLCard(borderColor: AC.gold.withOpacity(0.4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('🏆 CONQUISTA DESBLOQUEADA!', style: AT.bebas(14, c: AC.gold)),
                const SizedBox(height: 8),
                ...newAchievements.map((id) {
                  final ach = _achById(id);
                  if (ach == null) return const SizedBox.shrink();
                  return Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('${ach.$1} ${ach.$2}', style: AT.outfit(13, c: AC.text)));
                }),
              ])).animate().fadeIn(delay: 450.ms),
              const SizedBox(height: 16),
            ],
            PrimaryButton(label: 'CONTINUAR →', onTap: () => ref.read(gameProvider.notifier).continueFromResult())
                .animate().fadeIn(delay: 500.ms),
          ]),
        )),
      ])),
    );
  }

  (String, String)? _achById(String id) {
    const map = {
      'first_contract': ('✍️', 'Primeira Assinatura'),
      'first_goal': ('⚽', 'Primeiro Gol'),
      'ten_goals': ('🎯', 'Artilheiro em Formação'),
      'fifty_goals': ('💯', 'Cinquentão'),
      'hundred_goals': ('🏹', 'Centenário'),
      'first_title': ('🏆', 'Campeão'),
      'five_titles': ('👑', 'Colecionador de Troféus'),
      'ovr_70': ('📈', 'Subindo'),
      'ovr_80': ('🌟', 'Nível de Elite'),
      'ovr_90': ('🐐', 'Melhor do Mundo'),
      'millionaire': ('💰', 'Milionário'),
      'billionaire': ('💎', 'Bilionário'),
      'famous': ('⭐', 'Famoso'),
      'legend': ('🏅', 'Lenda'),
      'europe': ('✈️', 'Europeu'),
    };
    return map[id];
  }
}

class _EffectCell extends StatelessWidget {
  final AttrDelta delta;
  const _EffectCell({required this.delta});
  @override
  Widget build(BuildContext context) {
    final color = delta.isPositive ? AC.green : AC.red;
    return Container(
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withOpacity(0.3))),
      child: Center(child: Text(delta.label, style: AT.outfit(11, c: delta.isPositive ? AC.greenL : const Color(0xFFFCA5A5), w: FontWeight.w700), textAlign: TextAlign.center)),
    ).animate().scale(begin: const Offset(0.8, 0.8)).fadeIn();
  }
}

// ─────────────────────────────────────────────
//  CAREER SCREEN (full)
// ─────────────────────────────────────────────

class CareerScreen extends ConsumerWidget {
  const CareerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).player;
    if (p == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AC.bg,
      appBar: AppBar(backgroundColor: AC.bg2, elevation: 0, leading: BackButton(color: AC.textSec, onPressed: () => ref.read(gameProvider.notifier).goToGame()), title: Text('CARREIRA', style: AT.bebas(22))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          UTCard(player: p).animate().scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 20),
          FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ESTATÍSTICAS', style: AT.label), const SizedBox(height: 12),
            _row('⚽ Gols', '${p.career.gols}'),
            _row('🎯 Assistências', '${p.career.assistencias}'),
            _row('🎮 Jogos', '${p.career.jogos}'),
            _row('🏆 Títulos', '${p.career.titulos}'),
            _row('📅 Temporadas', '${p.career.season}'),
            _row('💰 Salário', _fmt(p.career.salario) + '/mês'),
            _row('💎 Patrimônio', _fmt(p.dinheiro)),
          ])),
          const SizedBox(height: 14),
          if (p.career.transfers.isNotEmpty) FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('✈️ TRANSFERÊNCIAS', style: AT.label), const SizedBox(height: 10),
            ...p.career.transfers.map((t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [
              Text('[${t.age}a]', style: AT.outfit(12, c: AC.textMut)), const SizedBox(width: 8),
              Text('${t.fromTeam} → ${t.toTeam}', style: AT.outfit(13)),
            ]))),
          ])),
        ]),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
    Expanded(child: Text(l, style: AT.outfit(13, c: AC.textSec))),
    Text(v, style: AT.outfit(13, w: FontWeight.w700)),
  ]));

  String _fmt(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }
}

// ─────────────────────────────────────────────
//  ACHIEVEMENTS SCREEN
// ─────────────────────────────────────────────

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).player;
    if (p == null) return const SizedBox.shrink();

    const allAchs = [
      ('✍️', 'Primeira Assinatura', 'Assinou seu primeiro contrato.', 'first_contract'),
      ('⚽', 'Primeiro Gol', 'Marcou o primeiro gol.', 'first_goal'),
      ('🎯', 'Artilheiro em Formação', '10 gols na carreira.', 'ten_goals'),
      ('💯', 'Cinquentão', '50 gols na carreira.', 'fifty_goals'),
      ('🏹', 'Centenário', '100 gols na carreira.', 'hundred_goals'),
      ('🏆', 'Campeão', 'Ganhou o primeiro título.', 'first_title'),
      ('👑', 'Colecionador', '5 títulos na carreira.', 'five_titles'),
      ('📈', 'Subindo', 'OVR 70.', 'ovr_70'),
      ('🌟', 'Elite', 'OVR 80.', 'ovr_80'),
      ('🐐', 'GOAT', 'OVR 90.', 'ovr_90'),
      ('💰', 'Milionário', 'R\$1 milhão.', 'millionaire'),
      ('💎', 'Bilionário', 'R\$100 milhões.', 'billionaire'),
      ('⭐', 'Famoso', '10.000 fama.', 'famous'),
      ('🏅', 'Lenda', '100.000 fama.', 'legend'),
      ('✈️', 'Europeu', 'Transferiu-se para a Europa.', 'europe'),
      ('🎖️', 'Veterano', '30 anos de idade.', 'veteran'),
      ('⏳', 'Carreira Longeva', '10 temporadas.', 'long_career'),
      ('🎮', '100 Jogos', '100 partidas disputadas.', 'hundred_games'),
      ('🧘', 'Disciplinado', 'Felicidade acima de 80.', 'disciplined'),
      ('💪', 'Sobrevivente', 'Saúde 100% após lesão grave.', 'survivor'),
    ];

    return Scaffold(
      backgroundColor: AC.bg,
      appBar: AppBar(backgroundColor: AC.bg2, elevation: 0, leading: BackButton(color: AC.textSec, onPressed: () => ref.read(gameProvider.notifier).goToGame()),
        title: Text('CONQUISTAS', style: AT.bebas(22)),
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Text('${p.achievementsUnlocked.length}/${allAchs.length}', style: AT.bebas(18, c: AC.gold)))]),
      body: GridView.count(
        padding: const EdgeInsets.all(16), crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.3,
        children: allAchs.map((a) {
          final unlocked = p.achievementsUnlocked.contains(a.$4);
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: unlocked ? AC.gold.withOpacity(0.08) : AC.bg3, borderRadius: BorderRadius.circular(14), border: Border.all(color: unlocked ? AC.gold.withOpacity(0.4) : AC.bg4)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(unlocked ? a.$1 : '🔒', style: TextStyle(fontSize: 26, color: unlocked ? null : const Color(0xFF1F2937))),
              const SizedBox(height: 6),
              Text(a.$2, style: AT.outfit(12, w: FontWeight.w700, c: unlocked ? AC.text : AC.textDim), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(a.$3, style: AT.outfit(10, c: unlocked ? AC.textMut : AC.textDim), maxLines: 2, overflow: TextOverflow.ellipsis),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HISTORY SCREEN
// ─────────────────────────────────────────────

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).player;
    if (p == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AC.bg,
      appBar: AppBar(backgroundColor: AC.bg2, elevation: 0, leading: BackButton(color: AC.textSec, onPressed: () => ref.read(gameProvider.notifier).goToGame()), title: Text('HISTÓRICO', style: AT.bebas(22))),
      body: p.history.isEmpty
          ? Center(child: Text('Sua história começa agora...', style: AT.outfit(14, c: AC.textMut)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: p.history.length,
              separatorBuilder: (_, __) => const Divider(color: AC.bg4, height: 1),
              itemBuilder: (_, i) {
                final h = p.history[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 8, right: 10), decoration: BoxDecoration(shape: BoxShape.circle, color: h.highlight ? AC.green : AC.bg5)),
                    Expanded(child: Text(h.text, style: AT.outfit(14, c: h.highlight ? AC.text : AC.textSec))),
                  ]),
                );
              },
            ),
    );
  }
}
