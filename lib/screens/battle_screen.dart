import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_theme.dart';
import '../providers/battle_provider.dart';
import '../providers/player_provider.dart';

class BattleScreen extends ConsumerWidget {
  final int? category;
  final String? difficulty;
  final String? backgroundAsset;
  final String? monsterAsset;

  const BattleScreen({
    super.key,
    this.category,
    this.difficulty,
    this.backgroundAsset,
    this.monsterAsset,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final battleState = ref.watch(battleProvider(BattleParams(category: category, difficulty: difficulty)));
    final playerState = ref.watch(playerProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('BATTLE'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background Image
          if (backgroundAsset != null)
            Image.asset(
              backgroundAsset!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          // Dark overlay for readability
          Container(color: Colors.black.withOpacity(0.4)),

          battleState.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
            data: (battle) {
              final player = playerState.value;
              if (player == null) return const Center(child: CircularProgressIndicator());

              return SafeArea(
                child: Column(
                  children: [
                    // Health Bars
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(child: _buildHealthBar(context, player.name, player.currentHp, player.maxHp, Colors.blue)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildHealthBar(context, 'MONSTER', battle.monsterHp, battle.maxMonsterHp, Colors.red)),
                        ],
                      ),
                    ),

                    // Monster Sprite
                    if (!battle.isGameOver && monsterAsset != null)
                      Expanded(
                        child: Center(
                          child: TweenAnimationBuilder(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(seconds: 2),
                            curve: Curves.easeInOutSine,
                            builder: (context, double value, child) {
                              return Transform.translate(
                                offset: Offset(0, 10 * (1 - value)),
                                child: Image.asset(monsterAsset!, height: 200),
                              );
                            },
                          ),
                        ),
                      ),

                    const Spacer(),

                    // Quiz UI in Glassmorphic Container
                    if (!battle.isGameOver)
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              battle.currentQuestion.question,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ...battle.currentQuestion.allAnswers.map((answer) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    ref.read(battleProvider(BattleParams(category: category, difficulty: difficulty)).notifier)
                                        .answerQuestion(answer);
                                  },
                                  child: Text(answer),
                                ),
                              ),
                            )),
                          ],
                        ),
                      )
                    else
                      _buildGameOverUI(context, battle),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverUI(BuildContext context, BattleState battle) {
    return Expanded(
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppTheme.primaryGold, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                battle.isVictory ? 'VICTORY' : 'DEFEAT',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: battle.isVictory ? Colors.green : Colors.red,
                ),
              ),
              if (battle.hasLevelledUp) ...[
                const SizedBox(height: 8),
                Text(
                  'LEVEL UP!',
                  style: GoogleFonts.cinzel(
                    fontSize: 28,
                    color: AppTheme.primaryGold,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(battle.feedback ?? '', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('RETURN TO CAMP'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHealthBar(BuildContext context, String title, int current, int max, Color color) {
    final percentage = (current / max).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              height: 12,
              width: MediaQuery.of(context).size.width * 0.4 * percentage,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.5), blurRadius: 4, spreadRadius: 1),
                ],
              ),
            ),
          ],
        ),
        Text('$current / $max', style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}
