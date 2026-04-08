// lib/presentation/screens/game/game_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/player.dart';
import '../../../services/game_engine.dart';
import '../../providers/game_provider.dart';
import '../../widgets/card/ut_card.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});
  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() { super.initState(); _tabs = TabController(length: 4, vsync: this); }
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final p = state.player;
    if (p == null) return const SizedBox.shrink();

    // Offline modal
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.showOfflineModal && mounted) _showOfflineModal(p, state.offlineEarnings);
    });

    // Achievement toast
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (state.newAchievements.isNotEmpty && mounted) {
        _showAchievementToast(state.newAchievements.first);
      }
    });

    return Scaffold(
      backgroundColor: AC.bg,
      body: SafeArea(child: Column(children: [
        _TopBar(player: p),
        _MiniStatBars(player: p),
        _buildTabs(),
        Expanded(child: TabBarView(controller: _tabs, children: [
          _LifeTab(player: p),
          _StatsTab(player: p),
          _CareerTab(player: p),
          _CardTab(player: p),
        ])),
      ])),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: state.isLoading ? null : () => ref.read(gameProvider.notifier).advanceYear(),
        backgroundColor: AC.green,
        icon: state.isLoading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('⏩', style: TextStyle(fontSize: 18)),
        label: Text(state.isLoading ? 'AVANÇANDO...' : 'AVANÇAR ANO', style: AT.bebas(16)),
      ),
    );
  }

  Widget _buildTabs() => Container(
    color: AC.bg,
    child: TabBar(
      controller: _tabs,
      indicatorColor: AC.green, labelColor: AC.green, unselectedLabelColor: AC.textDim,
      dividerColor: AC.bg4, indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: AT.bebas(10, ls: 0.5),
      tabs: const [Tab(text: '📖 VIDA'), Tab(text: '📊 STATUS'), Tab(text: '⚽ CARREIRA'), Tab(text: '🎴 CARTA')],
    ),
  );

  void _showOfflineModal(Player p, double earn) {
    final fmtEarn = _fmt(earn);
    showDialog(context: context, barrierDismissible: false, builder: (_) => _OfflineModal(
      earnings: fmtEarn,
      onCollect: () { ref.read(gameProvider.notifier).collectOfflineEarnings(); Navigator.pop(context); },
      onDouble: () { ref.read(gameProvider.notifier).collectOfflineEarnings(doubled: true); Navigator.pop(context); },
    ));
  }

  void _showAchievementToast(String id) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('🏆 Conquista desbloqueada!', style: AT.outfit(14, w: FontWeight.w700)),
      backgroundColor: AC.gold.withOpacity(0.9),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  String _fmt(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }
}

// ── TOP BAR ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final Player player;
  const _TopBar({required this.player});

  @override
  Widget build(BuildContext context) => Container(
    color: AC.bg2, padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
    child: Row(children: [
      // Avatar circle
      Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AC.green, width: 2), color: AC.bg3),
        clipBehavior: Clip.antiAlias,
        child: const Icon(Icons.person, color: AC.textMut, size: 22)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(player.nick.isNotEmpty ? player.nick : player.name, style: AT.bebas(17)),
        Text('${_fase(player.fase)} · ${player.career.teamName.isNotEmpty ? player.career.teamName : player.city} · ${player.position}', style: AT.outfit(11, c: AC.textMut)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(_fmt(player.dinheiro), style: AT.bebas(17, c: AC.gold)),
        Text('${player.idade.toInt()} anos · OVR ${player.overall}', style: AT.outfit(11, c: AC.textMut)),
      ]),
    ]),
  );

  String _fase(String f) {
    const m = {'infancia': 'Infância', 'base': 'Base', 'profissional': 'Profissional', 'veterano': 'Veterano', 'aposentado': 'Aposentado'};
    return m[f] ?? f;
  }

  String _fmt(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }
}

// ── MINI STAT BARS ────────────────────────────────────────────────────────────

class _MiniStatBars extends StatelessWidget {
  final Player player;
  const _MiniStatBars({required this.player});

