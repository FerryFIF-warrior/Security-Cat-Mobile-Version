import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../../core/api/api_exception.dart';
import '../app_state.dart';
import '../models/auth_result.dart';
import '../models/progression.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

sealed class AuthState {
  const AuthState();
}

class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class AuthUnauthenticated extends AuthState {
  final String? message;
  const AuthUnauthenticated({this.message});
}

class AuthAuthenticated extends AuthState {
  final User user;
  final Progression progression;
  const AuthAuthenticated(this.user, this.progression);
}

/// Jangan baca `authRepositoryProvider` di sini: `apiClientProvider` memanggil
/// balik controller lewat `sessionExpired`, jadi build harus tetap kosong.
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: ApiConfig.baseUrl,
    readToken: Store.readToken,
    clearToken: () async {
      await Store.clearToken();
      ref.read(authControllerProvider.notifier).sessionExpired();
    },
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async => const AuthUnknown();

  /// Boot: validasi token tersimpan lewat `/me`.
  Future<void> restore() async {
    if (!await Store.hasToken()) {
      state = const AsyncData(AuthUnauthenticated());
      return;
    }
    state = const AsyncLoading();
    try {
      _authenticate(await _repo.me());
    } on ApiException catch (error) {
      state = AsyncData(AuthUnauthenticated(message: error.message));
    }
  }

  Future<void> login(String identifier, String password) async {
    state = const AsyncLoading();
    try {
      final result = await _repo.login(
        identifier: identifier,
        password: password,
      );
      await Store.saveToken(result.token);
      _authenticate(await _repo.me());
    } on ApiException catch (error) {
      state = AsyncData(AuthUnauthenticated(message: error.message));
      rethrow;
    }
  }

  Future<void> register({
    required String callsign,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    state = const AsyncLoading();
    try {
      final result = await _repo.register(
        callsign: callsign,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      await Store.saveToken(result.token);
      _authenticate(await _repo.me());
    } on ApiException catch (error) {
      state = AsyncData(AuthUnauthenticated(message: error.message));
      rethrow;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    await Store.clearToken();
    state = const AsyncData(AuthUnauthenticated());
  }

  /// Dipanggil ApiClient saat server menolak token (401).
  void sessionExpired() {
    state = const AsyncData(
      AuthUnauthenticated(message: 'Sesi berakhir. Silakan login lagi.'),
    );
  }

  /// Ambil ulang progression dari server tanpa mengubah status login.
  /// Dipakai layar yang butuh XP terbaru (mis. hasil simulator).
  Future<void> refreshProgression() async {
    try {
      _authenticate(await _repo.me());
    } on ApiException {
      // Jaringan bermasalah: biarkan nilai terakhir, jangan logout.
    }
  }

  void _authenticate(MeResult result) {
    state = AsyncData(AuthAuthenticated(result.user, result.progression));
    // Sementara: layar lama masih membaca AppState. Sumber XP tetap server.
    ref
        .read(appStateProvider.notifier)
        .syncIdentity(
          name: result.user.callsign,
          email: result.user.email,
          xp: result.progression.xp,
        );
  }
}
