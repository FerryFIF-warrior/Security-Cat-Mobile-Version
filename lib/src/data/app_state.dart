import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/ai_tutor.dart';
import 'models.dart';
import 'seed.dart';

/// Local persistence. Hive keeps theme, onboarding flag and the demo progress;
/// the Sanctum token lives in secure storage (PRD §5.1).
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
  final List<ChatSession> sessions;
  final List<ActivityItem> activities;
  bool notifications;

  AppState({
    required this.profile,
    required this.modules,
    required this.sims,
    required this.badges,
    required this.sessions,
    required this.activities,
    this.notifications = true,
  });

  /// New wrapper so Riverpod rebuilds while keeping the same model objects.
  AppState refresh() => AppState(
    profile: profile,
    modules: modules,
    sims: sims,
    badges: badges,
    sessions: sessions,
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

  ChatSession? session(String id) {
    for (final s in sessions) {
      if (s.id == id) return s;
    }
    return null;
  }
}

AppState seedState() => AppState(
  profile: Seed.profile(),
  modules: Seed.modules(),
  sims: Seed.sims(),
  badges: Seed.badges(),
  sessions: Seed.sessions(),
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
    next.sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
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

  void markRead(String moduleId, int percent) => _commit((s) {
    final m = s.modules.firstWhere((m) => m.id == moduleId);
    if (percent > m.readProgress) m.readProgress = percent;
  });

  void completeModule(String moduleId) => _commit((s) {
    final m = s.modules.firstWhere((m) => m.id == moduleId);
    if (m.markedDone) return;
    m.markedDone = true;
    m.readProgress = 100;
    s.profile.totalXp += 50;
    s.activities.insert(
      0,
      ActivityItem(
        text: 'Materi selesai: ${m.title} · +50 XP',
        time: DateTime.now(),
        kind: ActivityKind.material,
      ),
    );
    if (s.modulesDone >= 3) _earn(s, 'Bookworm');
  });

  void completeSimulation(SimResult result) => _commit((s) {
    final sim = s.sim(result.sim);
    sim.progress = result.correct ? 100 : (sim.progress > 25 ? sim.progress : 25);
    if ((sim.best ?? 0) < result.score) sim.best = result.score;
    s.profile.totalXp += result.xp;
    s.activities.insert(
      0,
      ActivityItem(
        text: 'Simulasi ${sim.title} ${result.correct ? 'selesai' : 'dicoba'} · +${result.xp} XP',
        time: DateTime.now(),
        kind: ActivityKind.simulation,
      ),
    );
    _earn(s, 'Rookie');
    if (result.correct) _earn(s, 'Guardian');
    if (s.sims.where((x) => x.progress > 0).length >= 4) {
      _earn(s, 'Trial Run');
    }
    if (s.badges.where((b) => b.earned && b.name != 'Collector').length ==
        s.badges.where((b) => b.name != 'Collector').length) {
      _earn(s, 'Collector');
    }
  });

  void _earn(AppState s, String name) {
    for (final badge in s.badges) {
      if (badge.name == name && !badge.earned) {
        badge.earned = true;
        badge.earnedOn = '8 November 2026';
      }
    }
  }

  ChatSession newSession() {
    final session = ChatSession(
      id: 's${DateTime.now().millisecondsSinceEpoch}',
      title: 'Chat Baru',
      updatedAt: DateTime.now(),
    );
    state.sessions.insert(0, session);
    _commit((_) {});
    return session;
  }

  void addUserMessage(String sessionId, String text) {
    final prompt = text.trim();
    if (prompt.isEmpty) return;
    final session = state.session(sessionId);
    if (session == null) return;

    session.messages.add(
      ChatMessage(text: prompt, fromUser: true, time: DateTime.now()),
    );
    if (session.title == 'Chat Baru') {
      final words = prompt.split(RegExp(r'\s+')).take(4).join(' ');
      session.title = words.isEmpty ? 'Chat Baru' : words;
    }
    session.updatedAt = DateTime.now();
    _commit((_) {});
  }

  /// Appends the guardrailed assistant reply for the last user message.
  void addReply(String sessionId) {
    final session = state.session(sessionId);
    if (session == null) return;
    String? prompt;
    for (final m in session.messages.reversed) {
      if (m.fromUser) {
        prompt = m.text;
        break;
      }
    }
    if (prompt == null) return;
    final reply = AiTutor.reply(prompt, state.modules);
    session.messages.add(
      ChatMessage(
        text: reply.text,
        fromUser: false,
        time: DateTime.now(),
        sources: reply.sources,
        fallback: reply.fallback,
      ),
    );
    session.updatedAt = DateTime.now();
    _commit((s) {
      s.activities.insert(
        0,
        ActivityItem(
          text: 'Tanya AI: ${session.title}',
          time: DateTime.now(),
          kind: ActivityKind.chat,
        ),
      );
    });
  }

  void setFeedback(String sessionId, int index, int value) {
    final session = state.session(sessionId);
    if (session == null || index >= session.messages.length) return;
    final msg = session.messages[index];
    msg.feedback = msg.feedback == value ? 0 : value;
    _commit((_) {});
  }

  void deleteSession(String sessionId) =>
      _commit((s) => s.sessions.removeWhere((x) => x.id == sessionId));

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
  'sessions': [
    for (final c in s.sessions)
      {
        'id': c.id,
        'title': c.title,
        'platform': c.platform,
        'at': c.updatedAt.millisecondsSinceEpoch,
        'msgs': [
          for (final m in c.messages)
            {
              't': m.text,
              'u': m.fromUser,
              'at': m.time.millisecondsSinceEpoch,
              'f': m.feedback,
              'fb': m.fallback,
              'src': [
                for (final r in m.sources)
                  {'title': r.title, 'ex': r.excerpt, 'id': r.moduleId},
              ],
            },
        ],
      },
  ],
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

  final sessions = map['sessions'] as List?;
  if (sessions != null && sessions.isNotEmpty) {
    s.sessions
      ..clear()
      ..addAll(sessions.map((raw) {
        final c = raw as Map;
        return ChatSession(
          id: c['id'] as String,
          title: c['title'] as String? ?? 'Chat',
          platform: c['platform'] as String? ?? 'mobile',
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            (c['at'] as num).toInt(),
          ),
          messages: [
            for (final m in (c['msgs'] as List? ?? []))
              ChatMessage(
                text: (m as Map)['t'] as String? ?? '',
                fromUser: m['u'] as bool? ?? false,
                time: DateTime.fromMillisecondsSinceEpoch(
                  (m['at'] as num?)?.toInt() ?? 0,
                ),
                feedback: (m['f'] as num?)?.toInt() ?? 0,
                fallback: m['fb'] as bool? ?? false,
                sources: [
                  for (final r in (m['src'] as List? ?? []))
                    SourceRef(
                      title: (r as Map)['title'] as String? ?? '',
                      excerpt: r['ex'] as String? ?? '',
                      moduleId: r['id'] as String? ?? '',
                    ),
                ],
              ),
          ],
        );
      }));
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

  s.sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return s;
}
