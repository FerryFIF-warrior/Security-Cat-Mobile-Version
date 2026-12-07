import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/api/api_exception.dart';
import 'package:security_cat_mobile/src/data/app_state.dart';
import 'package:security_cat_mobile/src/data/controllers/auth_controller.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(Store.clearToken);

  test('login menyimpan token dan menjadi Authenticated', () async {
    final repo = FakeAuthRepository();
    final container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );

    await container
        .read(authControllerProvider.notifier)
        .login('NAMA01', 'rahasia123');

    expect(
      container.read(authControllerProvider).value,
      isA<AuthAuthenticated>(),
    );
    expect(await Store.readToken(), 'tok-login');
    expect(repo.lastIdentifier, 'NAMA01');
  });

  test('login gagal tetap Unauthenticated dan melempar error', () async {
    final repo = FakeAuthRepository()
      ..failure = const ApiException(
        'Email atau password salah.',
        fieldErrors: {'identifier': 'Email atau password salah.'},
      );
    final container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );

    await expectLater(
      container.read(authControllerProvider.notifier).login('NAMA01', 'salah'),
      throwsA(isA<ApiException>()),
    );

    final state = container.read(authControllerProvider).value;
    expect(state, isA<AuthUnauthenticated>());
    expect(
      (state as AuthUnauthenticated).message,
      'Email atau password salah.',
    );
    expect(await Store.readToken(), isNull);
  });

  test('logout memanggil server dan menghapus token', () async {
    final repo = FakeAuthRepository();
    final container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );

    await container
        .read(authControllerProvider.notifier)
        .login('NAMA01', 'rahasia123');
    await container.read(authControllerProvider.notifier).logout();

    expect(repo.loggedOut, isTrue);
    expect(await Store.readToken(), isNull);
    expect(
      container.read(authControllerProvider).value,
      isA<AuthUnauthenticated>(),
    );
  });

  test('restore tanpa token langsung Unauthenticated', () async {
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );

    await container.read(authControllerProvider.notifier).restore();

    expect(
      container.read(authControllerProvider).value,
      isA<AuthUnauthenticated>(),
    );
  });

  test('restore dengan token memakai /me', () async {
    await Store.saveToken('tok-tersimpan');
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );

    await container.read(authControllerProvider.notifier).restore();

    final state = container.read(authControllerProvider).value;
    expect(state, isA<AuthAuthenticated>());
    expect((state as AuthAuthenticated).user.callsign, 'NAMA01');
    expect(state.progression.xp, 55);
  });
}
