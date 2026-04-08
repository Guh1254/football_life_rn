// lib/models/player.dart
import 'dart:convert';

// ─────────────────────────────────────────────
//  PLAYER MODEL
// ─────────────────────────────────────────────
class Player {
  final String id;
  final String name;
  final String nick;
  final String city;
  final String nationality;
  final String natFlag;
  final String position; // ATA MEI DEF GOL PUN VOL
  final String foot;
  final String origin;   // humilde rico lenda suburbio
  final String? photoPath;

  // ── CORE ATTRIBUTES (0–100) ──
  final int habilidade;
  final int fisico;
  final int inteligencia;
  final int felicidade;
  final int saude;       // health — 0 = lesão grave

  // ── SOCIAL ──
  final int fama;        // 0–1 000 000
  final double dinheiro;

  // ── LIFE ──
  final double idade;
  final String fase;     // infancia base profissional veterano aposentado

  // ── CAREER ──
  final CareerStats career;

  // ── PROGRESS ──
  final List<HistoryEntry> history;
  final List<String>       achievementsUnlocked;
  final List<String>       eventsDone;
  final int                legacyStars;

  // ── META ──
  final DateTime lastSaved;

  const Player({
    required this.id,
    required this.name,
    required this.nick,
    required this.city,
    required this.nationality,
    required this.natFlag,
    required this.position,
    required this.foot,
    required this.origin,
    this.photoPath,
    required this.habilidade,
    required this.fisico,
    required this.inteligencia,
    required this.felicidade,
    required this.saude,
    required this.fama,
    required this.dinheiro,
    required this.idade,
    required this.fase,
    required this.career,
    required this.history,
    required this.achievementsUnlocked,
    required this.eventsDone,
    required this.legacyStars,
    required this.lastSaved,
  });

  // ── COMPUTED ──────────────────────────────────
  int get overall {
    final w = _posWeights[position] ?? _posWeights['ATA']!;
    return ((habilidade * w[0]) + (fisico * w[1]) + (inteligencia * w[2]))
        .round()
        .clamp(1, 99);
  }

  String get raridade {
    final o = overall;
    if (o >= 87) return 'LENDÁRIO';
    if (o >= 78) return 'ÉPICO';
    if (o >= 68) return 'RARO';
    return 'COMUM';
  }

  static const Map<String, List<double>> _posWeights = {
    'ATA': [0.50, 0.30, 0.20],
    'MEI': [0.40, 0.25, 0.35],
    'PUN': [0.48, 0.34, 0.18],
    'VOL': [0.35, 0.35, 0.30],
    'DEF': [0.30, 0.42, 0.28],
    'GOL': [0.35, 0.40, 0.25],
  };

  // ── COPY WITH ─────────────────────────────────
  Player copyWith({
    String? name, String? nick, String? city, String? nationality,
    String? natFlag, String? position, String? foot, String? origin,
    String? photoPath,
    int? habilidade, int? fisico, int? inteligencia,
    int? felicidade, int? saude,
    int? fama, double? dinheiro,
    double? idade, String? fase,
    CareerStats? career,
    List<HistoryEntry>? history,
    List<String>? achievementsUnlocked,
    List<String>? eventsDone,
    int? legacyStars,
  }) => Player(
    id: id,
    name: name ?? this.name,
    nick: nick ?? this.nick,
    city: city ?? this.city,
    nationality: nationality ?? this.nationality,
    natFlag: natFlag ?? this.natFlag,
    position: position ?? this.position,
    foot: foot ?? this.foot,
    origin: origin ?? this.origin,
    photoPath: photoPath ?? this.photoPath,
    habilidade:    _c(habilidade    ?? this.habilidade),
    fisico:        _c(fisico        ?? this.fisico),
    inteligencia:  _c(inteligencia  ?? this.inteligencia),
    felicidade:    _c(felicidade    ?? this.felicidade),
    saude:         _c(saude         ?? this.saude),
    fama:          (fama ?? this.fama).clamp(0, 9999999),
    dinheiro: (dinheiro ?? this.dinheiro).clamp(0, 9999999999),
    idade: idade ?? this.idade,
    fase: fase ?? this.fase,
    career: career ?? this.career,
    history: history ?? this.history,
    achievementsUnlocked: achievementsUnlocked ?? this.achievementsUnlocked,
    eventsDone: eventsDone ?? this.eventsDone,
    legacyStars: legacyStars ?? this.legacyStars,
    lastSaved: DateTime.now(),
  );

