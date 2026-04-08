// lib/presentation/screens/history/history_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/game_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).player;
    if (p == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AC.bg,
      appBar: AppBar(
        backgroundColor: AC.bg2,
        elevation: 0,
        leading: BackButton(
          color: AC.textSec,
          onPressed: () => ref.read(gameProvider.notifier).goToGame(),
        ),
        title: Text('HISTÓRICO', style: AT.bebas(22)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${p.history.length} entradas',
                style: AT.outfit(12, c: AC.textMut),
              ),
            ),
          ),
        ],
      ),
      body: p.history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📖', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    'Sua história começa agora.',
                    style: AT.outfit(15, c: AC.textMut),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Avance o tempo e tome decisões.',
                    style: AT.outfit(13, c: AC.textDim),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: p.history.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: AC.bg4, height: 1),
              itemBuilder: (_, i) {
                final h = p.history[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        margin:
                            const EdgeInsets.only(top: 8, right: 12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: h.highlight ? AC.green : AC.bg5,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          h.text,
                          style: AT.outfit(
                            14,
                            c: h.highlight ? AC.text : AC.textSec,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
