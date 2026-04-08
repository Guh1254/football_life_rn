// lib/presentation/widgets/card/ut_card.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../models/player.dart';
import '../../../core/theme/app_theme.dart';

class UTCard extends StatelessWidget {
  final Player player;
  final double scale;
  final bool showGlow;

  const UTCard({super.key, required this.player, this.scale = 1.0, this.showGlow = true});

  @override
  Widget build(BuildContext context) {
    final ovr = player.overall;
    final cfg = _CardCfg.forOvr(ovr);

    return Transform.scale(
      scale: scale,
      child: SizedBox(
        width: 200, height: 292,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: cfg.gradient,
            border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.5),
            boxShadow: showGlow ? [BoxShadow(color: cfg.glow.withOpacity(0.35), blurRadius: 22, spreadRadius: 2)] : [],
          ),
          child: Stack(children: [
            // Shimmer overlay
            Positioned.fill(child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.08), Colors.transparent],
                  center: const Alignment(-0.3, -0.5), radius: 1.2,
                ),
              ),
            )),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(children: [
                _topRow(cfg, ovr),
                const SizedBox(height: 6),
                _avatar(),
                const SizedBox(height: 5),
                _name(cfg),
                const SizedBox(height: 2),
                _team(),
                const SizedBox(height: 8),
                _statsGrid(cfg),
              ]),
            ),
            // Flag
            Positioned(top: 8, right: 10, child: Text(player.natFlag, style: const TextStyle(fontSize: 16))),
            // Rarity
            Positioned(bottom: 8, right: 10, child: Text(cfg.rarity, style: TextStyle(fontFamily: 'BebasNeue', fontSize: 9, color: cfg.textColor.withOpacity(0.5), letterSpacing: 1.5))),
          ]),
        ),
      ),
    );
  }

  Widget _topRow(_CardCfg cfg, int ovr) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Column(children: [
        Text('$ovr', style: TextStyle(fontFamily: 'BebasNeue', fontSize: 36, color: cfg.textColor, height: 1, shadows: [Shadow(blurRadius: 8, color: Colors.black45)])),
        Text(player.position, style: TextStyle(fontFamily: 'BebasNeue', fontSize: 12, color: cfg.textColor, letterSpacing: 2)),
      ]),
      const Spacer(),
    ],
  );

  Widget _avatar() => Container(
    width: 80, height: 80,
    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withOpacity(0.2), border: Border.all(color: Colors.white.withOpacity(0.3), width: 2.5)),
    clipBehavior: Clip.antiAlias,
    child: player.photoPath != null && player.photoPath!.isNotEmpty
        ? Image.file(File(player.photoPath!), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _defaultAvatar())
        : _defaultAvatar(),
  );

  Widget _defaultAvatar() {
    const posEmoji = {'ATA': '🎯', 'MEI': '🔄', 'PUN': '⚡', 'VOL': '🔒', 'DEF': '🛡️', 'GOL': '🧤'};
    return Center(child: Text(posEmoji[player.position] ?? '⚽', style: const TextStyle(fontSize: 30)));
  }

  Widget _name(_CardCfg cfg) {
    final dn = (player.nick.isNotEmpty ? player.nick : player.name).toUpperCase();
    return Text(dn, style: TextStyle(fontFamily: 'BebasNeue', fontSize: 18, color: cfg.textColor, letterSpacing: 1.5, shadows: [Shadow(blurRadius: 4, color: Colors.black54)]), maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  Widget _team() => Text(
    (player.career.teamName.isNotEmpty ? player.career.teamName : player.city).toUpperCase(),
    style: TextStyle(fontFamily: 'BebasNeue', fontSize: 9, color: Colors.white.withOpacity(0.55), letterSpacing: 1.5),
    maxLines: 1, overflow: TextOverflow.ellipsis,
  );

  Widget _statsGrid(_CardCfg cfg) {
    final stats = player.position == 'GOL'
        ? [('HAB', player.habilidade), ('FIS', player.fisico), ('INT', player.inteligencia)]
        : [('HAB', player.habilidade), ('FIS', player.fisico), ('INT', player.inteligencia)];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: stats.map((s) => Column(children: [
        Text('${s.$2}', style: TextStyle(fontFamily: 'BebasNeue', fontSize: 15, color: cfg.textColor)),
        Text(s.$1, style: TextStyle(fontSize: 9, color: cfg.textColor.withOpacity(0.65), fontWeight: FontWeight.w600)),
      ])).toList(),
    );
  }
}

class _CardCfg {
  final LinearGradient gradient;
  final Color textColor, glow;
  final String rarity;

  const _CardCfg({required this.gradient, required this.textColor, required this.glow, required this.rarity});

  factory _CardCfg.forOvr(int o) {
    if (o >= 87) return _CardCfg(
      gradient: const LinearGradient(colors: [Color(0xFF7C4700), Color(0xFFC87E00), Color(0xFFE8A820), Color(0xFFC87E00), Color(0xFF7C4700)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      textColor: const Color(0xFF1A0A00), glow: AC.gold, rarity: 'LENDÁRIO',
    );
    if (o >= 78) return _CardCfg(
      gradient: const LinearGradient(colors: [Color(0xFF1A2A5E), Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF2563EB), Color(0xFF1A2A5E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      textColor: Colors.white, glow: AC.blue, rarity: 'ÉPICO',
    );
    if (o >= 68) return _CardCfg(
      gradient: const LinearGradient(colors: [Color(0xFF1F402A), Color(0xFF16A34A), Color(0xFF22C55E), Color(0xFF16A34A), Color(0xFF1F402A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      textColor: Colors.white, glow: AC.green, rarity: 'RARO',
    );
    return _CardCfg(
      gradient: const LinearGradient(colors: [Color(0xFF1A1F2E), Color(0xFF374151), Color(0xFF4B5563), Color(0xFF374151), Color(0xFF1A1F2E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      textColor: Colors.white, glow: AC.bg5, rarity: 'COMUM',
    );
  }
}