  @override
  Widget build(BuildContext context) => Container(
    color: AC.bg2, padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: Row(children: [
      _bar('❤️', player.saude, AC.red),
      const SizedBox(width: 8),
      _bar('😊', player.felicidade, AC.gold),
      const SizedBox(width: 8),
      _bar('⭐', (player.fama / 1000).clamp(0, 100).toInt(), AC.purple),
      const SizedBox(width: 8),
      _bar('🏋️', player.fisico, AC.green),
    ]),
  );

  Widget _bar(String icon, int val, Color color) => Expanded(child: Column(children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(icon, style: const TextStyle(fontSize: 10)),
      Text('$val', style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    ]),
    const SizedBox(height: 3),
    ClipRRect(borderRadius: BorderRadius.circular(2), child: LinearProgressIndicator(
      value: val / 100, backgroundColor: AC.bg4, valueColor: AlwaysStoppedAnimation(color), minHeight: 4,
    )),
  ]));
}

// ── LIFE TAB ─────────────────────────────────────────────────────────────────

class _LifeTab extends ConsumerWidget {
  final Player player;
  const _LifeTab({required this.player});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final fases = ['infancia', 'base', 'profissional', 'veterano', 'aposentado'];
    final faseIdx = fases.indexOf(player.fase).clamp(0, 4);
    final faseLabels = ['Infância', 'Base', 'Profissional', 'Veterano', 'Aposentado'];
    final faseDesc = [
      'De 0 a 12 anos. Aprenda a amar o futebol.',
      'De 13 a 17 anos. Base técnica e primeiros contratos.',
      'De 18 a 29 anos. Auge da carreira profissional.',
      'De 30 a 35 anos. Experiência vs físico.',
      'Sua carreira chegou ao fim. Que legado você deixou?',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(children: [
        // OVR Card
        FLCard(child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('OVERALL', style: AT.label),
            ShaderMask(
              shaderCallback: (b) => const LinearGradient(colors: [Colors.white, AC.gold, AC.orange]).createShader(b),
              child: Text('${player.overall}', style: AT.bebas(60, ls: 1)),
            ),
            Text('${player.name} · ${player.idade.toInt()} anos', style: AT.outfit(12, c: AC.textMut)),
          ]),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            FLChip('⚽ ${player.career.gols} gols', bg: AC.green.withOpacity(0.15), textColor: AC.greenL),
            const SizedBox(height: 4),
            FLChip('⭐ ${_fmtNum(player.fama)} fama', bg: AC.gold.withOpacity(0.15), textColor: const Color(0xFFFDE68A)),
            const SizedBox(height: 4),
            FLChip('🏆 ${player.career.titulos} títulos', bg: AC.purple.withOpacity(0.15), textColor: const Color(0xFFC4B5FD)),
          ]),
        ])).animate().fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 12),

        // Phase indicator
        FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SUA FASE', style: AT.label),
          const SizedBox(height: 10),
          Row(children: List.generate(5, (i) => Expanded(child: Container(
            margin: EdgeInsets.only(right: i < 4 ? 4 : 0), height: 5,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), color: i <= faseIdx ? AC.green : AC.bg4),
          )))),
          const SizedBox(height: 8),
          Text(faseLabels[faseIdx], style: AT.bebas(18, c: AC.green)),
          Text(faseDesc[faseIdx], style: AT.outfit(12, c: AC.textMut)),
        ])).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 12),

        // News headline
        if (state.newsHeadline != null) ...[
          FLCard(borderColor: AC.gold.withOpacity(0.3), child: Row(children: [
            const Text('📰', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(child: Text(state.newsHeadline!, style: AT.outfit(13, c: AC.textPrimary))),
          ])).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 12),
        ],

        // History preview
        if (player.history.isNotEmpty) ...[
          FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('📖 SUA HISTÓRIA', style: AT.label),
              GestureDetector(
                onTap: () => ref.read(gameProvider.notifier).goTo(AppScreen.history),
                child: Text('VER TUDO', style: AT.outfit(11, c: AC.green, w: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 10),
            ...player.history.take(4).map((h) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(h.text, style: AT.outfit(13, c: h.highlight ? AC.text : AC.textMut)),
            )),
          ])).animate().fadeIn(delay: 300.ms),
        ],
      ]),
    );
  }

  String _fmtNum(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}

