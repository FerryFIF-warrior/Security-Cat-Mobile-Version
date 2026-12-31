import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'push_config.dart';
import 'push_messaging.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {}

class FirebasePushMessaging implements PushMessaging {
  FirebaseMessaging? _messaging;
  bool _ready = false;
  StreamSubscription<RemoteMessage>? _openedSub;
  StreamSubscription<RemoteMessage>? _messageSub;
  final _opened = StreamController<PushMessage>.broadcast();
  final _message = StreamController<PushMessage>.broadcast();

  @override
  Future<void> init() async {
    if (_ready || !PushConfig.configured) return;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: PushConfig.apiKey,
        appId: PushConfig.appId,
        messagingSenderId: PushConfig.senderId,
        projectId: PushConfig.projectId,
      ),
    );
    final messaging = FirebaseMessaging.instance;
    _messaging = messaging;
    await messaging.requestPermission();
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(
      (m) => _opened.add(_map(m)),
    );
    _messageSub = FirebaseMessaging.onMessage.listen((m) => _message.add(_map(m)));
    _ready = true;
  }

  PushMessage _map(RemoteMessage m) => PushMessage(
    title: m.notification?.title,
    body: m.notification?.body,
    data: Map<String, dynamic>.from(m.data),
  );

  @override
  Future<String?> getToken() async {
    if (!PushConfig.configured) return null;
    await init();
    try {
      // ignore: deprecated_member_use
      return await _messaging!.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PushMessage?> getInitialMessage() async {
    if (!PushConfig.configured) return null;
    await init();
    try {
      final m = await _messaging!.getInitialMessage();
      return m == null ? null : _map(m);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<PushMessage> get onMessageOpenedApp => _opened.stream;

  @override
  Stream<PushMessage> get onMessage => _message.stream;

  @override
  Stream<String> get onTokenRefresh =>
      // ignore: deprecated_member_use
      _messaging?.onTokenRefresh ?? const Stream.empty();

  Future<void> dispose() async {
    await _openedSub?.cancel();
    await _messageSub?.cancel();
    await _opened.close();
    await _message.close();
  }
}
