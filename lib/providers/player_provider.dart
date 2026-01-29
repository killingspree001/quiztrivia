import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/player.dart';
import '../services/database_service.dart';

final databaseServiceProvider = Provider((ref) => DatabaseService());

final playerProvider = StateNotifierProvider<PlayerNotifier, AsyncValue<Player>>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return PlayerNotifier(dbService);
});

class PlayerNotifier extends StateNotifier<AsyncValue<Player>> {
  final DatabaseService _dbService;

  PlayerNotifier(this._dbService) : super(const AsyncValue.loading()) {
    loadPlayer();
  }

  Future<void> loadPlayer() async {
    try {
      final player = await _dbService.getPlayer();
      if (player != null) {
        state = AsyncValue.data(player);
      } else {
        // Create initial player if none exists
        final newPlayer = Player(
          id: '1',
          name: 'Hero',
          gold: 100,
        );
        await _dbService.savePlayer(newPlayer);
        state = AsyncValue.data(newPlayer);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updatePlayer(Player player) async {
    try {
      await _dbService.savePlayer(player);
      state = AsyncValue.data(player);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addGold(int amount) async {
    final player = state.value;
    if (player != null) {
      final updatedPlayer = player.copyWith(gold: player.gold + amount);
      await updatePlayer(updatedPlayer);
    }
  }

  Future<bool> addXp(int amount) async {
    final player = state.value;
    if (player != null) {
      var xp = player.xp + amount;
      var level = player.level;
      var maxHp = player.maxHp;
      var attack = player.attack;
      bool levelledUp = false;

      while (xp >= level * 100) {
        xp -= (level * 100);
        level++;
        maxHp += 20;
        attack += 5;
        levelledUp = true;
      }

      final updatedPlayer = player.copyWith(
        xp: xp,
        level: level,
        maxHp: maxHp,
        currentHp: maxHp, // Heal on level up
        attack: attack,
      );
      await updatePlayer(updatedPlayer);
      return levelledUp;
    }
    return false;
  }
}
