import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/app_theme.dart';
import 'battle_screen.dart';

class WorldSelectionScreen extends StatelessWidget {
  const WorldSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> worlds = [
      {
        'name': 'Realm of Knowledge',
        'category': null,
        'icon': FontAwesomeIcons.globe,
        'color': Colors.blue,
        'bg': 'assets/backgrounds/bg_knowledge.png',
        'monster': 'assets/monsters/monster_knowledge.png'
      },
      {
        'name': 'Citadel of Science',
        'category': 17,
        'icon': FontAwesomeIcons.flask,
        'color': Colors.green,
        'bg': 'assets/backgrounds/bg_science.png',
        'monster': 'assets/monsters/monster_science.png'
      },
      {
        'name': 'Woods of History',
        'category': 23,
        'icon': FontAwesomeIcons.book,
        'color': Colors.brown,
        'bg': 'assets/backgrounds/bg_history.png',
        'monster': 'assets/monsters/monster_history.png'
      },
      {
        'name': 'Arena of Sports',
        'category': 21,
        'icon': FontAwesomeIcons.trophy,
        'color': Colors.orange,
        'bg': 'assets/backgrounds/bg_sports.png',
        'monster': 'assets/monsters/monster_sports.png'
      },
      {
        'name': 'Mythical Media',
        'category': 14,
        'icon': FontAwesomeIcons.dragon,
        'color': Colors.purple,
        'bg': 'assets/backgrounds/bg_media.png',
        'monster': 'assets/monsters/monster_media.png'
      },
      {
        'name': 'DAILY BOSS',
        'category': 9, // General Knowledge for Boss
        'icon': FontAwesomeIcons.skullCrossbones,
        'color': Colors.red,
        'bg': 'assets/backgrounds/bg_history.png',
        'monster': 'assets/monsters/monster_history.png',
        'difficulty': 'hard'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('SELECT WORLD')),
      body: GridView.builder(
        padding: const EdgeInsets.all(24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: worlds.length,
        itemBuilder: (context, index) {
          final world = worlds[index];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BattleScreen(
                    category: world['category'],
                    difficulty: world['difficulty'] ?? 'medium',
                    backgroundAsset: world['bg'],
                    monsterAsset: world['monster'],
                  ),
                ),
              );
            },
            child: Card(
              color: world['color'].withOpacity(0.1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FaIcon(world['icon'], size: 40, color: world['color']),
                  const SizedBox(height: 16),
                  Text(
                    world['name'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
