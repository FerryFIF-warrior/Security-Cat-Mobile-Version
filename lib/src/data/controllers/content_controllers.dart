import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../app_state.dart';
import '../cache.dart';
import '../models.dart';
import '../repositories/badge_repository.dart';
import '../repositories/module_repository.dart';
import '../repositories/simulation_repository.dart';
import 'auth_controller.dart';

final moduleRepositoryProvider = Provider<ModuleRepository>(
  (ref) => ModuleRepository(ref.watch(apiClientProvider)),
);

final simulationRepositoryProvider = Provider<SimulationRepository>(
  (ref) => SimulationRepository(ref.watch(apiClientProvider)),
);

final badgeRepositoryProvider = Provider<BadgeRepository>(
  (ref) => BadgeRepository(ref.watch(apiClientProvider)),
);

int _requireUserId(Ref ref) {
  final id = ref.watch(activeUserIdProvider);
  if (id == null) {
    throw const ApiException(
      'Sesi berakhir. Silakan login lagi.',
      sessionExpired: true,
    );
  }
  return id;
}

Cached<T>? _readCached<T>(
  int userId,
  String domain,
  T Function(Object? payload) decode,
) {
  final entry = Store.readCache(userId, domain);
  if (entry == null) return null;
  try {
    return Cached(decode(entry.payload), entry.cachedAt);
  } catch (_) {
    return null;
  }
}

List<Map<String, dynamic>> _encodeModules(List<LearningModule> list) => [
  for (final module in list) module.toJson(),
];

List<LearningModule> _decodeModules(Object? payload) => [
  for (final raw in payload as List)
    if (raw is Map) LearningModule.fromCache(Map<String, dynamic>.from(raw)),
];

Map<String, dynamic> _encodeSimProgress(
  Map<String, SimulationProgress> map,
) => {for (final entry in map.entries) entry.key: entry.value.toJson()};

Map<String, SimulationProgress> _decodeSimProgress(Object? payload) => {
  for (final entry in (payload as Map).entries)
    if (entry.value is Map)
      '${entry.key}': SimulationProgress.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      ),
};

List<Map<String, dynamic>> _encodeBadges(List<BadgeItem> list) => [
  for (final badge in list) badge.toJson(),
];

List<BadgeItem> _decodeBadges(Object? payload) => [
  for (final raw in payload as List)
    if (raw is Map) BadgeItem.fromJson(Map<String, dynamic>.from(raw)),
];

/// Modul terakhir dari server untuk fallback chat offline (bukan seed).
List<LearningModule> cachedModulesForOffline(int? userId) {
  if (userId == null) return const [];
  return _readCached(userId, 'modules:all', _decodeModules)?.data ?? const [];
}

/// Daftar modul dari server; filter difficulty dikirim ke server.
final modulesProvider =
    AsyncNotifierProvider.family<
      ModulesController,
      Cached<List<LearningModule>>,
      Difficulty?
    >(ModulesController.new);

class ModulesController extends AsyncNotifier<Cached<List<LearningModule>>> {
  ModulesController(this.difficulty);

  final Difficulty? difficulty;

  String get _domain => difficulty == null
      ? 'modules:all'
      : 'modules:${difficulty!.key}';

  @override
  Future<Cached<List<LearningModule>>> build() async {
    final userId = _requireUserId(ref);
    final cached = _readCached(userId, _domain, _decodeModules);
    if (cached != null) {
      Future<void>(() => _refresh(userId, quiet: true, fallback: cached));
      return cached;
    }
    return _fetch(userId);
  }

  Future<Cached<List<LearningModule>>> _fetch(int userId) async {
    final list = await ref
        .read(moduleRepositoryProvider)
        .list(difficulty: difficulty);
    await Store.writeCache(userId, _domain, _encodeModules(list));
    return Cached(list, DateTime.now());
  }

  /// Coba ulang jaringan tanpa menghapus first paint cache.
  Future<void> reload() async {
    final userId = ref.read(activeUserIdProvider);
    if (userId == null) return;
    await _refresh(userId, quiet: false);
  }

  Future<void> _refresh(
    int userId, {
    required bool quiet,
    Cached<List<LearningModule>>? fallback,
  }) async {
    if (!ref.mounted) return;
    try {
      final next = await _fetch(userId);
      if (!ref.mounted) return;
      state = AsyncData(next);
    } catch (error) {
      if (!ref.mounted) return;
      final cached =
          fallback ?? _readCached(userId, _domain, _decodeModules);
      if (cached != null) {
        state = AsyncData(cached.asStale());
        return;
      }
      if (!quiet) state = AsyncError(error, StackTrace.current);
    }
  }
}

final moduleDetailProvider =
    AsyncNotifierProvider.family<
      ModuleDetailController,
      Cached<LearningModule>,
      int
    >(ModuleDetailController.new);

class ModuleDetailController extends AsyncNotifier<Cached<LearningModule>> {
  ModuleDetailController(this.moduleId);

  final int moduleId;

  String get _domain => 'module:$moduleId';

