import 'package:flutter_test/flutter_test.dart';
import 'package:security_cat_mobile/src/data/progress_debouncer.dart';

/// Delay kecil tapi bukan nol supaya Timer benar-benar dijadwalkan.
const _tick = Duration(milliseconds: 5);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 40));

void main() {
  test('20 event scroll hanya mengirim nilai terakhir', () async {
    final sent = <int>[];
    final debouncer = ProgressDebouncer(
      send: (percent) async => sent.add(percent),
      delay: _tick,
    );

    for (var i = 1; i <= 20; i++) {
      debouncer.update(i);
    }
    await _settle();

    expect(sent, [20]);
    expect(debouncer.lastSent, 20);
    debouncer.dispose();
  });

  test('nilai yang lebih kecil tidak dikirim', () async {
    final sent = <int>[];
    final debouncer = ProgressDebouncer(
      send: (percent) async => sent.add(percent),
      delay: _tick,
    );

    debouncer.update(50);
    await _settle();
    debouncer.update(30);
    await _settle();

    expect(sent, [50]);
    debouncer.dispose();
  });

  test('flush mengirim nilai tertunda saat halaman ditutup', () async {
    final sent = <int>[];
    final debouncer = ProgressDebouncer(
      send: (percent) async => sent.add(percent),
      delay: const Duration(seconds: 5),
    );

    debouncer.update(70);
    expect(sent, isEmpty);
    debouncer.flush();
    await _settle();

    expect(sent, [70]);
    debouncer.dispose();
  });

  test('gagal kirim tidak menandai progres tersimpan', () async {
    var attempts = 0;
    final debouncer = ProgressDebouncer(
      send: (percent) async {
        attempts++;
        if (attempts == 1) throw Exception('offline');
      },
      delay: _tick,
    );

    debouncer.update(40);
    await _settle();
    expect(attempts, 1);
    expect(debouncer.lastSent, 0);

    // Event scroll berikutnya mencoba lagi dengan nilai yang sama.
    debouncer.update(40);
    await _settle();

    expect(attempts, 2);
    expect(debouncer.lastSent, 40);
    debouncer.dispose();
  });
}
