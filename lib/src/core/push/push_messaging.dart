class PushMessage {
  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  const PushMessage({this.title, this.body, this.data = const {}});
}

abstract class PushMessaging {
  Future<void> init();
  Future<String?> getToken();

  /// Null bila FCM belum dikonfigurasi (dry-run).
  Stream<PushMessage> get onMessageOpenedApp;
  Stream<PushMessage> get onMessage;
  Stream<String> get onTokenRefresh;
  Future<PushMessage?> getInitialMessage();
}
