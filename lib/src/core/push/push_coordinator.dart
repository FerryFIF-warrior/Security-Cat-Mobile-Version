import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../router/app_router.dart';
import '../../data/controllers/auth_controller.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/repositories/device_token_repository.dart';
import 'firebase_push_messaging.dart';
import 'push_messaging.dart';

final pushMessagingProvider = Provider<PushMessaging>((ref) {
  final messaging = FirebasePushMessaging();
  ref.onDispose(messaging.dispose);
  return messaging;
});

final deviceTokenRepositoryProvider = Provider<DeviceTokenRepository>(
  (ref) => DeviceTokenRepository(ref.watch(apiClientProvider)),
);

/// Hanya notifikasi badge yang diizinkan membuka route (PRD-07B).
String? pushRouteFor(Map<String, dynamic> data) =>
    data['type'] == 'badge' ? '/profil/badges' : null;

final pushCoordinatorProvider = Provider<PushCoordinator>((ref) {
  final coordinator = PushCoordinator(ref);
  unawaited(coordinator.start());
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

class PushCoordinator {
  PushCoordinator(this._ref);

  final Ref _ref;
  StreamSubscription<PushMessage>? _openedSub;
  StreamSubscription<PushMessage>? _messageSub;
  StreamSubscription<String>? _tokenSub;

  Future<void> start() async {
    final messaging = _ref.read(pushMessagingProvider);
    await messaging.init();
    if (!_ref.mounted) return;
    _openedSub = messaging.onMessageOpenedApp.listen(_handleOpen);
    _messageSub = messaging.onMessage.listen(_handleForeground);
    _tokenSub = messaging.onTokenRefresh.listen(_handleTokenRefresh);
    final initial = await messaging.getInitialMessage();
    if (initial != null && _ref.mounted) _handleOpen(initial);
  }

  Future<void> _handleTokenRefresh(String token) async {
    if (_ref.read(authControllerProvider).value is! AuthAuthenticated) return;
    try {
      await _ref.read(deviceTokenRepositoryProvider).register(token: token);
    } catch (_) {}
  }

  void _handleOpen(PushMessage message) {
    final route = pushRouteFor(message.data);
    if (route == null || !_ref.mounted) return;
    _ref.read(appRouterProvider).go(route);
  }

  void _handleForeground(PushMessage message) {
    if (pushRouteFor(message.data) == null || !_ref.mounted) return;
    _ref.invalidate(badgesProvider);
    _ref.read(authControllerProvider.notifier).refreshProgression();
  }

  Future<void> dispose() async {
    await _openedSub?.cancel();
    await _messageSub?.cancel();
    await _tokenSub?.cancel();
  }
}
