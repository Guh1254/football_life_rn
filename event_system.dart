// lib/services/event_system.dart
import 'dart:math';
import '../models/player.dart';
import '../models/game_event.dart';

class EventSystem {
  static final _rng = Random();

  /// Pick a relevant event for the current player state.
  /// Returns null if no eligible event is found.
  static GameEvent? pickEvent(Player p) {
    final fase = p.fase;

    // Map phase to event phases list
    final phaseMappings = {
      'infancia': ['infancia'],
      'base': ['base'],
      'profissional': ['profissional'],
      'veterano': ['veterano'],
      'aposentado': ['veterano'],
    };
    final validPhases = phaseMappings[fase] ?? ['profissional'];

    // Filter eligible events
    final eligible = EventDatabase.all.where((ev) {
      // Phase match
      final phaseMatch = ev.phases.any((ph) => validPhases.contains(ph));
      // Age range
      final ageMatch = p.idade >= ev.minIdade && p.idade <= ev.maxIdade;
      // Not recently done (allow repeating after 5 events)
      final recentDone = p.eventsDone.length >= 5
          ? p.eventsDone.sublist(p.eventsDone.length - 5)
          : p.eventsDone;
      final notRecent = !recentDone.contains(ev.id);

      return phaseMatch && ageMatch && notRecent;
    }).toList();

    // Also include random events for all phases
    final randomEligible = EventDatabase.all.where((ev) =>
      ev.phases.contains('profissional') &&
      ev.id.startsWith('rand_') &&
      !p.eventsDone.takeLast(3).contains(ev.id)
    ).toList();

    final pool = [...eligible, ...randomEligible];
    if (pool.isEmpty) return null;

    // Weight by relevance
    return _weightedPick(pool, p);
  }

  static GameEvent _weightedPick(List<GameEvent> pool, Player p) {
    // Simple weighted selection — prioritize events not done at all
    final neverDone = pool.where((e) => !p.eventsDone.contains(e.id)).toList();
    if (neverDone.isNotEmpty) {
      return neverDone[_rng.nextInt(neverDone.length)];
    }
    return pool[_rng.nextInt(pool.length)];
  }
}

extension _ListExt<T> on List<T> {
  List<T> takeLast(int n) {
    if (n >= length) return this;
    return sublist(length - n);
  }
}
