import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'cache.dart';

/// Local persistence. Hive keeps device prefs (`theme_mode`, `onboarded`,
/// `notifications`) and the per-user API cache; the Sanctum token lives in
/// secure storage (PRD-06 §5.1). Data user selalu ber-namespace `user:{id}:*`.
class Store {
  static const _boxName = 'security_cat';
  static const _cachePrefix = 'user:';
  static const _lastUserKey = 'last_user_id';
  static Box? _box;

  /// `path` hanya untuk test (Hive.init biasa); app memakai `initFlutter()`.
  static Future<void> init({String? path}) async {
    if (path != null) {
      Hive.init(path);
    } else {
      await Hive.initFlutter();
    }
    _box = await Hive.openBox(_boxName);
    // State demo prototipe lama; tidak dipakai lagi sejak PRD-06.
    await _box?.delete('app_state');
  }

  static String? getString(String key) => _box?.get(key) as String?;
  static bool getFlag(String key) => _box?.get(key) as bool? ?? false;
  static bool getBool(String key, {required bool fallback}) =>
      _box?.get(key) as bool? ?? fallback;
  static Future<void> put(String key, Object? value) async =>
      _box?.put(key, value);
  static Future<void> delete(String key) async => _box?.delete(key);

  static int? get lastUserId => (_box?.get(_lastUserKey) as num?)?.toInt();
  static Future<void> setLastUserId(int id) async =>
      _box?.put(_lastUserKey, id);
  static Future<void> clearLastUserId() async => _box?.delete(_lastUserKey);

  static String cacheKey(int userId, String domain) =>
      '$_cachePrefix$userId:$domain';

  static Future<void> writeCache(
    int userId,
    String domain,
    Object? payload,
  ) async {
    final box = _box;
    if (box == null) return;
    await box.put(cacheKey(userId, domain), {
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'payload': jsonEncode(payload),
    });
  }

  static CacheEntry? readCache(int userId, String domain) {
    final raw = _box?.get(cacheKey(userId, domain));
    if (raw is! Map) return null;
    final at = DateTime.tryParse('${raw['cached_at'] ?? ''}');
    final payload = raw['payload'];
    if (at == null || payload is! String) return null;
    try {
      return CacheEntry(at, jsonDecode(payload));
    } catch (_) {
      return null;
    }
  }

  /// Hapus semua cache milik satu user (dipakai logout/401/akun berganti).
  static Future<void> clearUserData(int userId) async {
    final box = _box;
    if (box == null) return;
    final prefix = cacheKey(userId, '');
    final keys = box.keys
        .whereType<String>()
        .where((key) => key.startsWith(prefix))
        .toList();
    for (final key in keys) {
      await box.delete(key);
    }
  }

  /// Hapus seluruh cache user; preferensi perangkat dan token aman.
  static Future<void> clearAllCache() async {
    final box = _box;
    if (box == null) return;
    final keys = box.keys
        .whereType<String>()
        .where((key) => key.startsWith(_cachePrefix))
        .toList();
    for (final key in keys) {
      await box.delete(key);
    }
    await box.delete(_lastUserKey);
  }

  static const _secure = FlutterSecureStorage();
  static String? _token;

  static Future<void> saveToken(String token) async {
    _token = token;
    try {
      await _secure.write(key: 'access_token', value: token);
    } catch (_) {
      // shortcut: web/dev tanpa secure storage, sesi hanya bertahan di memori
      // sampai app ditutup. Ganti saat target rilis web.
    }
  }

  static Future<String?> readToken() async {
    if (_token != null) return _token;
    try {
      return _token = await _secure.read(key: 'access_token');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hasToken() async => await readToken() != null;

  static Future<void> clearToken() async {
    _token = null;
    try {
      await _secure.delete(key: 'access_token');
    } catch (_) {}
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => Store.getString('theme_mode') == 'dark'
      ? ThemeMode.dark
      : ThemeMode.light;

  void setMode(ThemeMode mode) {
    state = mode;
    Store.put('theme_mode', mode == ThemeMode.dark ? 'dark' : 'light');
  }
}

/// Preferensi notifikasi device-local (PRD-06 §5.3), bukan data akun.
final notificationsProvider = NotifierProvider<NotificationsController, bool>(
  NotificationsController.new,
);

class NotificationsController extends Notifier<bool> {
  @override
  bool build() => Store.getBool('notifications', fallback: true);

  void set(bool value) {
    state = value;
    Store.put('notifications', value);
  }
}
