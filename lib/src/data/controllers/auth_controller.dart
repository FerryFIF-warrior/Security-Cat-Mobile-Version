import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../../core/api/api_exception.dart';
import '../../core/push/push_coordinator.dart';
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

  /// True bila berasal dari cache `/me` karena server tidak terjangkau.
  final bool stale;
  final DateTime? cachedAt;

  const AuthAuthenticated(
    this.user,
    this.progression, {
    this.stale = false,
    this.cachedAt,
  });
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

/// ID user aktif; provider data/cache memakainya sebagai namespace.
final activeUserIdProvider = Provider<int?>((ref) {
  final auth = ref.watch(authControllerProvider).value;
  return auth is AuthAuthenticated ? auth.user.id : null;
});

class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async => const AuthUnknown();

  /// Boot: validasi token tersimpan lewat `/me`. Offline + cache profil →
  /// masuk dengan data terakhir yang ditandai basi (PRD-06).
  Future<void> restore() async {
    if (!await Store.hasToken()) {
      state = const AsyncData(AuthUnauthenticated());
      return;
    }
    state = const AsyncLoading();
    try {
      await _authenticate(await _repo.me());
    } on ApiException catch (error) {
      if (error.offline) {
        final cached = _readProfile();
        if (cached != null) {
          state = AsyncData(
            AuthAuthenticated(
              cached.$1.user,
              cached.$1.progression,
              stale: true,
              cachedAt: cached.$2,
            ),
          );
          return;
        }
      }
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
      await _authenticate(await _repo.me());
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
      await _authenticate(await _repo.me());
    } on ApiException catch (error) {
      state = AsyncData(AuthUnauthenticated(message: error.message));
      rethrow;
    }
  }

  /// Revoke token (best effort) → hapus token → hapus cache user → reset state.
  Future<void> logout() async {
    final active = _activeUserId();
    await _unregisterPushToken();
    // Revoke dulu selagi token masih ada; kegagalan jaringan/4xx diabaikan
    // supaya sesi lokal tetap bersih (PRD-06 §5.4).
    try {
      await _repo.logout();
    } catch (_) {}
    await Store.clearToken();
    if (active != null) await Store.clearUserData(active);
    await Store.clearLastUserId();
    state = const AsyncData(AuthUnauthenticated());
  }

  /// Dipanggil ApiClient saat server menolak token (401).
  void sessionExpired() {
    final active = _activeUserId() ?? Store.lastUserId;
    if (active != null) Store.clearUserData(active);
    Store.clearLastUserId();
    Store.clearToken();
    state = const AsyncData(
      AuthUnauthenticated(message: 'Sesi berakhir. Silakan login lagi.'),
    );
  }

  /// Ambil ulang progression dari server tanpa mengubah status login.
  /// Dipakai layar yang butuh XP terbaru (mis. hasil simulator).
  Future<void> refreshProgression() async {
    final current = state.value;
    if (current is! AuthAuthenticated) return;
    try {
      await _authenticate(await _repo.me());
    } on ApiException {
      // Jaringan bermasalah: biarkan nilai terakhir, jangan logout.
    }
  }

  int? _activeUserId() {
    final current = state.value;
    return current is AuthAuthenticated ? current.user.id : null;
  }

  (MeResult, DateTime)? _readProfile() {
    final id = _activeUserId() ?? Store.lastUserId;
    if (id == null) return null;
    final entry = Store.readCache(id, 'profile');
    if (entry == null || entry.payload is! Map) return null;
    try {
      return (
        MeResult.fromJson(Map<String, dynamic>.from(entry.payload as Map)),
        entry.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _authenticate(MeResult result) async {
    final id = result.user.id;
    final previous = Store.lastUserId;
    if (previous != null && previous != id) {
      await Store.clearUserData(previous);
    }
    await Store.setLastUserId(id);
    await Store.writeCache(id, 'profile', result.toJson());
    state = AsyncData(AuthAuthenticated(result.user, result.progression));
    unawaited(_syncPushToken());
  }

  Future<void> _syncPushToken() async {
    try {
      final messaging = ref.read(pushMessagingProvider);
      await messaging.init();
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return;
      await ref.read(deviceTokenRepositoryProvider).register(token: token);
    } catch (_) {}
  }

  Future<void> _unregisterPushToken() async {
    try {
      final messaging = ref.read(pushMessagingProvider);
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return;
      await ref.read(deviceTokenRepositoryProvider).unregister(token);
    } catch (_) {}
  }
}
