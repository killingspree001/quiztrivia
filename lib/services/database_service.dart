import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/player.dart';

class DatabaseService {
  static const String _playerKey = 'player_data';

  Future<void> savePlayer(Player player) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_playerKey, json.encode(player.toJson()));
  }

  Future<Player?> getPlayer() async {
    final prefs = await SharedPreferences.getInstance();
    final String? playerData = prefs.getString(_playerKey);
    if (playerData == null) return null;
    return Player.fromJson(json.decode(playerData));
  }
}
