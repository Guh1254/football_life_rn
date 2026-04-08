// lib/services/game_engine.dart
import 'dart:math';
import '../models/player.dart';
import '../models/game_event.dart';
import 'achievement_system.dart';

// ─────────────────────────────────────────────
//  RESULT TYPES
// ─────────────────────────────────────────────
class AdvanceResult {
  final Player player;
  final List<AttrDelta> deltas;
  final bool hasEvent;
  final List<String> newAchievements;
  final String? randomNewsHeadline;

  const AdvanceResult({
    required this.player,
    required this.deltas,
    required this.hasEvent,
    required this.newAchievements,
    this.randomNewsHeadline,
  });
}

class ChoiceResult {
  final Player player;
  final List<AttrDelta> deltas;
  final String outcome;
  final String? riskMessage;
  final List<String> newAchievements;

  const ChoiceResult({
    required this.player,
    required this.deltas,
    required this.outcome,
    this.riskMessage,
    required this.newAchievements,
  });
}

// ─────────────────────────────────────────────
//  GAME ENGINE
// ─────────────────────────────────────────────
class GameEngine {
  static final _rng = Random();

  // ── ADVANCE YEAR ──────────────────────────────────────────────
  static AdvanceResult advanceYear(Player p) {
    final deltas = <AttrDelta>[];
    var updated = p;

    // Age
    final newIdade = p.idade + 1;
    final newFase = _calcFase(newIdade);
    updated = updated.copyWith(idade: newIdade, fase: newFase);

    // Natural decay / growth based on age
    final ageDecay = _ageModifiers(newIdade);
    updated = updated.copyWith(
      habilidade:   updated.habilidade   + ageDecay['hab']!,
      fisico:       updated.fisico       + ageDecay['fis']!,
      inteligencia: updated.inteligencia + ageDecay['int']!,
      felicidade:   updated.felicidade   + ageDecay['fel']!,
      saude:        updated.saude        + ageDecay['sau']!,
    );
    for (final e in ageDecay.entries) {
      if (e.value != 0) {
        final labels = {'hab': 'Habilidade', 'fis': 'Físico', 'int': 'Inteligência', 'fel': 'Felicidade', 'sau': 'Saúde'};
        deltas.add(AttrDelta(labels[e.key]!, e.value));
      }
    }

    // Career passive income
    if (updated.career.salario > 0 && newFase != 'infancia') {
      final monthlyEarn = updated.career.salario * 12;
      updated = updated.copyWith(dinheiro: updated.dinheiro + monthlyEarn);
      deltas.add(AttrDelta('💰 ${_fmtM(monthlyEarn)}', monthlyEarn.round()));
    }

    // Career stats
    if (['profissional', 'veterano'].contains(newFase)) {
      final golsProb = updated.habilidade / 100;
      final newGols = (golsProb * (5 + _rng.nextInt(15))).round();
      final newAssists = (golsProb * (3 + _rng.nextInt(10))).round();
      updated = updated.copyWith(
        career: updated.career.copyWith(
          gols: updated.career.gols + newGols,
          assistencias: updated.career.assistencias + newAssists,
          jogos: updated.career.jogos + 30 + _rng.nextInt(8),
          season: updated.career.season + 1,
        ),
      );
    }

    // Auto team upgrade based on overall
    updated = _autoUpgradeTeam(updated);

    // Random fame/fama drift
    if (_rng.nextDouble() < 0.3) {
      final famaDelta = _rng.nextInt(100) - 30;
      updated = updated.copyWith(fama: updated.fama + famaDelta);
      if (famaDelta != 0) deltas.add(AttrDelta('⭐ Fama', famaDelta));
    }

    // History
    final entry = HistoryEntry(
      text: '[${newIdade.toInt()}a] ${_yearSummary(updated)}',
      highlight: newIdade == newIdade.floorToDouble() && newIdade.toInt() % 5 == 0,
      timestamp: DateTime.now().toIso8601String(),
    );
    final newHistory = [entry, ...updated.history];
    if (newHistory.length > 60) newHistory.removeLast();
    updated = updated.copyWith(history: newHistory);

    // Check achievements
    final newAchievements = AchievementSystem.checkAll(updated);

    // Random headline
    final headline = _rng.nextDouble() < 0.4 ? _generateHeadline(updated) : null;

    return AdvanceResult(
      player: updated,
      deltas: deltas,
      hasEvent: _shouldTriggerEvent(updated),
      newAchievements: newAchievements,
      randomNewsHeadline: headline,
    );
  }