// ── STATS TAB ─────────────────────────────────────────────────────────────────

class _StatsTab extends StatelessWidget {
  final Player player;
  const _StatsTab({required this.player});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ATRIBUTOS DO JOGADOR', style: AT.label), const SizedBox(height: 14),
        StatBar(label: 'Habilidade', emoji: '⚽', value: player.habilidade, color: AC.orange),
        StatBar(label: 'Físico', emoji: '💪', value: player.fisico, color: AC.green),
        StatBar(label: 'Inteligência', emoji: '🧠', value: player.inteligencia, color: AC.blue),
        StatBar(label: 'Felicidade', emoji: '😊', value: player.felicidade, color: AC.gold),
        StatBar(label: 'Saúde', emoji: '❤️', value: player.saude, color: AC.red),
      ])),
      const SizedBox(height: 14),
      FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DINHEIRO & FAMA', style: AT.label), const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _statBlock('💰', 'Patrimônio', _fmt(player.dinheiro), AC.gold)),
          const SizedBox(width: 10),
          Expanded(child: _statBlock('⭐', 'Fama', _fmtNum(player.fama), AC.purple)),
        ]),
      ])),
      const SizedBox(height: 14),
      FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('OVERALL', style: AT.label), const SizedBox(height: 8),
        Row(children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(colors: [Colors.white, AC.gold]).createShader(b),
            child: Text('${player.overall}', style: AT.bebas(52)),
          ),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(player.raridade, style: AT.bebas(16, c: _rarityColor(player.raridade))),
            Text(player.position, style: AT.outfit(13, c: AC.textSec)),
            Text('${player.foot} · ${player.nationality.split(' ').last}', style: AT.outfit(11, c: AC.textMut)),
          ]),
        ]),
      ])),
    ]),
  );

  Widget _statBlock(String em, String label, String val, Color color) => Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AC.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AC.bg4)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Text(em, style: const TextStyle(fontSize: 16)), const SizedBox(width: 6), Text(label, style: AT.outfit(11, c: AC.textMut))]),
      const SizedBox(height: 4),
      Text(val, style: AT.bebas(20, c: color)),
    ]),
  );

  Color _rarityColor(String r) {
    switch (r) { case 'LENDÁRIO': return AC.gold; case 'ÉPICO': return AC.purple; case 'RARO': return AC.blue; default: return AC.textMut; }
  }

  String _fmt(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }

  String _fmtNum(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return '$v';
  }
}

// ── CAREER TAB ────────────────────────────────────────────────────────────────

class _CareerTab extends StatelessWidget {
  final Player player;
  const _CareerTab({required this.player});

