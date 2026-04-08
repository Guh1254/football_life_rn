// lib/presentation/providers/game_provider.dart
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/player.dart';
import '../../models/game_event.dart';
import '../../services/game_engine.dart';
import '../../services/event_system.dart';
import '../../services/save_service.dart';
import '../../services/achievement_system.dart';

// ─────────────────────────────────────────────
//  SCREEN ENUM
// ─────────────────────────────────────────────
enum AppScreen { loading, splash, create, game, event, result, achievements, history, career }

// ─────────────────────────────────────────────
//  GAME STATE
// ─────────────────────────────────────────────
class GameState {
  final Player? player;
  final AppScreen screen;
  final bool isLoading;
  final GameEvent? currentEvent;
  final String? lastOutcome;
  final List<AttrDelta> lastDeltas;
  final List<String> newAchievements;
  final String? newsHeadline;
  final bool showOfflineModal;
  final double offlineEarnings;

  const GameState({
    this.player,
    this.screen = AppScreen.loading,
    this.isLoading = false,
    this.currentEvent,
    this.lastOutcome,
    this.lastDeltas = const [],
    this.newAchievements = const [],
    this.newsHeadline,
    this.showOfflineModal = false,
    this.offlineEarnings = 0,
  });

  GameState copyWith({
    Player? player,
    AppScreen? screen,
    bool? isLoading,
    GameEvent? currentEvent,
    String? lastOutcome,
    List<AttrDelta>? lastDeltas,
    List<String>? newAchievements,
    String? newsHeadline,
    bool? showOfflineModal,
    double? offlineEarnings,
    bool clearEvent = false,
  }) => GameState(
    player: player ?? this.player,
    screen: screen ?? this.screen,
    isLoading: isLoading ?? this.isLoading,
    currentEvent: clearEvent ? null : (currentEvent ?? this.currentEvent),
    lastOutcome: lastOutcome ?? this.lastOutcome,
    lastDeltas: lastDeltas ?? this.lastDeltas,
    newAchievements: newAchievements ?? this.newAchievements,
    newsHeadline: newsHeadline,
    showOfflineModal: showOfflineModal ?? this.showOfflineModal,
    offlineEarnings: offlineEarnings ?? this.offlineEarnings,
  );
}

// ─────────────────────────────────────────────
//  PROVIDER
// ─────────────────────────────────────────────
final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) => GameNotifier());

// ─────────────────────────────────────────────
//  NOTIFIER
// ─────────────────────────────────────────────
class GameNotifier extends StateNotifier<GameState> {
  GameNotifier() : super(const GameState()) {
    _init();
  }

  final _rng = Random();
  final _uuid = const Uuid();

  Future<void> _init() async {
    final saved = await SaveService.load();
    if (saved != null) {
      // Calculate offline passive income
      final secondsSince = DateTime.now().difference(saved.lastSaved).inSeconds;
      final hours = secondsSince / 3600;
      final earn = saved.career.salario > 0
          ? (saved.career.salario / 730) * secondsSince * 0.3  // ~30% of hourly rate
          : 0.0;

      final showModal = earn > 1000;
      state = state.copyWith(
        player: saved,
        screen: AppScreen.game,
        offlineEarnings: earn,
        showOfflineModal: showModal,
      );
    } else {
      state = state.copyWith(screen: AppScreen.splash);
    }
  }

  // ── CREATE PLAYER ──────────────────────────────────────────────
  void createPlayer({
    required String name,
    required String nick,
    required String city,
    required String nationality,
    required String natFlag,
    required String position,
    required String foot,
    required String origin,
    String? photoPath,
  }) {
    final baseStats = _originStats(origin);
    final p = Player(
      id: _uuid.v4(),
      name: name,
      nick: nick.isNotEmpty ? nick : name.split(' ').first,
      city: city,
      nationality: nationality,
      natFlag: natFlag,
      position: position,
      foot: foot,
      origin: origin,
      photoPath: photoPath,
      habilidade:   baseStats[0],
      fisico:       baseStats[1],
      inteligencia: baseStats[2],
      felicidade:   baseStats[3],
      saude:        100,
      fama:         _originFama(origin),
      dinheiro:     _originMoney(origin),
      idade:        8,
      fase:         'infancia',
      career:       const CareerStats(),
      history:      [],
      achievementsUnlocked: [],
      eventsDone:   [],
      legacyStars:  0,
      lastSaved:    DateTime.now(),
    );
    state = state.copyWith(player: p, screen: AppScreen.game);
    SaveService.save(p);
  }

