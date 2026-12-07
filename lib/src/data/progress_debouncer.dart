import 'dart:async';

/// Menahan kiriman progress baca: hanya nilai terakhir yang dikirim, dan tidak
/// pernah menurun. Dipakai `MateriDetailPage` supaya scroll tidak membanjiri API.
class ProgressDebouncer {
  ProgressDebouncer({
    required this.send,
    this.delay = const Duration(milliseconds: 700),
  });

  final Future<void> Function(int percent) send;
  final Duration delay;

  Timer? _timer;
  int _pending = 0;
  int _lastSent = 0;

  int get lastSent => _lastSent;

  void update(int percent) {
    if (percent <= _lastSent) return;
    _pending = percent;
    _timer?.cancel();
    _timer = Timer(delay, flush);
  }

  /// Kirim sekarang (mis. saat halaman ditutup).
  void flush() {
    _timer?.cancel();
    _timer = null;

    final value = _pending;
    if (value <= _lastSent) return;

    _lastSent = value;
    send(value).catchError((Object _) {
      // Gagal kirim: anggap belum terkirim supaya event berikutnya mencoba lagi.
      if (_lastSent == value) _lastSent = 0;
    });
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
