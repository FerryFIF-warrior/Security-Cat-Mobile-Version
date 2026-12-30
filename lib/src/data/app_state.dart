import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models.dart';
import 'seed.dart';

/// Local persistence. Hive keeps theme, onboarding flag and the demo progress;
/// the Sanctum token lives in secure storage (PRD Â§5.1).
class Store {
  static const _boxName = 'security_cat';
  static Box? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  static String? getString(String key) => _box?.get(key) as String?;
  static Map? getMap(String key) => _box?.get(key) as Map?;
  static bool getFlag(String key) => _box?.get(key) as bool? ?? false;
  static Future<void> put(String key, Object? value) async =>
      _box?.put(key, value);
  static Future<void> delete(String key) async => _box?.delete(key);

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

class AppState {
  final Profile profile;
  final List<LearningModule> modules;
  final List<SimInfo> sims;
  final List<BadgeItem> badges;
  final List<ActivityItem> activities;
  bool notifications;

  AppState({
    required this.profile,
    required this.modules,
    required this.sims,
    required this.badges,
    required this.activities,
    this.notifications = true,
  });

  /// New wrapper so Riverpod rebuilds while keeping the same model objects.
  AppState refresh() => AppState(
    profile: profile,
    modules: modules,
    sims: sims,
    badges: badges,
    activities: activities,
    notifications: notifications,
  );

  int get modulesDone => modules.where((m) => m.done).length;
  int get simsDone => sims.where((s) => s.progress >= 100).length;
  int get badgeCount => badges.where((b) => b.earned).length;

  SimInfo sim(String key) => sims.firstWhere(
    (s) => s.key == key,
    orElse: () => sims.first,
  );
}

AppState seedState() => AppState(
  profile: Seed.profile(),
  modules: Seed.modules(),
  sims: Seed.sims(),
  badges: Seed.badges(),
  activities: Seed.activities(),
);

final appStateProvider = NotifierProvider<AppStateController, AppState>(
  AppStateController.new,
);

class AppStateController extends Notifier<AppState> {
  @override
  AppState build() {
    final saved = Store.getMap('app_state');
    if (saved == null) return seedState();
    try {
      return _decode(saved);
    } catch (_) {
      return seedState();
    }
  }

  void _commit(void Function(AppState state) change) {
    final next = state;
    change(next);
    state = next.refresh();
    Store.put('app_state', _encode(state));
  }

  /// Sementara: identitas dari `/me` ditulis ke profil lokal supaya layar lama
  /// tidak menampilkan data seed. Pindah penuh ke API di PRD-04.
  void syncIdentity({
    required String name,
    required String email,
    required int xp,
  }) => _commit((s) {
    s.profile.name = name;
    s.profile.email = email;
    s.profile.totalXp = xp;
  });

  void setNotifications(bool value) => _commit((s) => s.notifications = value);

  // Progres modul dan simulator tidak lagi ditulis lokal: sumbernya API
  // (`module_reads` dan `mobile_simulation_attempts`). XP tidak bertambah dari
  // membaca modul atau menjalankan simulator mobile.
  // Chat juga tidak lagi disimpan di AppState: sumbernya `/chat/*` (PRD-05).

  void clearCache() {
    // shortcut: module content is bundled in this prototype, so only the cache
    // marker is cleared. Move to Hive-box-per-collection when the API ships.
    Store.delete('cache');
  }
}

Map<String, dynamic> _encode(AppState s) => {
  'name': s.profile.name,
  'email': s.profile.email,
  'xp': s.profile.totalXp,
  'notifications': s.notifications,
  'modules': {
    for (final m in s.modules) m.id: {'p': m.readProgress, 'd': m.markedDone},
  },
  'sims': {
    for (final m in s.sims) m.key: {'p': m.progress, 'b': m.best},
  },
  'badges': {
    for (final b in s.badges)
      if (b.earned) b.name: b.earnedOn,
  },
  'activities': [
    for (final a in s.activities.take(20))
      {'t': a.text, 'at': a.time.millisecondsSinceEpoch, 'k': a.kind.name},
  ],
};

AppState _decode(Map<dynamic, dynamic> map) {
  final s = seedState();
  s.profile.name = map['name'] as String? ?? s.profile.name;
  s.profile.email = map['email'] as String? ?? s.profile.email;
  s.profile.totalXp = (map['xp'] as num?)?.toInt() ?? s.profile.totalXp;
  s.notifications = map['notifications'] as bool? ?? true;

  final modules = map['modules'] as Map?;
  if (modules != null) {
    for (final m in s.modules) {
      final saved = modules[m.id] as Map?;
      if (saved == null) continue;
      m.readProgress = (saved['p'] as num?)?.toInt() ?? m.readProgress;
      m.markedDone = saved['d'] as bool? ?? m.markedDone;
    }
  }

  final sims = map['sims'] as Map?;
  if (sims != null) {
    for (final m in s.sims) {
      final saved = sims[m.key] as Map?;
      if (saved == null) continue;
      m.progress = (saved['p'] as num?)?.toInt() ?? m.progress;
      m.best = (saved['b'] as num?)?.toInt() ?? m.best;
    }
  }

  final badges = map['badges'] as Map?;
  if (badges != null) {
    for (final b in s.badges) {
      if (badges.containsKey(b.name)) {
        b.earned = true;
        b.earnedOn = badges[b.name] as String?;
      }
    }
  }

  final activities = map['activities'] as List?;
  if (activities != null && activities.isNotEmpty) {
    s.activities
      ..clear()
      ..addAll(activities.map((raw) {
        final a = raw as Map;
        return ActivityItem(
          text: a['t'] as String? ?? '',
          time: DateTime.fromMillisecondsSinceEpoch(
            (a['at'] as num?)?.toInt() ?? 0,
          ),
          kind: ActivityKind.values.firstWhere(
            (k) => k.name == a['k'],
            orElse: () => ActivityKind.material,
          ),
        );
      }));
  }

  return s;
}