  // ── ADVANCE YEAR ──────────────────────────────────────────────
  Future<void> advanceYear() async {
    final p = state.player;
    if (p == null) return;
    state = state.copyWith(isLoading: true);

    final result = GameEngine.advanceYear(p);

    // Unlock new achievements
    var updated = result.player;
    final unlocked = [...updated.achievementsUnlocked, ...result.newAchievements];
    updated = updated.copyWith(achievementsUnlocked: unlocked);

    await SaveService.save(updated);

    if (result.hasEvent) {
      final event = EventSystem.pickEvent(updated);
      if (event != null) {
        state = state.copyWith(
          player: updated,
          screen: AppScreen.event,
          currentEvent: event,
          isLoading: false,
          lastDeltas: result.deltas,
          newAchievements: result.newAchievements,
          newsHeadline: result.randomNewsHeadline,
        );
        return;
      }
    }

    state = state.copyWith(
      player: updated,
      screen: AppScreen.game,
      isLoading: false,
      lastDeltas: result.deltas,
      newAchievements: result.newAchievements,
      newsHeadline: result.randomNewsHeadline,
      clearEvent: true,
    );
  }

  // ── RESOLVE EVENT ─────────────────────────────────────────────
  Future<void> resolveEventChoice(EventChoice choice) async {
    final p = state.player;
    final event = state.currentEvent;
    if (p == null || event == null) return;

    final result = GameEngine.resolveChoice(p, choice);

    // Mark event as done
    var updated = result.player;
    final newDone = [...updated.eventsDone, event.id];
    final unlocked = [...updated.achievementsUnlocked, ...result.newAchievements];
    updated = updated.copyWith(eventsDone: newDone, achievementsUnlocked: unlocked);

    await SaveService.save(updated);

    state = state.copyWith(
      player: updated,
      screen: AppScreen.result,
      lastOutcome: result.outcome,
      lastDeltas: result.deltas,
      newAchievements: result.newAchievements,
    );
  }

  // ── CONTINUE FROM RESULT ──────────────────────────────────────
  void continueFromResult() {
    state = state.copyWith(
      screen: AppScreen.game,
      clearEvent: true,
      lastOutcome: null,
      lastDeltas: [],
      newAchievements: [],
      newsHeadline: null,
    );
  }

  // ── COLLECT OFFLINE EARNINGS ──────────────────────────────────
  Future<void> collectOfflineEarnings({bool doubled = false}) async {
    final p = state.player;
    if (p == null) return;
    final earn = state.offlineEarnings * (doubled ? 2.0 : 1.0);
    final updated = p.copyWith(dinheiro: p.dinheiro + earn);
    state = state.copyWith(player: updated, showOfflineModal: false, offlineEarnings: 0);
    await SaveService.save(updated);
  }

  // ── NAVIGATE ──────────────────────────────────────────────────
  void goTo(AppScreen screen) => state = state.copyWith(screen: screen);
  void goToGame() => state = state.copyWith(screen: AppScreen.game, clearEvent: true);

  // ── DELETE SAVE ───────────────────────────────────────────────
  Future<void> deleteSave() async {
    await SaveService.delete();
    state = const GameState(screen: AppScreen.splash);
  }

  // ── HELPERS ───────────────────────────────────────────────────
  List<int> _originStats(String origin) {
    switch (origin) {
      case 'humilde':  return [55, 60, 45, 70];
      case 'rico':     return [55, 48, 62, 58];
      case 'lenda':    return [62, 55, 55, 60];
      case 'suburbio': return [58, 62, 42, 72];
      default:         return [50, 50, 50, 65];
    }
  }

  int _originFama(String origin) {
    switch (origin) { case 'lenda': return 5000; case 'rico': return 500; default: return 0; }
  }

  double _originMoney(String origin) {
    switch (origin) { case 'rico': return 50000; case 'lenda': return 20000; default: return 500; }
  }
}
