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

  test('difficulty keys match PRD filter values', () {
    expect(DifficultyX.parse('intermediate'), Difficulty.intermediate);
    expect(DifficultyX.parse(null), Difficulty.beginner);
    expect(Difficulty.advanced.label, 'Advanced');
  });

  test('seed hanya berisi katalog materi dan simulator (fixture/fallback)', () {
    expect(Seed.modules().length, 8);
    expect(Seed.sims().length, 4);
  });
}
