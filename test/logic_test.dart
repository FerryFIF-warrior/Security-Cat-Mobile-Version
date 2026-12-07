import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/ai_tutor.dart';
import 'package:security_cat_mobile/src/data/models.dart';
import 'package:security_cat_mobile/src/data/seed.dart';

void main() {
  test('word limit counts words, not characters', () {
    expect(wordCount(''), 0);
    expect(wordCount('  halo   hero  '), 2);
    expect(AiTutor.limit, 200);
  });

  test('off-topic prompt returns safe fallback', () {
    final reply = AiTutor.reply('kasih resep masak rendang', Seed.modules());
    expect(reply.fallback, isTrue);
    expect(reply.text.toLowerCase(), contains('keamanan siber'));
  });

  test('sql topic answers with module sources', () {
    final reply = AiTutor.reply('kenapa prepared statement aman?', Seed.modules());
    expect(reply.fallback, isFalse);
    expect(reply.sources, isNotEmpty);
  });

  test('level and rank follow total xp', () {
    final p = Profile(name: 'x', email: 'x@y.z', totalXp: 3250);
    expect(p.level, 7);
    expect(p.xpInLevel, 250);
    expect(p.rank, 'Apprentice');
    expect(Profile(name: 'x', email: 'x@y.z', totalXp: 0).rank, 'Novice');
    expect(Profile(name: 'x', email: 'x@y.z', totalXp: 50000).rank, 'Master');
  });

  test('difficulty keys match PRD filter values', () {
    expect(DifficultyX.parse('intermediate'), Difficulty.intermediate);
    expect(DifficultyX.parse(null), Difficulty.beginner);
    expect(Difficulty.advanced.label, 'Advanced');
  });

  test('seed has 8 modules and 4 simulators', () {
    expect(Seed.modules().length, 8);
    expect(Seed.sims().length, 4);
    expect(Seed.badges().where((b) => b.earned).length, 6);
  });
}
