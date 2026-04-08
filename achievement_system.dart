// lib/services/achievement_system.dart
import '../models/player.dart';

// ─────────────────────────────────────────────
//  ACHIEVEMENT DEFINITION
// ─────────────────────────────────────────────
class AchievementDef {
  final String id;
  final String title;
  final String desc;
  final String emoji;
  final bool Function(Player p) condition;

  const AchievementDef({
    required this.id,
    required this.title,
    required this.desc,
    required this.emoji,
    required this.condition,
  });
}

// ─────────────────────────────────────────────
//  ACHIEVEMENT SYSTEM
// ─────────────────────────────────────────────
class AchievementSystem {
  static const List<AchievementDef> all = [
    AchievementDef(
      id: 'first_contract',
      emoji: '✍️',
      title: 'Primeira Assinatura',
      desc: 'Assinou seu primeiro contrato profissional.',
      condition: (p) => p.career.salario > 0,
    ),
    AchievementDef(
      id: 'first_goal',
      emoji: '⚽',
      title: 'Primeiro Gol',
      desc: 'Marcou o primeiro gol da carreira.',
      condition: (p) => p.career.gols >= 1,
    ),
    AchievementDef(
      id: 'ten_goals',
      emoji: '🎯',
      title: 'Artilheiro em Formação',
      desc: '10 gols na carreira.',
      condition: (p) => p.career.gols >= 10,
    ),
    AchievementDef(
      id: 'fifty_goals',
      emoji: '💯',
      title: 'Cinquentão',
      desc: '50 gols na carreira.',
      condition: (p) => p.career.gols >= 50,
    ),
    AchievementDef(
      id: 'hundred_goals',
      emoji: '🏹',
      title: 'Centenário',
      desc: '100 gols na carreira.',
      condition: (p) => p.career.gols >= 100,
    ),
    AchievementDef(
      id: 'first_title',
      emoji: '🏆',
      title: 'Campeão',
      desc: 'Ganhou seu primeiro título.',
      condition: (p) => p.career.titulos >= 1,
    ),
    AchievementDef(
      id: 'five_titles',
      emoji: '👑',
      title: 'Colecionador de Troféus',
      desc: '5 títulos na carreira.',
      condition: (p) => p.career.titulos >= 5,
    ),
    AchievementDef(
      id: 'ovr_70',
      emoji: '📈',
      title: 'Subindo',
      desc: 'Atingiu Overall 70.',
      condition: (p) => p.overall >= 70,
    ),
    AchievementDef(
      id: 'ovr_80',
      emoji: '🌟',
      title: 'Nível de Elite',
      desc: 'Atingiu Overall 80.',
      condition: (p) => p.overall >= 80,
    ),
    AchievementDef(
      id: 'ovr_90',
      emoji: '🐐',
      title: 'Melhor do Mundo',
      desc: 'Atingiu Overall 90.',
      condition: (p) => p.overall >= 90,
    ),
    AchievementDef(
      id: 'millionaire',
      emoji: '💰',
      title: 'Milionário',
      desc: 'Acumulou R\$1 milhão.',
      condition: (p) => p.dinheiro >= 1000000,
    ),
    AchievementDef(
      id: 'billionaire',
      emoji: '💎',
      title: 'Bilionário',
      desc: 'Acumulou R\$100 milhões.',
      condition: (p) => p.dinheiro >= 100000000,
    ),
    AchievementDef(
      id: 'famous',
      emoji: '⭐',
      title: 'Famoso',
      desc: 'Alcançou 10.000 de fama.',
      condition: (p) => p.fama >= 10000,
    ),
    AchievementDef(
      id: 'legend',
      emoji: '🏅',
      title: 'Lenda',
      desc: 'Alcançou 100.000 de fama.',
      condition: (p) => p.fama >= 100000,
    ),
    AchievementDef(
      id: 'europe',
      emoji: '✈️',
      title: 'Europeu',
      desc: 'Transferiu-se para a Europa.',
      condition: (p) => p.career.leagueTier == 'EU',
    ),
    AchievementDef(
      id: 'veteran',
      emoji: '🎖️',
      title: 'Veterano',
      desc: 'Chegou aos 30 anos de idade.',
      condition: (p) => p.idade >= 30,
    ),
    AchievementDef(
      id: 'long_career',
      emoji: '⏳',
      title: 'Carreira Longeva',
      desc: 'Jogou 10 temporadas.',
      condition: (p) => p.career.season >= 10,
    ),
    AchievementDef(
      id: 'hundred_games',
      emoji: '🎮',
      title: '100 Jogos',
      desc: 'Disputou 100 partidas.',
      condition: (p) => p.career.jogos >= 100,
    ),
    AchievementDef(
      id: 'disciplined',
      emoji: '🧘',
      title: 'Disciplinado',
      desc: 'Manteve felicidade acima de 80.',
      condition: (p) => p.felicidade >= 80,
    ),
    AchievementDef(
      id: 'survivor',
      emoji: '💪',
      title: 'Sobrevivente',
      desc: 'Recuperou saúde para 100 após lesão grave.',
      condition: (p) => p.saude >= 100,
    ),
  ];

  /// Returns IDs of newly unlocked achievements
  static List<String> checkAll(Player p) {
    final newOnes = <String>[];
    for (final a in all) {
      if (!p.achievementsUnlocked.contains(a.id) && a.condition(p)) {
        newOnes.add(a.id);
      }
    }
    return newOnes;
  }

  static AchievementDef? byId(String id) {
    try { return all.firstWhere((a) => a.id == id); } catch (_) { return null; }
  }
}
