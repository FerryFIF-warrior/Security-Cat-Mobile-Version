/// Hasil `progression()` backend: XP, level, rank, dan badge web.
class Progression {
  final int level;
  final int xp;
  final int xpForLevel;
  final int xpNextLevel;
  final int percentToNext;
  final String rank;
  final List<String> badges;

  const Progression({
    required this.level,
    required this.xp,
    required this.xpForLevel,
    required this.xpNextLevel,
    required this.percentToNext,
    required this.rank,
    required this.badges,
  });

  factory Progression.fromJson(Map<String, dynamic> json) => Progression(
    level: (json['level'] as num?)?.toInt() ?? 1,
    xp: (json['xp'] as num?)?.toInt() ?? 0,
    xpForLevel: (json['xpForLevel'] as num?)?.toInt() ?? 0,
    xpNextLevel: (json['xpNextLevel'] as num?)?.toInt() ?? 0,
    percentToNext: (json['percentToNext'] as num?)?.toInt() ?? 0,
    rank: json['rank'] as String? ?? 'Agen Pemula',
    badges: [
      for (final badge in (json['badges'] as List? ?? const []))
        if (badge != null) '$badge',
    ],
  );

  Map<String, dynamic> toJson() => {
    'level': level,
    'xp': xp,
    'xpForLevel': xpForLevel,
    'xpNextLevel': xpNextLevel,
    'percentToNext': percentToNext,
    'rank': rank,
    'badges': badges,
  };
}
