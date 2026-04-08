// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/game_provider.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/create/create_screen.dart';
import 'presentation/screens/game/game_screen.dart';
import 'presentation/screens/event/event_screen.dart';
import 'presentation/screens/result/result_screen.dart';
import 'presentation/screens/career/career_screen.dart';
import 'presentation/screens/achievements/achievements_screen.dart';
import 'presentation/screens/history/history_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar transparent
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AC.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Warm up SharedPreferences
  await SharedPreferences.getInstance();

  // Uncomment when ready to activate ads:
  // await AdManager.init();

  runApp(const ProviderScope(child: FootballLifeApp()));
}

class FootballLifeApp extends StatelessWidget {
  const FootballLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football Life',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en', 'US'),
        Locale('es', 'ES'),
      ],
      home: const _AppRouter(),
    );
  }
}

// ─── ROUTER ───────────────────────────────────────────────────────────────────

class _AppRouter extends ConsumerWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
          child: child,
        ),
      ),
      child: _buildScreen(state),
    );
  }

  Widget _buildScreen(GameState state) {
    switch (state.screen) {
      case AppScreen.loading:
        return const Scaffold(
          key: ValueKey('loading'),
          backgroundColor: AC.bg,
          body: Center(
            child: CircularProgressIndicator(color: AC.green, strokeWidth: 2),
          ),
        );
      case AppScreen.splash:
        return const SplashScreen(key: ValueKey('splash'));
      case AppScreen.create:
        return const CreateScreen(key: ValueKey('create'));
      case AppScreen.game:
        return const GameScreen(key: ValueKey('game'));
      case AppScreen.event:
        return const EventScreen(key: ValueKey('event'));
      case AppScreen.result:
        return const ResultScreen(key: ValueKey('result'));
      case AppScreen.career:
        return const CareerScreen(key: ValueKey('career'));
      case AppScreen.achievements:
        return const AchievementsScreen(key: ValueKey('achievements'));
      case AppScreen.history:
        return const HistoryScreen(key: ValueKey('history'));
    }
  }
}
