import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/data/models/auth_result.dart';
import 'package:security_cat_mobile/src/data/models/progression.dart';
import 'package:security_cat_mobile/src/data/models/user.dart';

void main() {
  test('User.fromJson membaca field lengkap dan tanggal ISO', () {
    final user = User.fromJson({
      'id': 7,
      'callsign': 'NAMA01',
      'email': 'a@b.c',
      'role': 'admin',
      'created_at': '2026-12-07T10:00:00+07:00',
    });

    expect(user.id, 7);
    expect(user.callsign, 'NAMA01');
    expect(user.email, 'a@b.c');
    expect(user.role, 'admin');
    expect(user.createdAt, DateTime.parse('2026-12-07T10:00:00+07:00'));
  });

  test('User.fromJson aman saat field hilang atau null', () {
    final user = User.fromJson(const {'id': null, 'created_at': null});

    expect(user.id, 0);
    expect(user.callsign, '');
    expect(user.email, '');
    expect(user.role, 'user');
    expect(user.createdAt, isNull);
  });

  test('Progression.fromJson membaca angka dan membuang badge null', () {
    final progression = Progression.fromJson({
      'level': 3,
      'xp': 120,
      'xpForLevel': 100,
      'xpNextLevel': 170,
      'percentToNext': 29,
      'rank': 'Detektif Siber',
      'badges': ['beginner', null, 'suhu'],
    });

    expect(progression.level, 3);
    expect(progression.xp, 120);
    expect(progression.percentToNext, 29);
    expect(progression.rank, 'Detektif Siber');
    expect(progression.badges, ['beginner', 'suhu']);
  });

  test('Progression.fromJson memakai default saat body kosong', () {
    final progression = Progression.fromJson(const {});

    expect(progression.level, 1);
    expect(progression.xp, 0);
    expect(progression.rank, 'Agen Pemula');
    expect(progression.badges, isEmpty);
  });

  test('AuthResult dan MeResult memetakan body backend', () {
    final auth = AuthResult.fromJson({
      'token': 'plain-token',
      'user': {'id': 1, 'callsign': 'NAMA01', 'email': 'a@b.c'},
    });
    expect(auth.token, 'plain-token');
    expect(auth.user.callsign, 'NAMA01');

    final me = MeResult.fromJson({
      'user': {'id': 1, 'callsign': 'NAMA01'},
      'progression': {'level': 2, 'xp': 55, 'rank': 'Analis Junior'},
    });
    expect(me.user.id, 1);
    expect(me.progression.level, 2);
  });
}
