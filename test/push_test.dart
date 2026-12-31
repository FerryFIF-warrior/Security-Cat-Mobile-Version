import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/core/push/push_coordinator.dart';
import 'package:security_cat_mobile/src/core/push/push_messaging.dart';
import 'package:security_cat_mobile/src/data/controllers/auth_controller.dart';
import 'package:security_cat_mobile/src/data/repositories/device_token_repository.dart';

import 'support/fakes.dart';

class _FakePush implements PushMessaging {
  String? token = 'fcm:test';
  final opened = StreamController<PushMessage>.broadcast();
  final messages = StreamController<PushMessage>.broadcast();
  final refreshes = StreamController<String>.broadcast();
  int initCalls = 0;

  @override
  Future<void> init() async => initCalls++;

  @override
  Future<String?> getToken() async => token;

  @override
  Future<PushMessage?> getInitialMessage() async => null;

  @override
  Stream<PushMessage> get onMessage => messages.stream;

  @override
  Stream<PushMessage> get onMessageOpenedApp => opened.stream;

  @override
  Stream<String> get onTokenRefresh => refreshes.stream;
}

class _FakeTokenRepo implements DeviceTokenRepository {
  final List<String> registered = [];
  final List<String> unregistered = [];

  @override
  Future<void> register({
    required String token,
    String platform = 'android',
  }) async {
    registered.add(token);
  }

  @override
  Future<void> unregister(String token) async {
    unregistered.add(token);
  }
}

Future<void> _flush() =>
    Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  test('pushRouteFor hanya mengizinkan notifikasi badge', () {
    expect(pushRouteFor({'type': 'badge'}), '/profil/badges');
    expect(pushRouteFor({'type': 'chat', 'route': '/ai'}), isNull);
    expect(pushRouteFor(const {}), isNull);
  });

  test('login mendaftarkan token FCM dan logout mencabutnya', () async {
    final push = _FakePush();
    final tokens = _FakeTokenRepo();
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        pushMessagingProvider.overrideWithValue(push),
        deviceTokenRepositoryProvider.overrideWithValue(tokens),
      ],
    );

    await container
        .read(authControllerProvider.notifier)
        .login('NAMA01', 'rahasia123');
    await _flush();
    expect(tokens.registered, ['fcm:test']);

    await container.read(authControllerProvider.notifier).logout();
    expect(tokens.unregistered, ['fcm:test']);
  });

  test('token sync tidak gagal saat FCM dry-run (token null)', () async {
    final push = _FakePush()..token = null;
    final tokens = _FakeTokenRepo();
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        pushMessagingProvider.overrideWithValue(push),
        deviceTokenRepositoryProvider.overrideWithValue(tokens),
      ],
    );

    await container
        .read(authControllerProvider.notifier)
        .login('NAMA01', 'rahasia123');
    await container.read(authControllerProvider.notifier).logout();
    await _flush();

    expect(tokens.registered, isEmpty);
    expect(tokens.unregistered, isEmpty);
  });
}
