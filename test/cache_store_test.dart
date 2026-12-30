import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:security_cat_mobile/src/data/app_state.dart';
import 'package:security_cat_mobile/src/data/cache.dart';


void main() {
  late Directory temp;

  setUpAll(() async {
    temp = Directory.systemTemp.createTempSync('security_cat_store_test');
    await Store.init(path: temp.path);
  });

  tearDownAll(() async {
    await Store.clearAllCache();
    await Store.clearToken();
    await Hive.close();
    temp.deleteSync(recursive: true);
  });

  setUp(() async {
    await Store.clearAllCache();
    await Store.clearLastUserId();
    await Store.clearToken();
  });

  test('cache ditulis per user dengan metadata cached_at', () async {
    await Store.writeCache(1, 'modules:all', [
      {'id': 1, 'title': 'Phishing'},
    ]);

    final entry = Store.readCache(1, 'modules:all');
    expect(entry, isA<CacheEntry>());
    expect(entry!.cachedAt.isUtc, isTrue);
    expect((entry.payload as List).single, {'id': 1, 'title': 'Phishing'});
    // User lain tidak melihat cache yang sama.
    expect(Store.readCache(2, 'modules:all'), isNull);
  });

  test('payload cache rusak dibaca sebagai null, bukan crash', () async {
    await Store.put(Store.cacheKey(1, 'rusak'), {
      'cached_at': '2026-12-07T00:00:00Z',
      'payload': '{bukan json',
    });

    expect(Store.readCache(1, 'rusak'), isNull);
  });

  test('clearUserData hanya menghapus key milik user tersebut', () async {
    await Store.writeCache(1, 'modules', [1]);
    await Store.writeCache(1, 'profile', {'xp': 10});
    await Store.writeCache(2, 'modules', [2]);
    await Store.put('theme_mode', 'dark');

    await Store.clearUserData(1);

    expect(Store.readCache(1, 'modules'), isNull);
    expect(Store.readCache(1, 'profile'), isNull);
    expect(Store.readCache(2, 'modules'), isNotNull);
    expect(Store.getString('theme_mode'), 'dark');
  });

  test('clearAllCache tidak menghapus preferensi perangkat atau token', () async {
    await Store.writeCache(1, 'modules', [1]);
    await Store.writeCache(2, 'badges', []);
    await Store.setLastUserId(2);
    await Store.saveToken('tok-aman');
    await Store.put('theme_mode', 'dark');
    await Store.put('onboarded', true);

    await Store.clearAllCache();

    expect(Store.readCache(1, 'modules'), isNull);
    expect(Store.readCache(2, 'badges'), isNull);
    expect(Store.lastUserId, isNull);
    expect(Store.getString('theme_mode'), 'dark');
    expect(Store.getFlag('onboarded'), isTrue);
    expect(await Store.readToken(), 'tok-aman');
  });

  test('preferensi notifikasi tersimpan di perangkat, default aktif', () async {
    final container = ProviderContainer.test();
    expect(container.read(notificationsProvider), isTrue);
    container.read(notificationsProvider.notifier).set(false);
    expect(container.read(notificationsProvider), isFalse);
    expect(Store.getBool('notifications', fallback: true), isFalse);
  });
}
