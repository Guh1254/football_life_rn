// lib/services/ad_manager.dart
import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Ad Manager — estrutura completa pronta para ativar.
/// Para ativar:
///   1. Substitua os IDs de teste pelos seus IDs reais do AdMob
///   2. Adicione os App IDs no AndroidManifest.xml e Info.plist
///   3. Chame AdManager.init() no main()
class AdManager {
  static bool _initialized = false;

  // ── IDs (teste por padrão — substitua antes de publicar) ──────
  static String get _rewardedId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/5224354917'   // ← teste Android
      : 'ca-app-pub-3940256099942544/1712485313';  // ← teste iOS

  static String get _interstitialId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3940256099942544/4411468910';

  // ── STATE ─────────────────────────────────────────────────────
  static RewardedAd? _rewardedAd;
  static InterstitialAd? _interstitialAd;
  static bool _rewardedLoading = false;

  static Function(double mult)? onRewarded;
  static int _eventsSinceAd = 0;
  static const int _adFrequency = 5; // show interstitial every N events

  // ── INIT ──────────────────────────────────────────────────────
  static Future<void> init() async {
    if (_initialized) return;
    await MobileAds.instance.initialize();
    _initialized = true;
    _loadRewarded();
    _loadInterstitial();
  }

  // ── REWARDED ──────────────────────────────────────────────────
  static void _loadRewarded() {
    if (_rewardedLoading) return;
    _rewardedLoading = true;
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _rewardedLoading = false;
          _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (_) { _rewardedAd = null; _loadRewarded(); },
            onAdFailedToShowFullScreenContent: (_, __) { _rewardedAd = null; _loadRewarded(); },
          );
        },
        onAdFailedToLoad: (_) { _rewardedLoading = false; },
      ),
    );
  }

  static bool get isRewardedReady => _rewardedAd != null;

  /// Show rewarded ad. Returns true if shown.
  static Future<bool> showRewarded({double rewardMultiplier = 2.0}) async {
    if (_rewardedAd == null) { _loadRewarded(); return false; }
    _rewardedAd!.show(
      onUserEarnedReward: (_, __) => onRewarded?.call(rewardMultiplier),
    );
    return true;
  }

  // ── INTERSTITIAL (após avançar ano) ───────────────────────────
  static void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (_) { _interstitialAd = null; _loadInterstitial(); },
          );
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  /// Call after advancing year. Shows interstitial every N events.
  static Future<void> onYearAdvanced() async {
    _eventsSinceAd++;
    if (_eventsSinceAd >= _adFrequency && _interstitialAd != null) {
      _eventsSinceAd = 0;
      await _interstitialAd!.show();
    }
  }

  // ── ORGANIC AD MOMENTS ────────────────────────────────────────
  // Ótimos momentos para exibir anúncios (documentado para uso na UI):
  // 1. Após avançar ano — onYearAdvanced() ← já implementado
  // 2. Após resultado de evento importante
  // 3. Rewarded: dobrar ganhos offline, recuperar saúde, bonus treino
  // 4. Antes de fechar app (banner persistente)
  // 5. Após desbloquear conquista (rewarded opcional)
}
