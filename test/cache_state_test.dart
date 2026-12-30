import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:security_cat_mobile/src/core/api/api_client.dart';
import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/data/app_state.dart';
import 'package:security_cat_mobile/src/data/controllers/auth_controller.dart';
import 'package:security_cat_mobile/src/data/controllers/chat_controllers.dart';
import 'package:security_cat_mobile/src/data/controllers/content_controllers.dart';
import 'package:security_cat_mobile/src/data/models.dart';
import 'package:security_cat_mobile/src/data/models/auth_result.dart';
import 'package:security_cat_mobile/src/data/models/progression.dart';
import 'package:security_cat_mobile/src/data/models/user.dart';
import 'package:security_cat_mobile/src/data/repositories/badge_repository.dart';
import 'package:security_cat_mobile/src/data/repositories/chat_repository.dart';
import 'package:security_cat_mobile/src/data/repositories/module_repository.dart';
import 'package:security_cat_mobile/src/data/repositories/simulation_repository.dart';

import 'support/fake_adapter.dart';
import 'support/fakes.dart';

const _userA = User(id: 11, callsign: 'ALPHA', email: 'a@kampus.ac.id', role: 'user');
const _userB = User(id: 22, callsign: 'BRAVO', email: 'b@kampus.ac.id', role: 'user');

const _progA = Progression(
  level: 1,
  xp: 10,
  xpForLevel: 0,
  xpNextLevel: 40,
  percentToNext: 25,
  rank: 'Agen Pemula',
  badges: ['beginner'],
);

const _progB = Progression(
  level: 3,
  xp: 120,
  xpForLevel: 100,
  xpNextLevel: 170,
  percentToNext: 29,
  rank: 'Detektif Siber',
  badges: [],
);

class _FakeAuthRepo extends FakeAuthRepository {
  _FakeAuthRepo(this.result);

  MeResult result;
  ApiException? meFailure;

  @override
  Future<MeResult> me() async {
    if (meFailure != null) throw meFailure!;
    return result;
  }

  @override
  Future<void> logout() async {
    loggedOut = true;
    if (meFailure != null) throw meFailure!;
  }
}

ApiClient _stubApi() =>
    ApiClient(baseUrl: 'http://test', readToken: () async => null);

/// Repository modul yang bisa digagalkan dan menghitung panggilan list.
class _FlakyModuleRepo extends ModuleRepository {
  _FlakyModuleRepo() : super(_stubApi());

  int listCalls = 0;
  bool fail = false;

  @override
  Future<List<LearningModule>> list({Difficulty? difficulty}) async {
    listCalls++;
    if (fail) {
      throw const ApiException('Server tidak bisa dihubungi.', offline: true);
    }
    return [
      LearningModule(
        id: '5',
        number: 5,
        title: 'Modul Server',
        summary: 'X',
        difficulty: Difficulty.beginner,
        sections: const [],
      ),
    ];
  }
}

class _FakeSimRepo extends SimulationRepository {
  _FakeSimRepo() : super(_stubApi());

  bool fail = false;

  @override
  Future<Map<String, SimulationProgress>> progress() async {
    if (fail) {
      throw const ApiException('Server tidak bisa dihubungi.', offline: true);
    }
    return const {
      'phishing': SimulationProgress(
        attempts: 1,
        bestScore: 90,
        maxScore: 90,
        lastResult: 'correct',
      ),
    };
  }
}

class _FakeBadgeRepo extends BadgeRepository {
  _FakeBadgeRepo() : super(_stubApi());

  bool fail = false;

  @override
  Future<List<BadgeItem>> list() async {
    if (fail) {
      throw const ApiException('Server tidak bisa dihubungi.', offline: true);
    }
    return const [
      BadgeItem(
        code: 'beginner',
        name: 'Pemula',
        trigger: 'Level 1 dan 2 penuh.',
        shortTrigger: 'Level 1 dan 2 penuh.',
        earned: true,
      ),
      BadgeItem(
        code: 'suhu',
        name: 'Suhu',
        trigger: 'Semua level penuh.',
        shortTrigger: 'Semua level penuh.',
      ),
    ];
  }
}

class _FakeChatRepo extends ChatRepository {
  _FakeChatRepo() : super(_stubApi());

  int calls = 0;

  @override
  Future<List<ChatSession>> sessions() async {
    calls++;
    return [
      ChatSession(
        id: 7,
        title: 'Tanya phishing',
        messagesCount: 2,
        updatedAt: DateTime(2026, 12, 7, 6, 30),
      ),
    ];
  }

  @override
  Future<List<ChatMessage>> messages(int sessionId) async {
    calls++;
    return [
      ChatMessage(
        id: 1,
        role: 'assistant',
        text: 'Jawaban server.',
        time: DateTime(2026, 12, 7, 6, 31),
      ),
    ];
  }
}

