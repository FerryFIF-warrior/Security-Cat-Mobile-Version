import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/data/models/auth_result.dart';
import 'package:security_cat_mobile/src/data/models/progression.dart';
import 'package:security_cat_mobile/src/data/models/user.dart';
import 'package:security_cat_mobile/src/data/repositories/auth_repository.dart';

const testUser = User(
  id: 1,
  callsign: 'NAMA01',
  email: 'nama@kampus.ac.id',
  role: 'user',
);

const testProgression = Progression(
  level: 2,
  xp: 55,
  xpForLevel: 40,
  xpNextLevel: 100,
  percentToNext: 25,
  rank: 'Analis Junior',
  badges: [],
);

/// Repository palsu untuk test controller dan widget tanpa jaringan.
class FakeAuthRepository implements AuthRepository {
  ApiException? failure;
  int loginCalls = 0;
  int registerCalls = 0;
  bool loggedOut = false;
  String? lastIdentifier;

  @override
  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    loginCalls++;
    lastIdentifier = identifier;
    if (failure != null) throw failure!;
    return const AuthResult(token: 'tok-login', user: testUser);
  }

  @override
  Future<AuthResult> register({
    required String callsign,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    registerCalls++;
    if (failure != null) throw failure!;
    return const AuthResult(token: 'tok-register', user: testUser);
  }

  @override
  Future<MeResult> me() async =>
      const MeResult(user: testUser, progression: testProgression);

  @override
  Future<void> logout() async => loggedOut = true;
}