  // ── RESOLVE CHOICE ────────────────────────────────────────────
  static ChoiceResult resolveChoice(Player p, EventChoice choice) {
    var updated = choice.effect.applyTo(p);
    String? riskMsg;

    // Apply risk
    if (choice.risk != null) {
      final rolled = _rng.nextDouble();
      switch (choice.risk) {
        case 'lesao_leve':
          if (rolled < 0.35) {
            updated = updated.copyWith(saude: updated.saude - 20, fisico: updated.fisico - 5);
            riskMsg = '⚠️ Lesão leve! -20 saúde.';
          }
        case 'lesao_grave':
          if (rolled < 0.28) {
            updated = updated.copyWith(saude: updated.saude - 40, fisico: updated.fisico - 12);
            riskMsg = '🚨 Lesão grave! -40 saúde.';
          }
        case 'polemica':
          if (rolled < 0.40) {
            updated = updated.copyWith(fama: updated.fama - 400, felicidade: updated.felicidade - 10);
            riskMsg = '📰 Polêmica na imprensa! -400 fama.';
          }
        case 'expulsao':
          if (rolled < 0.30) {
            updated = updated.copyWith(fama: updated.fama - 200, felicidade: updated.felicidade - 8);
            riskMsg = '🟥 Expulsão! Suspensão de 3 jogos.';
          }
        case 'briga':
          if (rolled < 0.50) {
            updated = updated.copyWith(saude: updated.saude - 8, felicidade: updated.felicidade - 5);
            riskMsg = '💥 Saiu machucado da briga.';
          }
      }
    }

    // History
    final entry = HistoryEntry(
      text: '[${p.idade.toInt()}a] ${choice.label}',
      highlight: true,
      timestamp: DateTime.now().toIso8601String(),
    );
    final newHistory = [entry, ...updated.history];
    if (newHistory.length > 60) newHistory.removeLast();
    updated = updated.copyWith(history: newHistory);

    // Mark done
    final newDone = [...updated.eventsDone];

    // Gols / títulos from choice
    if (choice.effect.gols != null) {
      updated = updated.copyWith(
        career: updated.career.copyWith(gols: updated.career.gols + choice.effect.gols!),
      );
    }
    if (choice.effect.titulos != null) {
      updated = updated.copyWith(
        career: updated.career.copyWith(titulos: updated.career.titulos + choice.effect.titulos!),
      );
    }

    final newAchievements = AchievementSystem.checkAll(updated);

    return ChoiceResult(
      player: updated,
      deltas: choice.effect.toDeltas()..addAll(riskMsg != null ? [AttrDelta(riskMsg, 0)] : []),
      outcome: choice.outcome + (riskMsg != null ? '\n\n$riskMsg' : ''),
      riskMessage: riskMsg,
      newAchievements: newAchievements,
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────

  static String _calcFase(double idade) {
    if (idade < 13) return 'infancia';
    if (idade < 18) return 'base';
    if (idade < 30) return 'profissional';
    if (idade <= 36) return 'veterano';
    return 'aposentado';
  }

  static Map<String, int> _ageModifiers(double idade) {
    if (idade < 13) return {'hab': 2, 'fis': 1, 'int': 1, 'fel': 0, 'sau': 1};
    if (idade < 18) return {'hab': 3, 'fis': 2, 'int': 2, 'fel': 0, 'sau': 0};
    if (idade < 25) return {'hab': 2, 'fis': 1, 'int': 1, 'fel': 0, 'sau': 0};
    if (idade < 30) return {'hab': 1, 'fis': 0, 'int': 2, 'fel': 0, 'sau': 0};
    if (idade < 33) return {'hab': 0, 'fis': -1, 'int': 2, 'fel': 0, 'sau': -1};
    if (idade < 36) return {'hab': -1, 'fis': -2, 'int': 2, 'fel': -2, 'sau': -2};
    return {'hab': -3, 'fis': -4, 'int': 1, 'fel': -3, 'sau': -3};
  }

  static Player _autoUpgradeTeam(Player p) {
    final ovr = p.overall;
    final clubs = ClubDatabase.all;
    final suitable = clubs.where((c) => ovr >= c.minOverall).toList()
      ..sort((a, b) => b.minOverall.compareTo(a.minOverall));

    if (suitable.isEmpty) return p;
    final best = suitable.first;

    // Only upgrade, never downgrade unless player wants
    final currentTierRank = _tierRank(p.career.leagueTier);
    final newTierRank = _tierRank(best.tier);
    if (newTierRank <= currentTierRank && p.career.teamName.isNotEmpty) return p;

    return p.copyWith(
      career: p.career.copyWith(
        teamName: best.name,
        leagueTier: best.tier,
        salario: best.salario,
      ),
    );
  }

  static int _tierRank(String t) {
    const r = {'D': 0, 'C': 1, 'B': 2, 'A': 3, 'S': 4, 'EU': 5};
    return r[t] ?? 0;
  }

  static bool _shouldTriggerEvent(Player p) {
    final base = 0.65;
    final bonus = p.idade > 17 ? 0.10 : 0.0;
    return _rng.nextDouble() < (base + bonus);
  }

  static String _yearSummary(Player p) {
    final parts = <String>[];
    if (p.career.teamName.isNotEmpty) parts.add(p.career.teamName);
    if (['profissional', 'veterano'].contains(p.fase)) {
      parts.add('OVR ${p.overall}');
    }
    return parts.join(' · ');
  }

  static String _generateHeadline(Player p) {
    final headlines = [
      '${p.nick.isNotEmpty ? p.nick : p.name} é destaque na temporada',
      'Clube monitora o futuro craque ${p.nick.isNotEmpty ? p.nick : p.name}',
      '"${p.nick.isNotEmpty ? p.nick : p.name} tem potencial enorme", diz técnico',
      '${p.nick.isNotEmpty ? p.nick : p.name} brilha e atrai olheiros europeus',
      'A ascensão de ${p.nick.isNotEmpty ? p.nick : p.name}: do pelado ao profissional',
    ];
    return headlines[_rng.nextInt(headlines.length)];
  }

  static String _fmtM(double v) {
    if (v >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.toStringAsFixed(0)}';
  }
}

// ─────────────────────────────────────────────
//  CLUB DATABASE — 15 clubes fictícios
// ─────────────────────────────────────────────
class ClubDatabase {
  static const List<Club> all = [
    Club(id: 'c01', name: 'Pelada do Bairro',  badge: '⚽', city: 'Sua Cidade', tier: 'D', minOverall: 0,  salario: 0,       cor: '#6B7280'),
    Club(id: 'c02', name: 'EC União',           badge: '🔵', city: 'Interior',   tier: 'D', minOverall: 30, salario: 800,     cor: '#3B82F6'),
    Club(id: 'c03', name: 'Atlético Paulista',  badge: '🔴', city: 'São Paulo',  tier: 'C', minOverall: 42, salario: 2500,    cor: '#EF4444'),
    Club(id: 'c04', name: 'União Carioca',      badge: '⚫', city: 'Rio',        tier: 'C', minOverall: 45, salario: 3000,    cor: '#111827'),
    Club(id: 'c05', name: 'Esporte Mineiro',    badge: '⚪', city: 'BH',         tier: 'B', minOverall: 55, salario: 8000,    cor: '#F9FAFB'),
    Club(id: 'c06', name: 'Tricolor Gaúcho FC', badge: '🔴🔵', city: 'Porto Alegre', tier: 'B', minOverall: 58, salario: 12000, cor: '#8B1A1A'),
    Club(id: 'c07', name: 'Alvinegro Sport',    badge: '⚫⚪', city: 'São Paulo', tier: 'A', minOverall: 65, salario: 40000,  cor: '#1F2937'),
    Club(id: 'c08', name: 'Verdão Esporte',     badge: '🟢', city: 'São Paulo',  tier: 'A', minOverall: 67, salario: 50000,  cor: '#15803D'),
    Club(id: 'c09', name: 'Rubro-Negro CR',     badge: '🔴⚫', city: 'Rio',      tier: 'A', minOverall: 70, salario: 65000,  cor: '#B91C1C'),
    Club(id: 'c10', name: 'Cruzeiro Atlético',  badge: '🔵⚪', city: 'BH',       tier: 'A', minOverall: 68, salario: 55000,  cor: '#1D4ED8'),
    Club(id: 'c11', name: 'Athletico Norte',    badge: '🔴⚫', city: 'Curitiba', tier: 'A', minOverall: 66, salario: 45000,  cor: '#991B1B'),
    Club(id: 'c12', name: 'Estrela do Sul SC',  badge: '🌟', city: 'Florianópolis', tier: 'S', minOverall: 75, salario: 150000, cor: '#D97706'),
    Club(id: 'c13', name: 'Real Lisboa FC',     badge: '👑', city: 'Lisboa',     tier: 'EU', minOverall: 80, salario: 400000, cor: '#B45309'),
    Club(id: 'c14', name: 'Manchester Sky',     badge: '🔵', city: 'Manchester', tier: 'EU', minOverall: 82, salario: 600000, cor: '#0284C7'),
    Club(id: 'c15', name: 'Paris Royal FC',     badge: '🔴🔵', city: 'Paris',   tier: 'EU', minOverall: 84, salario: 800000, cor: '#1E3A5F'),
  ];
}
