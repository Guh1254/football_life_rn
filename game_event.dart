// lib/models/game_event.dart
import 'player.dart';

// ─────────────────────────────────────────────
//  GAME EVENT
// ─────────────────────────────────────────────
class GameEvent {
  final String id;
  final String title;
  final String desc;
  final String emoji;
  final List<String> phases;        // infancia base profissional veterano
  final List<EventChoice> choices;
  final String? advisor;            // AI advisor hint text
  final double minIdade;
  final double maxIdade;

  const GameEvent({
    required this.id,
    required this.title,
    required this.desc,
    required this.emoji,
    required this.phases,
    required this.choices,
    this.advisor,
    this.minIdade = 0,
    this.maxIdade = 99,
  });
}

// ─────────────────────────────────────────────
//  EVENT CHOICE
// ─────────────────────────────────────────────
class EventChoice {
  final String label;
  final String desc;
  final String tag;
  final String outcome;
  final StatChange effect;
  final String? risk; // lesao_leve lesao_grave polemica expulsao

  const EventChoice({
    required this.label,
    required this.desc,
    required this.tag,
    required this.outcome,
    required this.effect,
    this.risk,
  });
}

// ─────────────────────────────────────────────
//  STAT CHANGE
// ─────────────────────────────────────────────
class StatChange {
  final int habilidade;
  final int fisico;
  final int inteligencia;
  final int felicidade;
  final int saude;
  final int fama;
  final double dinheiro;
  final int? gols;
  final int? titulos;

  const StatChange({
    this.habilidade = 0,
    this.fisico = 0,
    this.inteligencia = 0,
    this.felicidade = 0,
    this.saude = 0,
    this.fama = 0,
    this.dinheiro = 0,
    this.gols,
    this.titulos,
  });

  List<AttrDelta> toDeltas() {
    final d = <AttrDelta>[];
    if (habilidade  != 0) d.add(AttrDelta('Habilidade',   habilidade));
    if (fisico      != 0) d.add(AttrDelta('Físico',        fisico));
    if (inteligencia!= 0) d.add(AttrDelta('Inteligência', inteligencia));
    if (felicidade  != 0) d.add(AttrDelta('Felicidade',   felicidade));
    if (saude       != 0) d.add(AttrDelta('Saúde',        saude));
    if (fama        != 0) d.add(AttrDelta('⭐ Fama',       fama));
    if (dinheiro    != 0) d.add(AttrDelta('💰 ${_fmtM(dinheiro)}', dinheiro.round()));
    return d;
  }

  Player applyTo(Player p) => p.copyWith(
    habilidade:   p.habilidade   + habilidade,
    fisico:       p.fisico       + fisico,
    inteligencia: p.inteligencia + inteligencia,
    felicidade:   p.felicidade   + felicidade,
    saude:        p.saude        + saude,
    fama:         p.fama         + fama,
    dinheiro:     p.dinheiro     + dinheiro,
  );

  String _fmtM(double v) {
    if (v.abs() >= 1e6) return 'R\$${(v / 1e6).toStringAsFixed(1)}M';
    if (v.abs() >= 1e3) return 'R\$${(v / 1e3).toStringAsFixed(0)}K';
    return 'R\$${v.abs().toStringAsFixed(0)}';
  }
}