  static int _c(int v) => v.clamp(0, 100);

  // ── SERIALISATION ─────────────────────────────
  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'nick': nick, 'city': city,
    'nationality': nationality, 'natFlag': natFlag,
    'position': position, 'foot': foot, 'origin': origin,
    'photoPath': photoPath,
    'habilidade': habilidade, 'fisico': fisico,
    'inteligencia': inteligencia, 'felicidade': felicidade,
    'saude': saude, 'fama': fama, 'dinheiro': dinheiro,
    'idade': idade, 'fase': fase,
    'career': career.toJson(),
    'history': history.map((h) => h.toJson()).toList(),
    'achievementsUnlocked': achievementsUnlocked,
    'eventsDone': eventsDone,
    'legacyStars': legacyStars,
    'lastSaved': lastSaved.toIso8601String(),
  };

  factory Player.fromJson(Map<String, dynamic> j) => Player(
    id: j['id'] as String,
    name: j['name'] as String,
    nick: j['nick'] as String? ?? '',
    city: j['city'] as String? ?? '',
    nationality: j['nationality'] as String? ?? '🇧🇷 Brasileiro',
    natFlag: j['natFlag'] as String? ?? '🇧🇷',
    position: j['position'] as String? ?? 'ATA',
    foot: j['foot'] as String? ?? 'Direito',
    origin: j['origin'] as String? ?? 'humilde',
    photoPath: j['photoPath'] as String?,
    habilidade:   j['habilidade']   as int? ?? 50,
    fisico:       j['fisico']       as int? ?? 50,
    inteligencia: j['inteligencia'] as int? ?? 50,
    felicidade:   j['felicidade']   as int? ?? 70,
    saude:        j['saude']        as int? ?? 100,
    fama:         j['fama']         as int? ?? 0,
    dinheiro: (j['dinheiro'] as num?)?.toDouble() ?? 0,
    idade: (j['idade'] as num?)?.toDouble() ?? 8,
    fase: j['fase'] as String? ?? 'infancia',
    career: CareerStats.fromJson(j['career'] as Map<String, dynamic>? ?? {}),
    history: (j['history'] as List<dynamic>? ?? [])
        .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
    achievementsUnlocked: List<String>.from(j['achievementsUnlocked'] as List? ?? []),
    eventsDone: List<String>.from(j['eventsDone'] as List? ?? []),
    legacyStars: j['legacyStars'] as int? ?? 0,
    lastSaved: DateTime.tryParse(j['lastSaved'] as String? ?? '') ?? DateTime.now(),
  );
}

// ─────────────────────────────────────────────
//  CAREER STATS
// ─────────────────────────────────────────────
class CareerStats {
  final String teamName;
  final String leagueTier; // D C B A S EU
  final int season;
  final int gols;
  final int assistencias;
  final int jogos;
  final int titulos;
  final double salario; // per month
  final List<TransferEntry> transfers;

  const CareerStats({
    this.teamName = '',
    this.leagueTier = 'D',
    this.season = 1,
    this.gols = 0,
    this.assistencias = 0,
    this.jogos = 0,
    this.titulos = 0,
    this.salario = 0,
    this.transfers = const [],
  });

