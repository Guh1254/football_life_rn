// lib/presentation/screens/achievements/achievements_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/achievement_system.dart';
import '../../providers/game_provider.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).player;
    if (p == null) return const SizedBox.shrink();

    final total = AchievementSystem.all.length;
    final unlocked = p.achievementsUnlocked.length;

    return Scaffold(
      backgroundColor: AC.bg,
      appBar: AppBar(
        backgroundColor: AC.bg2,
        elevation: 0,
        leading: BackButton(
          color: AC.textSec,
          onPressed: () => ref.read(gameProvider.notifier).goToGame(),
        ),
        title: Text('CONQUISTAS', style: AT.bebas(22)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '$unlocked/$total',
                style: AT.bebas(18, c: AC.gold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          Container(
            color: AC.bg2,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Progresso', style: AT.outfit(12, c: AC.textMut)),
                    Text(
                      '${(unlocked / total * 100).round()}%',
                      style: AT.outfit(12, c: AC.green, w: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: unlocked / total,
                    backgroundColor: AC.bg4,
                    valueColor: const AlwaysStoppedAnimation(AC.green),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),

          // Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemCount: AchievementSystem.all.length,
              itemBuilder: (_, i) {
                final def = AchievementSystem.all[i];
                final isUnlocked = p.achievementsUnlocked.contains(def.id);
                return _AchCard(def: def, unlocked: isUnlocked, index: i);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AchCard extends StatelessWidget {
  final AchievementDef def;
  final bool unlocked;
  final int index;

  const _AchCard({
    required this.def,
    required this.unlocked,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked ? AC.gold.withOpacity(0.07) : AC.bg3,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked ? AC.gold.withOpacity(0.4) : AC.bg4,
          width: unlocked ? 1.5 : 1,
        ),
        boxShadow: unlocked
            ? [BoxShadow(color: AC.gold.withOpacity(0.1), blurRadius: 8)]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            unlocked ? def.emoji : '🔒',
            style: TextStyle(
              fontSize: 26,
              color: unlocked ? null : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            def.title,
            style: AT.outfit(
              12,
              w: FontWeight.w700,
              c: unlocked ? AC.text : AC.textDim,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Text(
              def.desc,
              style: AT.outfit(
                10,
                c: unlocked ? AC.textMut : AC.textDim,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 30))
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.95, 0.95));
  }
}