  @override
  Widget build(BuildContext context) {
    final tiers = ['D', 'C', 'B', 'A', 'S', 'EU'];
    final tierLabels = {'D': 'Várzea', 'C': 'Série C', 'B': 'Série B', 'A': 'Série A', 'S': 'Libertadores', 'EU': 'Europa'};
    final tierIdx = tiers.indexOf(player.career.leagueTier).clamp(0, 5);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TIME ATUAL', style: AT.label), const SizedBox(height: 6),
          Text(player.career.teamName.isNotEmpty ? player.career.teamName : '— Sem time —', style: AT.bebas(22)),
          Text('${tierLabels[player.career.leagueTier] ?? ""} · Temporada ${player.career.season}', style: AT.outfit(12, c: AC.textMut)),
          const SizedBox(height: 12),
          Text('SALÁRIO MENSAL', style: AT.label), const SizedBox(height: 4),
          Text(_fmt(player.career.salario), style: AT.bebas(22, c: AC.green)),
        ])),
        const SizedBox(height: 12),
        // Stats grid
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.2,
          children: [
            _statTile('⚽ Gols', '${player.career.gols}', AC.orange),
            _statTile('🎯 Assistências', '${player.career.assistencias}', AC.blue),
            _statTile('🎮 Jogos', '${player.career.jogos}', AC.green),
            _statTile('🏆 Títulos', '${player.career.titulos}', AC.gold),
          ],
        ),
        const SizedBox(height: 12),
        // Journey
        FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('JORNADA ATÉ O TOPO', style: AT.label), const SizedBox(height: 12),
          ...tiers.asMap().entries.map((e) {
            final isPast = e.key < tierIdx; final isCurr = e.key == tierIdx;
            return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: isPast ? AC.green : isCurr ? AC.gold : AC.bg4)),
              const SizedBox(width: 10),
              Text(tierLabels[e.value]!, style: AT.outfit(13, c: isCurr ? AC.gold : isPast ? AC.textMut : AC.textDim, w: isCurr ? FontWeight.w700 : FontWeight.w400)),
              if (isCurr) ...[const Spacer(), Text('← VOCÊ', style: AT.outfit(10, c: AC.gold, w: FontWeight.w700))],
            ]));
          }),
        ])),
      ]),
    );
  }

  Widget _statTile(String label, String val, Color color) => Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AC.bg3, borderRadius: BorderRadius.circular(12), border: Border.all(color: AC.bg4)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(label, style: AT.outfit(11, c: AC.textMut, w: FontWeight.w600)),
      const SizedBox(height: 2),
      Text(val, style: AT.bebas(22, c: color)),
    ]),
  );

  String _fmt(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }
}

// ── CARD TAB ──────────────────────────────────────────────────────────────────

class _CardTab extends StatelessWidget {
  final Player player;
  const _CardTab({required this.player});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    child: Column(children: [
      Center(child: UTCard(player: player)).animate().scale(begin: const Offset(0.9, 0.9), duration: 500.ms, curve: Curves.elasticOut),
      const SizedBox(height: 20),
      FLCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('RARIDADES', style: AT.label), const SizedBox(height: 12),
        Row(children: [
          _rarity('COMUM', AC.textMut, '< 68'),
          const SizedBox(width: 8),
          _rarity('RARO', AC.green, '68–77'),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          _rarity('ÉPICO', AC.purple, '78–86'),
          const SizedBox(width: 8),
          _rarity('LENDÁRIO', AC.gold, '87+'),
        ]),
      ])),
    ]),
  );

  Widget _rarity(String label, Color color, String range) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    decoration: BoxDecoration(color: color.withOpacity(0.1), border: Border.all(color: color.withOpacity(0.3)), borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(label, style: AT.bebas(14, c: color)),
      Text('OVR $range', style: AT.outfit(10, c: AC.textMut)),
    ]),
  ));
}

// ── OFFLINE MODAL ─────────────────────────────────────────────────────────────

class _OfflineModal extends StatelessWidget {
  final String earnings;
  final VoidCallback onCollect, onDouble;
  const _OfflineModal({required this.earnings, required this.onCollect, required this.onDouble});

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AC.bg2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('💰', style: TextStyle(fontSize: 52)),
      const SizedBox(height: 12),
      Text('BEM-VINDO DE VOLTA!', style: AT.bebas(24, c: AC.gold)),
      const SizedBox(height: 6),
      Text('Você estava offline', style: AT.outfit(13, c: AC.textMut)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AC.bg, borderRadius: BorderRadius.circular(14)), child: Column(children: [
        Text(earnings, style: AT.bebas(36, c: AC.gold)),
        Text('ganhos offline', style: AT.outfit(12, c: AC.textMut)),
      ])),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: onCollect, child: const Text('COLETAR!')),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: onDouble,
        style: OutlinedButton.styleFrom(side: const BorderSide(color: AC.purple), foregroundColor: AC.purple, minimumSize: const Size(double.infinity, 48)),
        child: Text('📺 Assistir vídeo → 2× os ganhos', style: AT.outfit(13, c: AC.purple)),
      ),
    ])),
  );
}
