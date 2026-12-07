import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/data/controllers/auth_controller.dart';
import 'package:security_cat_mobile/src/ui/screens/login_page.dart';
import 'package:security_cat_mobile/src/ui/widgets/clay_widgets.dart';

import 'support/fakes.dart';

/// Controller tanpa secure storage: FFI secure storage tidak selesai di fake async.
class _TestAuthController extends AuthController {
  _TestAuthController(this.repo);

  final FakeAuthRepository repo;

  @override
  Future<AuthState> build() async => const AuthUnauthenticated();

  @override
  Future<void> login(String identifier, String password) async {
    state = const AsyncLoading();
    final result = await repo.login(identifier: identifier, password: password);
    state = AsyncData(AuthAuthenticated(result.user, testProgression));
  }
}

Widget _app(FakeAuthRepository repo) => ProviderScope(
  overrides: [
    authControllerProvider.overrideWith(() => _TestAuthController(repo)),
  ],
  child: const MaterialApp(home: LoginPage()),
);

void main() {
  testWidgets('submit kosong menampilkan error dan tidak memanggil API', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await tester.pumpWidget(_app(repo));

    final button = find.widgetWithText(ClayButton, 'MASUK');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.textContaining('WAJIB DIISI'), findsWidgets);
    expect(repo.loginCalls, 0);
  });

  testWidgets('submit valid memanggil repository login', (tester) async {
    final repo = FakeAuthRepository();
    await tester.pumpWidget(_app(repo));

    await tester.enterText(find.byType(TextField).at(0), 'NAMA01');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');

    final button = find.widgetWithText(ClayButton, 'MASUK');
    await tester.ensureVisible(button);
    await tester.tap(button);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(repo.loginCalls, 1);
    expect(repo.lastIdentifier, 'NAMA01');
    expect(find.byType(TypingDots), findsNothing);
  });
}