Future<void> _flush() => Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temp;

  setUpAll(() async {
    temp = Directory.systemTemp.createTempSync('security_cat_state_test');
    await Store.init(path: temp.path);
  });

  tearDownAll(() async {
    await Store.clearAllCache();
    await Store.clearToken();
    await Hive.close();
    temp.deleteSync(recursive: true);
  });

  setUp(() async {
    await Store.clearAllCache();
    await Store.clearLastUserId();
    await Store.clearToken();
  });

  ProviderContainer containerWith({
    required _FakeAuthRepo auth,
    ModuleRepository? modules,
    SimulationRepository? sims,
    BadgeRepository? badges,
  }) => ProviderContainer.test(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      if (modules != null) moduleRepositoryProvider.overrideWithValue(modules),
      if (sims != null) simulationRepositoryProvider.overrideWithValue(sims),
      if (badges != null) badgeRepositoryProvider.overrideWithValue(badges),
    ],
  );

  test('login menyimpan profil ke cache dan XP mengikuti server', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c = containerWith(auth: auth);

    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    final state = c.read(authControllerProvider).value as AuthAuthenticated;
    expect(state.progression.xp, 10);
    expect(c.read(activeUserIdProvider), 11);
    final entry = Store.readCache(11, 'profile');
    expect(entry, isNotNull);
    expect((entry!.payload as Map)['progression']['xp'], 10);
  });

  test('respons server menimpa cache XP lama', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c = containerWith(auth: auth);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    auth.result = const MeResult(user: _userA, progression: _progB);
    await c.read(authControllerProvider.notifier).refreshProgression();

    final state = c.read(authControllerProvider).value as AuthAuthenticated;
    expect(state.progression.xp, 120);
    expect(state.progression.level, 3);
    expect(state.progression.badges, isEmpty);
    expect(
      ((Store.readCache(11, 'profile')!.payload as Map)['progression']
          as Map)['xp'],
      120,
    );
  });

  test('restore offline memakai cache profil dan menandai stale', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c1 = containerWith(auth: auth);
    await c1.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    auth.meFailure = const ApiException(
      'Server tidak bisa dihubungi.',
      offline: true,
    );
    // Token masih tersimpan dari login; /me sekarang offline → cache.
    final c2 = containerWith(auth: auth);
    await c2.read(authControllerProvider.notifier).restore();

    final state = c2.read(authControllerProvider).value;
    expect(state, isA<AuthAuthenticated>());
    final authed = state as AuthAuthenticated;
    expect(authed.stale, isTrue);
    expect(authed.cachedAt, isNotNull);
    expect(authed.progression.xp, 10);
  });

  test('logout menghapus token dan seluruh cache user aktif', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c = containerWith(auth: auth);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');
    await Store.writeCache(11, 'modules:all', [
      {'id': 1},
    ]);
    await Store.writeCache(22, 'modules:all', [
      {'id': 2},
    ]);

    await c.read(authControllerProvider.notifier).logout();

    expect(auth.loggedOut, isTrue);
    expect(await Store.readToken(), isNull);
    expect(Store.readCache(11, 'profile'), isNull);
    expect(Store.readCache(11, 'modules:all'), isNull);
    expect(Store.readCache(22, 'modules:all'), isNotNull);
    expect(c.read(activeUserIdProvider), isNull);
    expect(
      c.read(authControllerProvider).value,
      isA<AuthUnauthenticated>(),
    );
  });

  test('logout saat offline tetap membersihkan token dan cache', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c = containerWith(auth: auth);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');
    auth.meFailure = const ApiException('offline', offline: true);

    // Logout tetap sukses walau revoke server gagal (repo menelan error).
    await c.read(authControllerProvider.notifier).logout();

    expect(await Store.readToken(), isNull);
    expect(Store.readCache(11, 'profile'), isNull);
  });

  test('login akun B setelah A tidak menampilkan data atau cache A', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c = containerWith(auth: auth);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');
    await Store.writeCache(11, 'badges', [{'code': 'beginner'}]);
    await c.read(authControllerProvider.notifier).logout();

    // Login B sementara cache A masih ada di disk (mis. sisa sesi).
    await Store.writeCache(11, 'modules:all', [
      {'id': 1},
    ]);
    await Store.setLastUserId(11);
    auth.result = const MeResult(user: _userB, progression: _progB);
    await c.read(authControllerProvider.notifier).login('BRAVO', 'rahasia123');

    expect(c.read(activeUserIdProvider), 22);
    expect(Store.readCache(11, 'modules:all'), isNull);
    expect(Store.readCache(22, 'profile'), isNotNull);
    expect(
      ((Store.readCache(22, 'profile')!.payload as Map)['progression']
          as Map)['xp'],
      120,
    );
  });

  test('401 menghapus cache user dan mengembalikan ke unauthenticated', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final c = containerWith(auth: auth);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');
    await Store.writeCache(11, 'modules:all', [
      {'id': 1},
    ]);

    await Store.saveToken('tok-login');
    c.read(authControllerProvider.notifier).sessionExpired();
    await _flush();

    expect(c.read(activeUserIdProvider), isNull);
    expect(Store.readCache(11, 'profile'), isNull);
    expect(Store.readCache(11, 'modules:all'), isNull);
    expect(await Store.readToken(), isNull);
  });

  test('modul: first paint cache lalu refresh jaringan menimpa data', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final modules = _FlakyModuleRepo();
    final c = containerWith(auth: auth, modules: modules);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    await c.read(modulesProvider(null).future);
    expect(modules.listCalls, 1);
    expect(c.read(modulesProvider(null)).value!.stale, isFalse);

    // Instance provider baru (app dibuka ulang): cache langsung tampil.
    final c2 = containerWith(auth: auth, modules: modules);
    await c2.read(authControllerProvider.notifier).restore();
    final first = await c2.read(modulesProvider(null).future);
    expect(first.data.single.title, 'Modul Server');
    expect(first.stale, isFalse);
    await _flush();
    expect(modules.listCalls, 2);
  });

  test('modul: offline memakai cache dan menandai stale', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final modules = _FlakyModuleRepo();
    final c = containerWith(auth: auth, modules: modules);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');
    await c.read(modulesProvider(null).future);

    modules.fail = true;
    final c2 = containerWith(auth: auth, modules: modules);
    await c2.read(authControllerProvider.notifier).restore();
    // Tunggu first paint + background refresh yang gagal.
    final first = await c2.read(modulesProvider(null).future);
    await _flush();
    final settled = c2.read(modulesProvider(null)).value!;

    expect(first.data, hasLength(1));
    expect(settled.stale, isTrue);
    expect(settled.cachedAt, isNotNull);
  });

  test('modul: offline tanpa cache menghasilkan error, bukan data palsu', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final modules = _FlakyModuleRepo()..fail = true;
    final c = containerWith(auth: auth, modules: modules);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    // Error state provider diperiksa lewat listen; retry bawaan Riverpod
    // dimatikan supaya test tidak menunggu.
    final sub = c.listen(modulesProvider(null), (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final state = c.read(modulesProvider(null));
    expect(state.hasError, isTrue);
    expect((state.error! as ApiException).offline, isTrue);
    sub.close();
  });

  test('sim progress dan badge mengikuti server lalu stale saat offline', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final sims = _FakeSimRepo();
    final badges = _FakeBadgeRepo();
    final c = containerWith(auth: auth, sims: sims, badges: badges);
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    final p = await c.read(simulationProgressProvider.future);
    expect(p.data['phishing']!.percent, 100);
    final b = await c.read(badgesProvider.future);
    expect(b.data.map((e) => e.code), ['beginner', 'suhu']);
    expect(b.data.where((e) => e.earned).length, 1);

    sims.fail = true;
    badges.fail = true;
    final c2 = containerWith(auth: auth, sims: sims, badges: badges);
    await c2.read(authControllerProvider.notifier).restore();
    await c2.read(simulationProgressProvider.future);
    await c2.read(badgesProvider.future);
    await _flush();

    expect(c2.read(simulationProgressProvider).value!.stale, isTrue);
    expect(c2.read(badgesProvider).value!.stale, isTrue);
  });

  test('chat tidak dicache ke Hive meski respons sukses', () async {
    final auth = _FakeAuthRepo(const MeResult(user: _userA, progression: _progA));
    final chat = _FakeChatRepo();
    final c = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        chatRepositoryProvider.overrideWithValue(chat),
      ],
    );
    await c.read(authControllerProvider.notifier).login('ALPHA', 'rahasia123');

    final sessions = await c.read(chatSessionsProvider.future);
    expect(sessions, hasLength(1));
    expect(await c.read(chatMessagesProvider(7).future), hasLength(1));
    // Tidak ada key cache chat di Hive.
    expect(Store.readCache(11, 'chat:sessions'), isNull);
    expect(Store.readCache(11, 'chat:messages'), isNull);
    expect(Store.readCache(11, 'chat:session:7'), isNull);
  });

  test('chat tidak memanggil server saat belum login', () async {
    final chat = _FakeChatRepo();
    final c = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          _FakeAuthRepo(const MeResult(user: _userA, progression: _progA)),
        ),
        chatRepositoryProvider.overrideWithValue(chat),
      ],
    );

    expect(await c.read(chatSessionsProvider.future), isEmpty);
    expect(await c.read(chatMessagesProvider(7).future), isEmpty);
    expect(chat.calls, 0);
  });

  test('ApiClient meneruskan offline dan statusCode untuk error jaringan', () async {
    final adapter = FakeAdapter(
      (_) => throw DioException(
        requestOptions: RequestOptions(path: '/modules'),
        type: DioExceptionType.connectionTimeout,
      ),
    );
    final repo = ModuleRepository(
      ApiClient(
        baseUrl: 'http://test',
        readToken: () async => null,
        dio: Dio()..httpClientAdapter = adapter,
      ),
    );

    await expectLater(
      repo.list(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.offline, 'offline', isTrue)
            .having((e) => e.statusCode, 'statusCode', isNull),
      ),
    );
  });
}
