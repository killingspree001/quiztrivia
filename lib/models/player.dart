class Player {
  final String id;
  final String name;
  final int level;
  final int xp;
  final int maxHp;
  final int currentHp;
  final int gold;
  final int attack;
  final int defense;

  Player({
    required this.id,
    required this.name,
    this.level = 1,
    this.xp = 0,
    this.maxHp = 100,
    this.currentHp = 100,
    this.gold = 0,
    this.attack = 10,
    this.defense = 5,
  });

  Player copyWith({
    String? name,
    int? level,
    int? xp,
    int? maxHp,
    int? currentHp,
    int? gold,
    int? attack,
    int? defense,
  }) {
    return Player(
      id: id,
      name: name ?? this.name,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      maxHp: maxHp ?? this.maxHp,
      currentHp: currentHp ?? this.currentHp,
      gold: gold ?? this.gold,
      attack: attack ?? this.attack,
      defense: defense ?? this.defense,
    );
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      level: json['level'],
      xp: json['xp'],
      maxHp: json['maxHp'],
      currentHp: json['currentHp'],
      gold: json['gold'],
      attack: json['attack'],
      defense: json['defense'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'xp': xp,
      'maxHp': maxHp,
      'currentHp': currentHp,
      'gold': gold,
      'attack': attack,
      'defense': defense,
    };
  }

  int get xpToNextLevel => level * 100;

  bool get canLevelUp => xp >= xpToNextLevel;
}