// ─────────────────────────────────────────────
//  EVENT DATABASE — 50+ eventos prontos
// ─────────────────────────────────────────────
class EventDatabase {
  static const List<GameEvent> all = [

    // ══════════════════════════════════════════
    //  INFÂNCIA (0–12)
    // ══════════════════════════════════════════

    GameEvent(
      id: 'inf_escolinha',
      emoji: '⚽',
      title: 'A Escolinha',
      desc: 'Seus pais te matricularam numa escolinha de futebol do bairro. O treinador diz que você tem talento. O que você prefere fazer?',
      phases: ['infancia'],
      advisor: 'Essa é sua primeira decisão no futebol. A escolinha dá base técnica — mas o futebol de rua desenvolve a criatividade.',
      choices: [
        EventChoice(
          label: 'Ir de corpo e alma',
          desc: 'Treinar todos os dias sem falta.',
          tag: '🏋️ +Habilidade',
          outcome: 'Você virou o craque da escolinha. O treinador liga pro pai toda semana.',
          effect: StatChange(habilidade: 6, fisico: 3, felicidade: 4),
        ),
        EventChoice(
          label: 'Metade lá, metade na rua',
          desc: 'Escolinha de manhã, pelada à tarde.',
          tag: '⚡ Equilibrado',
          outcome: 'Você desenvolveu um estilo único — técnico mas criativo. Os amigos adoram jogar com você.',
          effect: StatChange(habilidade: 4, fisico: 2, felicidade: 6),
        ),
        EventChoice(
          label: 'Preferir o videogame',
          desc: 'Futebol virtual é mais legal.',
          tag: '🎮 +Inteligência',
          outcome: 'Você passou mais tempo no videogame. Mas aprendeu a ler o jogo taticamente.',
          effect: StatChange(inteligencia: 5, felicidade: 8, habilidade: -2),
        ),
      ],
    ),

    GameEvent(
      id: 'inf_briga',
      emoji: '👊',
      title: 'Briga no Recreio',
      desc: 'Um garoto maior tirou sua bola na hora do recreio. Toda a turma está olhando. O que você faz?',
      phases: ['infancia'],
      choices: [
        EventChoice(
          label: 'Enfrentar o valentão',
          desc: 'Não vai ficar calado.',
          tag: '💪 Coragem',
          outcome: 'Você se defendeu. Levou um tombo, mas virou referência na turma. A diretora ligou pro pai.',
          effect: StatChange(felicidade: 5, fisico: 2, saude: -5),
          risk: 'briga',
        ),
        EventChoice(
          label: 'Contar pra professora',
          desc: 'Resolver pela regra.',
          tag: '🧠 +Inteligência',
          outcome: 'Você resolveu pela regra. Alguns riram, mas você evitou problema.',
          effect: StatChange(inteligencia: 4, felicidade: -3),
        ),
        EventChoice(
          label: 'Ignorar e jogar de outro lado',
          desc: 'Não vale a briga.',
          tag: '😌 Paz',
          outcome: 'Você deixou pra lá. A galera achou estranho, mas você continuou jogando.',
          effect: StatChange(felicidade: 2, inteligencia: 2),
        ),
      ],
    ),

    GameEvent(
      id: 'inf_torneio',
      emoji: '🏆',
      title: 'Primeiro Torneio',
      desc: 'Sua escolinha vai disputar o torneio de escolinhas da cidade. O treinador te colocou como titular. Você está nervoso.',
      phases: ['infancia'],
      choices: [
        EventChoice(
          label: 'Treinar igual louco essa semana',
          desc: 'Preparação máxima.',
          tag: '🔥 Dedicação',
          outcome: 'Você foi o melhor do torneio. O técnico de outro time te pediu o contato do pai.',
          effect: StatChange(habilidade: 5, fama: 50, felicidade: 10, fisico: 2),
        ),
        EventChoice(
          label: 'Ir tranquilo — é só diversão',
          desc: 'Sem pressão.',
          tag: '😊 Tranquilo',
          outcome: 'Você jogou bem e se divertiu. A equipe ficou em 3º lugar.',
          effect: StatChange(habilidade: 2, felicidade: 8, fama: 20),
        ),
        EventChoice(
          label: 'Fingir doença pra não jogar',
          desc: 'Medo de fracassar.',
          tag: '😰 Medo',
          outcome: 'Você não jogou. Se arrependeu depois quando viu os amigos comemorando.',
          effect: StatChange(felicidade: -10, inteligencia: -3),
        ),
      ],
    ),

    GameEvent(
      id: 'inf_familia',
      emoji: '👨‍👩‍👦',
      title: 'Apoio da Família',
      desc: 'Seu pai diz que futebol é coisa de vagabundo e quer que você estude mais. Sua mãe apoia seus sonhos. Uma reunião tensa.',
      phases: ['infancia'],
      choices: [
        EventChoice(
          label: 'Defender seu sonho com firmeza',
          desc: 'Mostrar que é sério.',
          tag: '💪 Determinação',
          outcome: 'Seu pai ficou em silêncio por dias. Mas quando você marcou 3 gols no sábado, ele foi ao jogo pela primeira vez.',
          effect: StatChange(inteligencia: 3, felicidade: 5, habilidade: 3),
        ),
        EventChoice(
          label: 'Tentar equilibrar os dois',
          desc: 'Futebol e escola juntos.',
          tag: '⚖️ Equilíbrio',
          outcome: 'Você virou o melhor da turma e jogou ao mesmo tempo. Difícil, mas possível.',
          effect: StatChange(inteligencia: 6, felicidade: 2, habilidade: 1),
        ),
        EventChoice(
          label: 'Largar o futebol por ora',
          desc: 'Obedecer ao pai.',
          tag: '📚 Escola',
          outcome: 'Você parou por 6 meses. Foi difícil, mas você não esqueceu o futebol.',
          effect: StatChange(inteligencia: 8, felicidade: -12, habilidade: -3),
        ),
      ],
    ),

    GameEvent(
      id: 'inf_lesao_leve',
      emoji: '🤕',
      title: 'Torção no Tornozelo',
      desc: 'Durante uma pelada você torceu o tornozelo. A dor é forte. O time precisa de você.',
      phases: ['infancia'],
      choices: [
        EventChoice(
          label: 'Continuar jogando na dor',
          desc: 'O time vem primeiro.',
          tag: '💪 Guerreiro',
          outcome: 'Você aguentou, mas a lesão piorou. Ficou 2 semanas sem jogar.',
          effect: StatChange(saude: -15, fisico: -3, felicidade: -5),
          risk: 'lesao_leve',
        ),
        EventChoice(
          label: 'Sair do jogo e tratar',
          desc: 'Saúde em primeiro lugar.',
          tag: '🏥 Inteligente',
          outcome: 'Você tratou direito. Em uma semana estava 100%.',
          effect: StatChange(saude: -5, inteligencia: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'inf_videogame',
      emoji: '🎮',
      title: 'Vício no Videogame',
      desc: 'Um amigo tem o novo FIFA. Vocês ficam jogando até de madrugada — e amanhã tem treino cedo.',
      phases: ['infancia'],
      choices: [
        EventChoice(
          label: 'Ficar até madrugada',
          desc: 'Uma noite não faz diferença.',
          tag: '🎮 Diversão',
          outcome: 'Foi incrível, mas você dormiu no treino. O treinador ficou bravo.',
          effect: StatChange(felicidade: 12, fisico: -4, habilidade: -2),
        ),
        EventChoice(
          label: 'Ir dormir cedo',
          desc: 'Disciplina desde cedo.',
          tag: '🌙 Disciplina',
          outcome: 'Você foi o mais disposto no treino do dia seguinte.',
          effect: StatChange(fisico: 3, habilidade: 2, felicidade: -4),
        ),
      ],
    ),

    // ══════════════════════════════════════════
    //  BASE (13–17)
    // ══════════════════════════════════════════

    GameEvent(
      id: 'base_teste_clube',
      emoji: '🏟️',
      title: 'Teste em Clube Grande',
      desc: 'Um clube da Série A da cidade te chamou para um teste de uma semana na base. É a oportunidade que você esperava. Mas é longe de casa.',
      phases: ['base'],
      advisor: 'Essa é a janela que todo garoto sonha. Vale o sacrifício de ir morar no alojamento? Só você sabe.',
      choices: [
        EventChoice(
          label: 'Aceitar e dar tudo',
          desc: 'Morar no alojamento e provar valor.',
          tag: '🔥 Ambição',
          outcome: 'Você passou no teste. O clube te assinou para a base Sub-15. Sua mãe chorou.',
          effect: StatChange(habilidade: 8, fama: 200, felicidade: -5, dinheiro: 500),
        ),
        EventChoice(
          label: 'Aceitar mas voltar todo fim de semana',
          desc: 'Dividir entre clube e família.',
          tag: '❤️ Família',
          outcome: 'Você passou, mas o técnico notou que você estava dividido. Contrato menor.',
          effect: StatChange(habilidade: 4, fama: 100, felicidade: 5),
        ),
        EventChoice(
          label: 'Recusar — ainda não é hora',
          desc: 'Esperar uma oportunidade melhor.',
          tag: '⏳ Paciência',
          outcome: 'Você recusou. O time da cidade ficou surpreso. Seis meses depois você evoluiu sozinho.',
          effect: StatChange(habilidade: 3, inteligencia: 4, felicidade: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'base_balada',
      emoji: '🎉',
      title: 'Balada na Véspera',
      desc: 'Seus amigos da escola te convidam pra uma festa — amanhã é a peneira mais importante do ano para a Seleção Estadual Sub-17.',
      phases: ['base'],
      advisor: 'A maioria dos talentos desperdiçados não caiu por lesão. Caiu por escolhas como essa, repetidas ao longo dos anos.',
      choices: [
        EventChoice(
          label: 'Ir na festa — YOLO',
          desc: 'Uma noite não muda nada.',
          tag: '🥂 Diversão',
          outcome: 'Você foi. A festa foi épica. Na peneira, você estava lento e cansado. Ficou de fora.',
          effect: StatChange(felicidade: 15, fisico: -8, habilidade: -5),
          risk: 'expulsao',
        ),
        EventChoice(
          label: 'Cama cedo — foco total',
          desc: 'O sonho não espera.',
          tag: '🏆 Foco',
          outcome: 'Você foi o melhor da peneira. O técnico te colocou como capitão.',
          effect: StatChange(habilidade: 6, fisico: 4, fama: 150, felicidade: -5),
        ),
        EventChoice(
          label: 'Aparecer 1h e sair',
          desc: 'Equilibrar os dois mundos.',
          tag: '⚖️ Meio-termo',
          outcome: 'Você foi por pouco tempo. A peneira foi ok — passou, mas não se destacou.',
          effect: StatChange(habilidade: 2, felicidade: 6, fisico: 1),
        ),
      ],
    ),

    GameEvent(
      id: 'base_rival',
      emoji: '⚔️',
      title: 'O Rival',
      desc: 'Um garoto da sua idade está roubando seu espaço na base. O técnico elogia ele toda semana. Você está com raiva.',
      phases: ['base'],
      choices: [
        EventChoice(
          label: 'Treinar mais que ele',
          desc: 'A resposta é dentro de campo.',
          tag: '🔥 Superação',
          outcome: 'Você dobrou o esforço. Em dois meses, o técnico não falava mais nele.',
          effect: StatChange(habilidade: 7, fisico: 5, felicidade: -3),
        ),
        EventChoice(
          label: 'Fazer amizade com ele',
          desc: 'Rivais podem virar parceiros.',
          tag: '🤝 Inteligente',
          outcome: 'Vocês viraram melhores amigos e a dupla mais temida da base.',
          effect: StatChange(inteligencia: 5, habilidade: 4, felicidade: 8),
        ),
        EventChoice(
          label: 'Reclamar pro técnico',
          desc: 'Pedir pra ser escalado.',
          tag: '😤 Impulsivo',
          outcome: 'O técnico ficou irritado. "Prove dentro de campo", ele disse.',
          effect: StatChange(felicidade: -8, inteligencia: -3),
        ),
      ],
    ),

    GameEvent(
      id: 'base_escola',
      emoji: '📚',
      title: 'Escola ou Futebol?',
      desc: 'Seus pais querem que você se dedique mais à escola. Você tem um teste importante de matemática e um treino tático no mesmo dia.',
      phases: ['base'],
      choices: [
        EventChoice(
          label: 'Faltar ao treino para estudar',
          desc: 'Educação é importante.',
          tag: '📖 Escola',
          outcome: 'Você tirou 10. O técnico ficou chateado, mas entendeu.',
          effect: StatChange(inteligencia: 7, habilidade: -3, felicidade: 2),
        ),
        EventChoice(
          label: 'Ir ao treino e fazer prova sem estudar',
          desc: 'Futebol primeiro.',
          tag: '⚽ Futebol',
          outcome: 'Você treinou bem, mas tirou 4 na prova. Seus pais ficaram furiosos.',
          effect: StatChange(habilidade: 5, inteligencia: -5, felicidade: -8),
        ),
        EventChoice(
          label: 'Estudar de madrugada e ir aos dois',
          desc: 'Dar conta de tudo.',
          tag: '⚡ Intenso',
          outcome: 'Você tirou 7 e treinou bem. Mas dormiu no ônibus de volta.',
          effect: StatChange(habilidade: 3, inteligencia: 4, fisico: -3),
        ),
      ],
    ),

    GameEvent(
      id: 'base_proposta_menor',
      emoji: '📋',
      title: 'Primeiro Contrato',
      desc: 'Um clube da Série C te oferece seu primeiro contrato profissional. Salário de R\$1.500/mês. Você tem 16 anos.',
      phases: ['base'],
      advisor: 'Primeiro contrato na vida é importante — mas cláusula abusiva pode te amarrar por anos. Leia tudo.',
      choices: [
        EventChoice(
          label: 'Assinar na hora',
          desc: 'Primeiro contrato da vida!',
          tag: '✍️ Assinar',
          outcome: 'Você assinou. Depois descobriu que a cláusula de saída era absurda. Aprendizado.',
          effect: StatChange(fama: 300, dinheiro: 3000, inteligencia: -3, felicidade: 10),
        ),
        EventChoice(
          label: 'Pedir pra um advogado ler antes',
          desc: 'Cuidado com contratos.',
          tag: '🧠 Cuidadoso',
          outcome: 'O advogado encontrou 3 cláusulas abusivas. Você renegociou e saiu ganhando.',
          effect: StatChange(inteligencia: 6, fama: 200, dinheiro: 4000),
        ),
        EventChoice(
          label: 'Recusar — esperar algo melhor',
          desc: 'Você merece mais.',
          tag: '🎯 Ambicioso',
          outcome: 'Você esperou. 3 meses depois veio uma proposta melhor de um clube da Série B.',
          effect: StatChange(inteligencia: 4, fama: 50, felicidade: -3),
        ),
      ],
    ),

    GameEvent(
      id: 'base_convocacao_selecao',
      emoji: '🇧🇷',
      title: 'Convocação Sub-17',
      desc: 'Você foi convocado para a Seleção Estadual Sub-17! Mas o período coincide com a final do campeonato do seu clube.',
      phases: ['base'],
      choices: [
        EventChoice(
          label: 'Ir para a seleção',
          desc: 'Seleção sempre vem primeiro.',
          tag: '🇧🇷 Seleção',
          outcome: 'Você jogou pela seleção. Marcou um gol e foi eleito o melhor jogador do torneio.',
          effect: StatChange(fama: 500, habilidade: 5, dinheiro: 2000),
        ),
        EventChoice(
          label: 'Ficar no clube — final é final',
          desc: 'Lealdade ao clube.',
          tag: '❤️ Lealdade',
          outcome: 'Você ficou. O clube ganhou a final — você levantou a taça. A seleção te convocou de novo depois.',
          effect: StatChange(fama: 300, felicidade: 15, habilidade: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'base_lesao_grave',
      emoji: '🏥',
      title: 'Lesão Grave',
      desc: 'Numa dividida, você rompeu o ligamento do joelho. O médico diz: 6 meses fora. Sua carreira está em risco?',
      phases: ['base'],
      advisor: 'Lesão de ligamento exige paciência total. Jogadores que voltam antes do prazo frequentemente se lesionam de novo.',
      choices: [
        EventChoice(
          label: 'Fazer a cirurgia e recuperar direito',
          desc: 'Fazer tudo certo, sem pressa.',
          tag: '🏥 Correto',
          outcome: 'Você voltou 7 meses depois. Mais forte fisicamente e com mais foco mental.',
          effect: StatChange(fisico: 5, inteligencia: 5, saude: -30, felicidade: -10),
          risk: 'lesao_grave',
        ),
        EventChoice(
          label: 'Tentar voltar antes do prazo',
          desc: 'Sem aguentar ficar parado.',
          tag: '⚠️ Risco',
          outcome: 'Você voltou cedo demais e re-lesionou. Ficou 11 meses no total.',
          effect: StatChange(fisico: -8, saude: -45, felicidade: -20, habilidade: -3),
          risk: 'lesao_grave',
        ),
      ],
    ),

    GameEvent(
      id: 'base_drogas',
      emoji: '🚨',
      title: 'Pressão dos Amigos',
      desc: 'Num rolê depois do jogo, amigos oferecem substâncias. "Só uma vez não faz mal", dizem eles.',
      phases: ['base'],
      choices: [
        EventChoice(
          label: 'Recusar com firmeza',
          desc: 'Sonho maior que qualquer coisa.',
          tag: '🚫 Não',
          outcome: 'Você recusou. Alguns riram. Mas você dormiu tranquilo. Seu corpo é seu instrumento.',
          effect: StatChange(inteligencia: 5, felicidade: -3, fisico: 2),
        ),
        EventChoice(
          label: 'Tentar uma vez',
          desc: 'Todo mundo faz...',
          tag: '❌ Erro',
          outcome: 'Foi um erro. O clube soube. Você foi suspenso por 30 dias.',
          effect: StatChange(fisico: -10, fama: -200, felicidade: -15, saude: -8),
          risk: 'polemica',
        ),
        EventChoice(
          label: 'Sair do rolê',
          desc: 'Ambiente errado.',
          tag: '🚶 Sair',
          outcome: 'Você foi embora. Perdeu esses amigos, mas fez os certos.',
          effect: StatChange(inteligencia: 4, felicidade: 2),
        ),
      ],
    ),

    GameEvent(
      id: 'base_namorada',
      emoji: '💘',
      title: 'Primeiro Amor',
      desc: 'Você está apaixonado. Ela é linda. Mas as horas de namoro estão comendo o tempo de treino.',
      phases: ['base'],
      choices: [
        EventChoice(
          label: 'Priorizar o relacionamento',
          desc: 'Amor também importa.',
          tag: '💕 Amor',
          outcome: 'Relacionamento ótimo, mas você perdeu ritmo no treino.',
          effect: StatChange(felicidade: 15, habilidade: -4, fisico: -2),
        ),
        EventChoice(
          label: 'Colocar o futebol primeiro',
          desc: 'É sério ou não é sério?',
          tag: '⚽ Foco',
          outcome: 'Ela entendeu ou não. Mas você evoluiu muito naquele período.',
          effect: StatChange(habilidade: 6, fisico: 4, felicidade: -8),
        ),
        EventChoice(
          label: 'Encontrar o equilíbrio',
          desc: 'Treino de manhã, namoro à tarde.',
          tag: '⚖️ Equilíbrio',
          outcome: 'Você conseguiu as duas coisas — com esforço.',
          effect: StatChange(felicidade: 8, habilidade: 2, inteligencia: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'base_agente',
      emoji: '💼',
      title: 'Agente Misterioso',
      desc: 'Um homem de terno te abordou depois do jogo. Diz ser empresário de jogadores e que pode te levar para a Europa. Cobra 20% de tudo.',
      phases: ['base'],
      advisor: 'Empresários desonestos arruinaram carreiras promissoras. Pesquise antes de assinar qualquer coisa.',
      choices: [
        EventChoice(
          label: 'Assinar com ele na hora',
          desc: 'Europa soa incrível!',
          tag: '✍️ Ansioso',
          outcome: 'Você assinou. Depois descobriu que ele recebia por clube e não tinha as conexões que prometia.',
          effect: StatChange(fama: 100, inteligencia: -5, dinheiro: -2000),
        ),
        EventChoice(
          label: 'Pedir referências e pesquisar',
          desc: 'Cuidado com promessas.',
          tag: '🧠 Esperto',
          outcome: 'Você pesquisou. O cara tinha reclamações. Recusou e encontrou um empresário sério depois.',
          effect: StatChange(inteligencia: 7, fama: 50),
        ),
        EventChoice(
          label: 'Rejeitar — sem empresário por ora',
          desc: 'Prefere gerenciar a própria carreira.',
          tag: '🚫 Recusar',
          outcome: 'Você seguiu sozinho por mais um ano. Aprendeu muito sobre negociação.',
          effect: StatChange(inteligencia: 5, dinheiro: 1000),
        ),
      ],
    ),

    // ══════════════════════════════════════════
    //  PROFISSIONAL (18–29)
    // ══════════════════════════════════════════

    GameEvent(
      id: 'pro_estreia',
      emoji: '🌟',
      title: 'Estreia como Profissional',
      desc: 'O técnico te deu 20 minutos no segundo tempo. Placar empatado. A torcida está ansiosa. Você vai fazer história — ou se perder?',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Jogar com intensidade total',
          desc: 'Dar tudo que tem.',
          tag: '🔥 All-in',
          outcome: 'Você marcou nos acréscimos. O estádio explodiu. Seu nome nas manchetes.',
          effect: StatChange(habilidade: 8, fama: 800, felicidade: 15, gols: 1),
        ),
        EventChoice(
          label: 'Jogar com inteligência',
          desc: 'Não errar, construir confiança.',
          tag: '🧠 Sábio',
          outcome: 'Você não correu riscos, mas foi sólido. O técnico te elogiou na coletiva.',
          effect: StatChange(inteligencia: 5, habilidade: 4, fama: 400),
        ),
        EventChoice(
          label: 'Entrar nervoso e travar',
          desc: 'Pressão demais.',
          tag: '😰 Nervoso',
          outcome: 'Você errou passes simples. O técnico te tirou antes do fim. Aprendizado doloroso.',
          effect: StatChange(habilidade: -3, felicidade: -10, inteligencia: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_vida_noturna',
      emoji: '🥂',
      title: 'A Vida de Jogador',
      desc: 'Fama e dinheiro chegaram. Festas VIP, modelos, redes sociais. Todo dia tem convite. Difícil manter o foco.',
      phases: ['profissional'],
      advisor: 'A maioria dos talentos desperdiçados não parou por lesão. Parou porque repetiu esse momento centenas de vezes.',
      choices: [
        EventChoice(
          label: 'Curtir ao máximo',
          desc: 'Você trabalhou por isso.',
          tag: '🥂 Vida boa',
          outcome: 'Fotos bonitas. Forma caindo. Técnico chamou na sala.',
          effect: StatChange(felicidade: 20, fisico: -10, habilidade: -5, fama: 200),
          risk: 'lesao_leve',
        ),
        EventChoice(
          label: 'Manter disciplina total',
          desc: 'Cama às 22h. Alimentação limpa.',
          tag: '🏋️ Máquina',
          outcome: 'Enquanto outros saíam, você evoluiu. Ficou 12% mais rápido na temporada.',
          effect: StatChange(fisico: 8, habilidade: 6, felicidade: -5),
        ),
        EventChoice(
          label: 'Sair com moderação',
          desc: 'Uma vez por mês. Equilíbrio.',
          tag: '⚖️ Equilíbrio',
          outcome: 'Você encontrou seu ritmo. Essa maturidade te deu longevidade.',
          effect: StatChange(felicidade: 10, fisico: 3, habilidade: 2),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_proposta_exterior',
      emoji: '✈️',
      title: 'Proposta do Exterior',
      desc: 'Um clube europeu quer você. Mas seu clube pediu multa absurda. Seu empresário diz para forçar a saída — vai criar polêmica.',
      phases: ['profissional'],
      advisor: 'Europa = mais dinheiro, melhor futebol, mais exposição. Mas polêmica pode te marcar para sempre.',
      choices: [
        EventChoice(
          label: 'Forçar a saída',
          desc: 'É a minha janela.',
          tag: '✈️ Europa',
          outcome: 'A imprensa foi pesada. Mas você aterrissou em Portugal e nunca mais olhou para trás.',
          effect: StatChange(fama: 2000, dinheiro: 500000, habilidade: 6, felicidade: 3),
          risk: 'polemica',
        ),
        EventChoice(
          label: 'Ficar e ser ídolo aqui',
          desc: 'Lenda local vale mais.',
          tag: '❤️ Raízes',
          outcome: 'O estádio canta seu nome. Tem um preço que o dinheiro não paga.',
          effect: StatChange(fama: 1000, felicidade: 15, habilidade: 3),
        ),
        EventChoice(
          label: 'Esperar a janela de inverno',
          desc: 'Paciência estratégica.',
          tag: '⏳ Paciência',
          outcome: 'Você esperou. Na próxima janela vieram três propostas. Você escolheu melhor.',
          effect: StatChange(dinheiro: 150000, inteligencia: 4, fama: 500),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_lesao_joelho',
      emoji: '🏥',
      title: 'Lesão na Final',
      desc: 'Na véspera da maior final da sua carreira, você sente algo no joelho no último treino.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Jogar na dor — é a final',
          desc: 'O time precisa de você.',
          tag: '💪 Guerreiro',
          outcome: 'Você jogou. Marcou. Saiu com muletas. Meses de recuperação.',
          effect: StatChange(fama: 600, saude: -35, fisico: -10, felicidade: 5),
          risk: 'lesao_grave',
        ),
        EventChoice(
          label: 'Preservar o corpo',
          desc: 'Saúde primeiro.',
          tag: '🏥 Consciência',
          outcome: 'O time perdeu. Doeu. Mas você voltou 100% na próxima temporada.',
          effect: StatChange(saude: 10, fisico: 5, felicidade: -10, inteligencia: 5),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_escandalo_midia',
      emoji: '📰',
      title: 'Escândalo na Mídia',
      desc: 'Um repórter publicou uma foto sua em lugar errado na hora errada. É mentira, mas a internet explodiu.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Responder nas redes com raiva',
          desc: 'Não vai ficar quieto.',
          tag: '🔥 Impulsivo',
          outcome: 'Suas respostas viralizaram. A polêmica ficou ainda maior. O clube pediu que parasse.',
          effect: StatChange(fama: 300, felicidade: -15, inteligencia: -4),
          risk: 'polemica',
        ),
        EventChoice(
          label: 'Silêncio e foco no campo',
          desc: 'A resposta é dentro de campo.',
          tag: '🧘 Maturidade',
          outcome: 'A polêmica morreu em uma semana. Você marcou dois gols no domingo.',
          effect: StatChange(habilidade: 3, inteligencia: 5, fama: 100),
        ),
        EventChoice(
          label: 'Nota oficial pelo clube',
          desc: 'Comunicação profissional.',
          tag: '📋 Profissional',
          outcome: 'Nota limpa seu nome. Você foi elogiado pela postura.',
          effect: StatChange(fama: 200, inteligencia: 4),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_patrocinio',
      emoji: '💼',
      title: 'Proposta de Patrocínio',
      desc: 'Uma empresa de apostas quer pagar R\$500K para usar seu rosto. É dinheiro fácil, mas o produto é polêmico.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Aceitar o patrocínio',
          desc: 'Dinheiro é dinheiro.',
          tag: '💰 Dinheiro',
          outcome: 'Grana entrou. Mas grupos de apoio cobraram sua posição. Imagem arranhada.',
          effect: StatChange(dinheiro: 500000, fama: -300, felicidade: -5),
          risk: 'polemica',
        ),
        EventChoice(
          label: 'Recusar — imagem vale mais',
          desc: 'Integridade primeiro.',
          tag: '🌟 Imagem',
          outcome: 'Você recusou publicamente. Uma marca esportiva top te contactou na semana seguinte.',
          effect: StatChange(fama: 400, inteligencia: 4, dinheiro: 100000),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_transferencia_grande',
      emoji: '💰',
      title: 'Transferência Milionária',
      desc: 'O maior clube do Brasil quer você. A multa rescisória é alta, mas eles vão pagar. Decisão de carreira.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Aceitar — sonho de menino',
          desc: 'É o clube do coração.',
          tag: '🏆 Sonho',
          outcome: 'Você fechou. A recepção foi épica. 60 mil torcedores na apresentação.',
          effect: StatChange(fama: 3000, dinheiro: 2000000, habilidade: 5, felicidade: 20),
        ),
        EventChoice(
          label: 'Pedir mais salário antes',
          desc: 'Negociar o que você vale.',
          tag: '💼 Negociação',
          outcome: 'Demorou 2 semanas, mas você saiu ganhando 40% a mais.',
          effect: StatChange(dinheiro: 3000000, inteligencia: 5, fama: 2000),
        ),
        EventChoice(
          label: 'Ficar no clube atual',
          desc: 'Lealdade também tem valor.',
          tag: '❤️ Lealdade',
          outcome: 'Você ficou. A torcida te amou ainda mais. Viraste lenda aqui.',
          effect: StatChange(fama: 1500, felicidade: 12, habilidade: 2),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_briga_vestiario',
      emoji: '👊',
      title: 'Briga no Vestiário',
      desc: 'Após uma derrota, o capitão te culpou na frente de todos. Você está furioso. A imprensa ficou sabendo.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Partir pra cima',
          desc: 'Não engole desaforo.',
          tag: '💥 Confronto',
          outcome: 'Briga no vestiário. Clube multou os dois. Imprensa adorou.',
          effect: StatChange(felicidade: -8, fama: -200, inteligencia: -4),
          risk: 'expulsao',
        ),
        EventChoice(
          label: 'Conversar no privado',
          desc: 'Resolver internamente.',
          tag: '🤝 Maduro',
          outcome: 'Você chamou ele no corredor. Saíram mais próximos do que antes.',
          effect: StatChange(inteligencia: 6, felicidade: 3, fama: 100),
        ),
        EventChoice(
          label: 'Deixar o campo responder',
          desc: 'No próximo jogo, mostrar quem é.',
          tag: '⚽ Campo',
          outcome: 'Você marcou hat-trick no jogo seguinte. Ninguém mais falou nada.',
          effect: StatChange(habilidade: 5, fama: 500, gols: 3, felicidade: 10),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_familia',
      emoji: '👨‍👩‍👦',
      title: 'Responsabilidade Familiar',
      desc: 'Sua família está passando aperto. Mãe perdeu o emprego. Você tem dinheiro — mas será que vai resolver de vez?',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Comprar casa e garantir tudo',
          desc: 'Família acima de tudo.',
          tag: '🏠 Família',
          outcome: 'Você comprou uma casa pra sua mãe. A paz de saber que estão seguros vale mais que qualquer troféu.',
          effect: StatChange(felicidade: 20, dinheiro: -200000, fama: 300),
        ),
        EventChoice(
          label: 'Ajudar mensalmente',
          desc: 'Apoio contínuo.',
          tag: '💝 Apoio',
          outcome: 'Você estruturou um apoio mensal. Sua mãe chora de gratidão.',
          effect: StatChange(felicidade: 15, dinheiro: -3000),
        ),
        EventChoice(
          label: 'Ensinar a se virar',
          desc: 'Dependência não ajuda ninguém.',
          tag: '🎓 Independência',
          outcome: 'Você ajudou sua mãe a encontrar outro emprego e fez cursos. Sustentável.',
          effect: StatChange(inteligencia: 5, felicidade: 8, dinheiro: -5000),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_casamento',
      emoji: '💍',
      title: 'Pedido de Casamento',
      desc: 'Você está com a mesma pessoa há 3 anos. Ela quer estabilidade. Você tem 24 anos. Vai em frente?',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Pedir em casamento',
          desc: 'Ela é a pessoa certa.',
          tag: '💍 Casar',
          outcome: 'O pedido viralizou no Instagram. Ela disse sim. Estabilidade emocional melhorou seu jogo.',
          effect: StatChange(felicidade: 20, inteligencia: 3, fama: 200),
        ),
        EventChoice(
          label: 'Ainda não é hora',
          desc: 'Focar na carreira primeiro.',
          tag: '⏳ Esperar',
          outcome: 'Ela ficou chateada. Vocês continuaram, mas com tensão.',
          effect: StatChange(felicidade: -8, habilidade: 3),
        ),
        EventChoice(
          label: 'Terminar o relacionamento',
          desc: 'Comprometimentos não combinam com o momento.',
          tag: '💔 Terminar',
          outcome: 'Você terminou. Doeu muito. Mas você se sentiu mais livre.',
          effect: StatChange(felicidade: -15, habilidade: 5, fisico: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_aposentadoria_cedo',
      emoji: '🤔',
      title: 'Pensar em Parar Cedo',
      desc: 'Você tem 28 anos, dinheiro guardado e cansado das pressões. Um amigo montou uma empresa e te convida pra sair do futebol.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Largar tudo e empreender',
          desc: 'Vida depois do futebol.',
          tag: '🏢 Empreender',
          outcome: 'Você saiu. A empresa foi bem. Mas às vezes assiste aos jogos com saudade.',
          effect: StatChange(inteligencia: 10, dinheiro: 500000, fama: -500, felicidade: 5),
        ),
        EventChoice(
          label: 'Jogar até não aguentar mais',
          desc: 'Enquanto houver vontade.',
          tag: '⚽ Jogar',
          outcome: 'Você continuou. Teve mais 7 anos de carreira épicos.',
          effect: StatChange(habilidade: 5, felicidade: 10, fama: 1000),
        ),
        EventChoice(
          label: 'Investir enquanto joga',
          desc: 'Planejar o futuro sem parar.',
          tag: '💰 Estratégico',
          outcome: 'Você montou negócios aos poucos. Quando parou de jogar, já tinha estrutura.',
          effect: StatChange(inteligencia: 7, dinheiro: 200000, felicidade: 8),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_copa',
      emoji: '🌍',
      title: 'Copa do Mundo',
      desc: 'Você foi convocado para a Copa do Mundo! Mas uma lesão muscular te deixa a 70% da forma. Jogar ou preservar?',
      phases: ['profissional'],
      advisor: 'Copa do Mundo é uma vez na vida. Mas jogar lesionado pode custar anos da sua carreira.',
      choices: [
        EventChoice(
          label: 'Jogar lesionado — é a Copa',
          desc: 'Uma vez na vida.',
          tag: '🌍 Copa',
          outcome: 'Você jogou com dor. Marcou um gol histórico. A lesão piorou depois.',
          effect: StatChange(fama: 5000, saude: -25, fisico: -8, habilidade: 5, gols: 1),
          risk: 'lesao_leve',
        ),
        EventChoice(
          label: 'Comunicar a lesão e descansar',
          desc: 'Próxima Copa com saúde total.',
          tag: '🏥 Sensato',
          outcome: 'Você cortou a Copa. O país ficou chateado. Mas na próxima Copa você foi o melhor.',
          effect: StatChange(saude: 15, fisico: 8, fama: -300),
        ),
      ],
    ),

    GameEvent(
      id: 'pro_bola_ouro',
      emoji: '🏅',
      title: 'Corrida ao Balão de Ouro',
      desc: 'Você está entre os finalistas do Balão de Ouro. Mas rivais estão fazendo campanha na mídia.',
      phases: ['profissional'],
      choices: [
        EventChoice(
          label: 'Fazer campanha ativa',
          desc: 'Entrar no jogo da mídia.',
          tag: '📺 Marketing',
          outcome: 'Você ganhou o Balão. Mas pagou o preço — polêmicas e inimizades.',
          effect: StatChange(fama: 8000, dinheiro: 300000, inteligencia: -2),
          risk: 'polemica',
        ),
        EventChoice(
          label: 'Deixar o futebol falar',
          desc: 'Dentro de campo é o que importa.',
          tag: '⚽ Pureza',
          outcome: 'Você perdeu o Balão por pouco. Mas ganhou o respeito de todo mundo.',
          effect: StatChange(habilidade: 5, inteligencia: 6, fama: 2000),
        ),
      ],
    ),

    // ══════════════════════════════════════════
    //  VETERANO (30–35)
    // ══════════════════════════════════════════

    GameEvent(
      id: 'vet_renovar',
      emoji: '📋',
      title: 'Renovar ou Sair?',
      desc: 'Você tem 32 anos. O clube quer renovar com queda de 30% no salário. Um clube menor paga mais.',
      phases: ['veterano'],
      choices: [
        EventChoice(
          label: 'Renovar — ser lenda aqui',
          desc: 'Legado acima do salário.',
          tag: '❤️ Legado',
          outcome: 'A torcida fez uma faixa com seu nome. Decisão que vai ser lembrada para sempre.',
          effect: StatChange(fama: 2000, felicidade: 15),
        ),
        EventChoice(
          label: 'Ir pra clube menor pelo dinheiro',
          desc: 'Família precisa de segurança.',
          tag: '💰 Segurança',
          outcome: 'Você foi pelo dinheiro. Jogou bem. Família ficou segura. Sem arrependimento.',
          effect: StatChange(dinheiro: 800000, felicidade: -5),
        ),
        EventChoice(
          label: 'Anunciar aposentadoria',
          desc: 'Sair pelo alto.',
          tag: '🏆 Glória',
          outcome: 'O estádio lotou para sua última partida. Despedida perfeita.',
          effect: StatChange(fama: 3000, felicidade: 20, dinheiro: 100000),
        ),
      ],
    ),

    GameEvent(
      id: 'vet_lesao_muscular',
      emoji: '🤕',
      title: 'Lesões Constantes',
      desc: 'O corpo não mente mais. Três lesões musculares em 6 meses. O médico pede que você considere parar.',
      phases: ['veterano'],
      choices: [
        EventChoice(
          label: 'Continuar na raça',
          desc: 'Enquanto houver fôlego.',
          tag: '💪 Persistência',
          outcome: 'Você jogou mais 2 anos, com dificuldade. Mas realizou.',
          effect: StatChange(saude: -20, fisico: -10, felicidade: 5, fama: 500),
        ),
        EventChoice(
          label: 'Parar e cuidar da saúde',
          desc: 'O corpo agradece.',
          tag: '🏥 Sabedoria',
          outcome: 'Você parou. Virou comentarista. A saúde melhorou muito.',
          effect: StatChange(saude: 20, felicidade: 10, inteligencia: 8),
        ),
      ],
    ),

    GameEvent(
      id: 'vet_treinador',
      emoji: '📋',
      title: 'Virar Técnico?',
      desc: 'Um clube menor te oferece cargo de treinador. Você nunca pensou nisso — mas pode ser o início de uma nova jornada.',
      phases: ['veterano'],
      choices: [
        EventChoice(
          label: 'Aceitar o desafio',
          desc: 'Nova fase da vida.',
          tag: '🎓 Técnico',
          outcome: 'Você começou como treinador. Duro no início. Mas você tem muito a ensinar.',
          effect: StatChange(inteligencia: 10, felicidade: 8, fama: 500),
        ),
        EventChoice(
          label: 'Recusar — jogar até o fim',
          desc: 'Só saio jogando.',
          tag: '⚽ Jogador',
          outcome: 'Você recusou. Encontrou um clube menor pra jogar mais um ano.',
          effect: StatChange(habilidade: 2, felicidade: 6),
        ),
        EventChoice(
          label: 'Pedir tempo para pensar',
          desc: 'Não tomar decisões no calor.',
          tag: '🤔 Refletir',
          outcome: 'Você pensou por um mês. Aceitou com mais clareza e confiança.',
          effect: StatChange(inteligencia: 6, felicidade: 10),
        ),
      ],
    ),

    GameEvent(
      id: 'vet_legado',
      emoji: '🏆',
      title: 'Jogo Beneficente',
      desc: 'Você organiza um jogo beneficente para crianças carentes. A imprensa vai cobrir. É mais do que futebol.',
      phases: ['veterano'],
      choices: [
        EventChoice(
          label: 'Organizar com tudo',
          desc: 'Trazer grandes nomes.',
          tag: '❤️ Legado',
          outcome: 'O jogo lotou. Arrecadou R\$200K. Sua imagem ficou associada à bondade.',
          effect: StatChange(fama: 2000, felicidade: 20, dinheiro: -50000),
        ),
        EventChoice(
          label: 'Participar como jogador só',
          desc: 'Aparecer sem organizar.',
          tag: '⚽ Participar',
          outcome: 'Você jogou. A imprensa ficou feliz. Impacto menor, mas positivo.',
          effect: StatChange(fama: 500, felicidade: 10),
        ),
      ],
    ),

    // ══════════════════════════════════════════
    //  EVENTOS ALEATÓRIOS (qualquer fase)
    // ══════════════════════════════════════════

    GameEvent(
      id: 'rand_chuva',
      emoji: '🌧️',
      title: 'Jogo na Chuva',
      desc: 'Jogo importante com chuva forte. Gramado escorregadio. Você torceu o tornozelo levemente. Continua?',
      phases: ['base', 'profissional', 'veterano'],
      choices: [
        EventChoice(
          label: 'Continuar jogando',
          desc: 'Dor é temporária.',
          tag: '💪 Guerreiro',
          outcome: 'Você terminou o jogo. O tornozelo ficou inchado por 3 dias.',
          effect: StatChange(saude: -10, fisico: -3, fama: 100),
        ),
        EventChoice(
          label: 'Pedir substituição',
          desc: 'Não vale forçar.',
          tag: '🏥 Cuidado',
          outcome: 'Você saiu. O técnico ficou chateado mas o tornozelo ficou bem.',
          effect: StatChange(saude: 5, felicidade: -4),
        ),
      ],
    ),

    GameEvent(
      id: 'rand_fã_obsessivo',
      emoji: '😰',
      title: 'Fã Perturbador',
      desc: 'Um fã começou a te seguir em todo lugar. Apareceu no hotel da concentração. A situação ficou assustadora.',
      phases: ['profissional', 'veterano'],
      choices: [
        EventChoice(
          label: 'Acionar a segurança do clube',
          desc: 'Colocar um fim nisso.',
          tag: '🔒 Segurança',
          outcome: 'O clube resolveu. Você ficou mais protegido.',
          effect: StatChange(felicidade: -5, inteligencia: 3),
        ),
        EventChoice(
          label: 'Tentar resolver pessoalmente',
          desc: 'Talvez seja só um fã ansioso.',
          tag: '🤝 Humano',
          outcome: 'Você conversou. A situação melhorou, mas ficou monitorado.',
          effect: StatChange(fama: 100, felicidade: -3),
        ),
      ],
    ),

    GameEvent(
      id: 'rand_investimento',
      emoji: '📈',
      title: 'Oportunidade de Investimento',
      desc: 'Um amigo tem uma "oportunidade incrível" de investimento. Retorno de 80% em 3 meses. Soa bom demais.',
      phases: ['profissional', 'veterano'],
      advisor: 'Retorno garantido de 80%? Isso é pirâmide. Nenhum investimento legítimo promete isso.',
      choices: [
        EventChoice(
          label: 'Investir R\$100K',
          desc: 'Confiar no amigo.',
          tag: '💸 Arriscar',
          outcome: 'Era golpe. Você perdeu tudo que investiu.',
          effect: StatChange(dinheiro: -100000, felicidade: -20, inteligencia: 5),
        ),
        EventChoice(
          label: 'Recusar e pesquisar antes',
          desc: 'Parece bom demais.',
          tag: '🧠 Esperto',
          outcome: 'Você pesquisou. Era pirâmide. Você salvou seu dinheiro.',
          effect: StatChange(inteligencia: 7, dinheiro: 10000),
        ),
        EventChoice(
          label: 'Contratar um gestor financeiro',
          desc: 'Profissional cuida melhor.',
          tag: '💼 Profissional',
          outcome: 'Você investiu com segurança. Rentabilidade menor mas real.',
          effect: StatChange(dinheiro: 50000, inteligencia: 5, felicidade: 3),
        ),
      ],
    ),

    GameEvent(
      id: 'rand_midia_viral',
      emoji: '📱',
      title: 'Vídeo Viral',
      desc: 'Um vídeo seu comemorando um gol viralizou no mundo todo. Você está nos trends. O que aproveitar?',
      phases: ['base', 'profissional', 'veterano'],
      choices: [
        EventChoice(
          label: 'Fazer conteúdo nas redes',
          desc: 'Capitalizar o momento.',
          tag: '📱 Creator',
          outcome: 'Você ganhou 2M de seguidores em uma semana. Patrocinadores apareceram.',
          effect: StatChange(fama: 2000, dinheiro: 80000, habilidade: -2),
        ),
        EventChoice(
          label: 'Ignorar e focar no jogo',
          desc: 'Fama não é prioridade.',
          tag: '⚽ Foco',
          outcome: 'A fama passou rápido. Mas sua concentração no futebol aumentou.',
          effect: StatChange(habilidade: 5, fama: 500),
        ),
      ],
    ),

    GameEvent(
      id: 'rand_doacao',
      emoji: '❤️',
      title: 'Causa Social',
      desc: 'Uma ONG de crianças carentes te pede para visitar. Vai tomar 1 dia inteiro da sua semana.',
      phases: ['profissional', 'veterano'],
      choices: [
        EventChoice(
          label: 'Ir e passar o dia inteiro',
          desc: 'Fazer diferença de verdade.',
          tag: '❤️ Coração',
          outcome: 'As crianças choraram de alegria. A imprensa cobriu. Sua imagem ficou associada ao bem.',
          effect: StatChange(fama: 800, felicidade: 15, inteligencia: 3),
        ),
        EventChoice(
          label: 'Mandar uma doação em dinheiro',
          desc: 'Ajudar da forma que pode.',
          tag: '💰 Doação',
          outcome: 'A doação ajudou muito. Impacto real, mesmo sem aparecer.',
          effect: StatChange(felicidade: 8, dinheiro: -20000, fama: 200),
        ),
        EventChoice(
          label: 'Recusar — agenda apertada',
          desc: 'Sem tempo no momento.',
          tag: '⏰ Sem tempo',
          outcome: 'Você recusou. A imprensa ficou de olho nisso depois.',
          effect: StatChange(fama: -100),
        ),
      ],
    ),

    GameEvent(
      id: 'rand_acidente',
      emoji: '🚗',
      title: 'Acidente de Carro',
      desc: 'Você bateu levemente o carro depois de uma noite longa. Sem feridos, mas a imprensa ficou sabendo.',
      phases: ['profissional', 'veterano'],
      choices: [
        EventChoice(
          label: 'Assumir a responsabilidade publicamente',
          desc: 'Transparência acima de tudo.',
          tag: '📢 Honesto',
          outcome: 'Você se pronunciou. A imprensa respeitou a honestidade.',
          effect: StatChange(inteligencia: 5, fama: -100, felicidade: -5),
        ),
        EventChoice(
          label: 'Clube solta nota e encerra',
          desc: 'Equipe de comunicação resolve.',
          tag: '📋 Assessoria',
          outcome: 'A nota foi bem redigida. Assunto encerrado em 2 dias.',
          effect: StatChange(inteligencia: 3, fama: -50),
        ),
        EventChoice(
          label: 'Ficar em silêncio',
          desc: 'Não alimentar o assunto.',
          tag: '🔇 Silêncio',
          outcome: 'A imprensa especulou mais. Demorou uma semana para passar.',
          effect: StatChange(fama: -200, felicidade: -8),
          risk: 'polemica',
        ),
      ],
    ),

    GameEvent(
      id: 'rand_saudade',
      emoji: '🏠',
      title: 'Saudade de Casa',
      desc: 'Jogando longe, você sente falta da família. Sua mãe está doente. Você considera voltar.',
      phases: ['profissional', 'veterano'],
      choices: [
        EventChoice(
          label: 'Voltar para ficar perto da família',
          desc: 'Família acima de tudo.',
          tag: '🏠 Família',
          outcome: 'Você voltou. Salário menor, mas paz de espírito imensurável.',
          effect: StatChange(felicidade: 20, dinheiro: -100000, saude: 5),
        ),
        EventChoice(
          label: 'Trazer a família para morar perto',
          desc: 'Levar a família junto.',
          tag: '✈️ Família junto',
          outcome: 'Eles vieram. Adaptação difícil mas valeu.',
          effect: StatChange(felicidade: 15, dinheiro: -30000),
        ),
        EventChoice(
          label: 'Continuar e visitar nos períodos livres',
          desc: 'Conciliar carreira e família.',
          tag: '✈️ Visitas',
          outcome: 'Você visitou quando pôde. Sua mãe melhorou. Carreira seguiu.',
          effect: StatChange(felicidade: 5, dinheiro: -10000, habilidade: 3),
        ),
      ],
    ),
  ];
}
