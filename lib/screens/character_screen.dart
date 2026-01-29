import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_theme.dart';
import '../providers/player_provider.dart';

class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CHARACTER')),
      body: playerState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (player) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: AppTheme.primaryGold,
                  child: Icon(Icons.person, size: 60, color: Colors.black),
                ),
                const SizedBox(height: 16),
                Text(player.name, style: Theme.of(context).textTheme.displayLarge),
                Text('Level ${player.level} Hero', style: const TextStyle(color: AppTheme.primaryGold)),
                
                const SizedBox(height: 32),
                
                _buildStatRow(context, 'Health', '${player.currentHp} / ${player.maxHp}', Icons.favorite, Colors.red),
                _buildStatRow(context, 'Attack', '${player.attack}', Icons.flash_on, Colors.orange),
                _buildStatRow(context, 'Gold', '${player.gold}', Icons.monetization_on, Colors.yellow),
                _buildStatRow(context, 'Experience', '${player.xp} / ${player.level * 100}', Icons.star, Colors.blue),

                const SizedBox(height: 40),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('EQUIPMENT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.shield, color: Colors.grey),
                          title: const Text('Rusty Shield'),
                          subtitle: const Text('+5 Defense'),
                          trailing: TextButton(onPressed: () {}, child: const Text('UNEQUIP')),
                        ),
                      ],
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

  Widget _buildStatRow(BuildContext context, String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }
}