  @override
  Future<Cached<LearningModule>> build() async {
    final userId = _requireUserId(ref);
    final cached = _readCached(
      userId,
      _domain,
      (payload) => LearningModule.fromCache(
        Map<String, dynamic>.from(payload as Map),
      ),
    );
    if (cached != null) {
      Future<void>(() => _refresh(userId, quiet: true, fallback: cached));
      return cached;
    }
    return _fetch(userId);
  }

  Future<Cached<LearningModule>> _fetch(int userId) async {
    final module = await ref.read(moduleRepositoryProvider).detail(moduleId);
    await Store.writeCache(userId, _domain, module.toJson());
    return Cached(module, DateTime.now());
  }

  Future<void> reload() async {
    final userId = ref.read(activeUserIdProvider);
    if (userId == null) return;
    await _refresh(userId, quiet: false);
  }

  Future<void> _refresh(
    int userId, {
    required bool quiet,
    Cached<LearningModule>? fallback,
  }) async {
    if (!ref.mounted) return;
    try {
      final next = await _fetch(userId);
      if (!ref.mounted) return;
      state = AsyncData(next);
    } catch (error) {
      if (!ref.mounted) return;
      final cached =
          fallback ??
          _readCached(
            userId,
            _domain,
            (payload) => LearningModule.fromCache(
              Map<String, dynamic>.from(payload as Map),
            ),
          );
      if (cached != null) {
        state = AsyncData(cached.asStale());
        return;
      }
      if (!quiet) state = AsyncError(error, StackTrace.current);
    }
  }
}

/// Progres simulator mobile (bukan floor web).
final simulationProgressProvider =
    AsyncNotifierProvider<
      SimulationProgressController,
      Cached<Map<String, SimulationProgress>>
    >(SimulationProgressController.new);

class SimulationProgressController
    extends AsyncNotifier<Cached<Map<String, SimulationProgress>>> {
  static const _domain = 'sim-progress';

  @override
  Future<Cached<Map<String, SimulationProgress>>> build() async {
    final userId = _requireUserId(ref);
    final cached = _readCached(userId, _domain, _decodeSimProgress);
    if (cached != null) {
      Future<void>(() => _refresh(userId, quiet: true, fallback: cached));
      return cached;
    }
    return _fetch(userId);
  }

  Future<Cached<Map<String, SimulationProgress>>> _fetch(int userId) async {
    final map = await ref.read(simulationRepositoryProvider).progress();
    await Store.writeCache(userId, _domain, _encodeSimProgress(map));
    return Cached(map, DateTime.now());
  }

  Future<void> reload() async {
    final userId = ref.read(activeUserIdProvider);
    if (userId == null) return;
    await _refresh(userId, quiet: false);
  }

  Future<void> _refresh(
    int userId, {
    required bool quiet,
    Cached<Map<String, SimulationProgress>>? fallback,
  }) async {
    if (!ref.mounted) return;
    try {
      final next = await _fetch(userId);
      if (!ref.mounted) return;
      state = AsyncData(next);
    } catch (error) {
      if (!ref.mounted) return;
      final cached =
          fallback ?? _readCached(userId, _domain, _decodeSimProgress);
      if (cached != null) {
        state = AsyncData(cached.asStale());
        return;
      }
      if (!quiet) state = AsyncError(error, StackTrace.current);
    }
  }
}

/// Badge web (`beginner`, `suhu`) dari server.
final badgesProvider =
    AsyncNotifierProvider<BadgesController, Cached<List<BadgeItem>>>(
      BadgesController.new,
    );

class BadgesController extends AsyncNotifier<Cached<List<BadgeItem>>> {
  static const _domain = 'badges';

  @override
  Future<Cached<List<BadgeItem>>> build() async {
    final userId = _requireUserId(ref);
    final cached = _readCached(userId, _domain, _decodeBadges);
    if (cached != null) {
      Future<void>(() => _refresh(userId, quiet: true, fallback: cached));
      return cached;
    }
    return _fetch(userId);
  }

  Future<Cached<List<BadgeItem>>> _fetch(int userId) async {
    final list = await ref.read(badgeRepositoryProvider).list();
    await Store.writeCache(userId, _domain, _encodeBadges(list));
    return Cached(list, DateTime.now());
  }

  Future<void> reload() async {
    final userId = ref.read(activeUserIdProvider);
    if (userId == null) return;
    await _refresh(userId, quiet: false);
  }

  Future<void> _refresh(
    int userId, {
    required bool quiet,
    Cached<List<BadgeItem>>? fallback,
  }) async {
    if (!ref.mounted) return;
    try {
      final next = await _fetch(userId);
      if (!ref.mounted) return;
      state = AsyncData(next);
    } catch (error) {
      if (!ref.mounted) return;
      final cached =
          fallback ?? _readCached(userId, _domain, _decodeBadges);
      if (cached != null) {
        state = AsyncData(cached.asStale());
        return;
      }
      if (!quiet) state = AsyncError(error, StackTrace.current);
    }
  }
}
