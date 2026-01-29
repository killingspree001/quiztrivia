import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_theme.dart';
import '../providers/player_provider.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);

    final List<Map<String, dynamic>> items = [
      {'name': 'Health Potion', 'price': 20, 'icon': Icons.local_hospital, 'desc': 'Heals 50 HP'},
      {'name': 'Iron Sword', 'price': 100, 'icon': Icons.colorize, 'desc': '+10 Attack'},
      {'name': 'Magic Shield', 'price': 150, 'icon': Icons.shield, 'desc': '+15 Defense'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('MERCHANT')),
      body: playerState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (player) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: AppTheme.surfaceSlate,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('YOUR GOLD:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('${player.gold} G', style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final canAfford = player.gold >= item['price'];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(item['icon'], color: AppTheme.primaryGold),
                        title: Text(item['name']),
                        subtitle: Text(item['desc']),
                        trailing: ElevatedButton(
                          onPressed: canAfford ? () {
                            // Logic to buy item
                            ref.read(playerProvider.notifier).addGold(-item['price']);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Bought ${item['name']}!')),
                            );
                          } : null,
                          child: Text('${item['price']} G'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