  CareerStats copyWith({
    String? teamName, String? leagueTier, int? season,
    int? gols, int? assistencias, int? jogos, int? titulos,
    double? salario, List<TransferEntry>? transfers,
  }) => CareerStats(
    teamName: teamName ?? this.teamName,
    leagueTier: leagueTier ?? this.leagueTier,
    season: season ?? this.season,
    gols: gols ?? this.gols,
    assistencias: assistencias ?? this.assistencias,
    jogos: jogos ?? this.jogos,
    titulos: titulos ?? this.titulos,
    salario: salario ?? this.salario,
    transfers: transfers ?? this.transfers,
  );

  Map<String, dynamic> toJson() => {
    'teamName': teamName, 'leagueTier': leagueTier, 'season': season,
    'gols': gols, 'assistencias': assistencias, 'jogos': jogos,
    'titulos': titulos, 'salario': salario,
    'transfers': transfers.map((t) => t.toJson()).toList(),
  };

  factory CareerStats.fromJson(Map<String, dynamic> j) => CareerStats(
    teamName: j['teamName'] as String? ?? '',
    leagueTier: j['leagueTier'] as String? ?? 'D',
    season: j['season'] as int? ?? 1,
    gols: j['gols'] as int? ?? 0,
    assistencias: j['assistencias'] as int? ?? 0,
    jogos: j['jogos'] as int? ?? 0,
    titulos: j['titulos'] as int? ?? 0,
    salario: (j['salario'] as num?)?.toDouble() ?? 0,
    transfers: (j['transfers'] as List<dynamic>? ?? [])
        .map((e) => TransferEntry.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

// ─────────────────────────────────────────────
//  TRANSFER ENTRY
// ─────────────────────────────────────────────
class TransferEntry {
  final String fromTeam;
  final String toTeam;
  final int age;
  final double fee;

  const TransferEntry({
    required this.fromTeam,
    required this.toTeam,
    required this.age,
    required this.fee,
  });

  Map<String, dynamic> toJson() => {'fromTeam': fromTeam, 'toTeam': toTeam, 'age': age, 'fee': fee};
  factory TransferEntry.fromJson(Map<String, dynamic> j) => TransferEntry(
    fromTeam: j['fromTeam'] as String,
    toTeam: j['toTeam'] as String,
    age: j['age'] as int,
    fee: (j['fee'] as num).toDouble(),
  );
}

// ─────────────────────────────────────────────
//  HISTORY ENTRY
// ─────────────────────────────────────────────
class HistoryEntry {
  final String text;
  final bool highlight;
  final String timestamp;

  const HistoryEntry({required this.text, this.highlight = false, required this.timestamp});

  Map<String, dynamic> toJson() => {'text': text, 'highlight': highlight, 'timestamp': timestamp};
  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    text: j['text'] as String,
    highlight: j['highlight'] as bool? ?? false,
    timestamp: j['timestamp'] as String? ?? '',
  );
}

// ─────────────────────────────────────────────
//  ATTRIBUTE DELTA (for animation)
// ─────────────────────────────────────────────
class AttrDelta {
  final String label;
  final int value;
  bool get isPositive => value >= 0;
  const AttrDelta(this.label, this.value);
}

// ─────────────────────────────────────────────
//  CLUB
// ─────────────────────────────────────────────
class Club {
  final String id;
  final String name;
  final String badge;
  final String city;
  final String tier;
  final int minOverall;
  final double salario;
  final String cor;

  const Club({
    required this.id,
    required this.name,
    required this.badge,
    required this.city,
    required this.tier,
    required this.minOverall,
    required this.salario,
    required this.cor,
  });
}

// ─────────────────────────────────────────────
//  ACHIEVEMENT
// ─────────────────────────────────────────────
class Achievement {
  final String id;
  final String title;
  final String desc;
  final String emoji;
  final String Function(Player p) condition; // returns '' if locked, description if unlocked

  const Achievement({
    required this.id,
    required this.title,
    required this.desc,
    required this.emoji,
    required this.condition,
  });
}
