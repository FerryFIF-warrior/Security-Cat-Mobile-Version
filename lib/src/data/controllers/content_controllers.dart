import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/auth_controller.dart';
import '../models.dart';
import '../repositories/module_repository.dart';
import '../repositories/simulation_repository.dart';

final moduleRepositoryProvider = Provider<ModuleRepository>(
  (ref) => ModuleRepository(ref.watch(apiClientProvider)),
);

final simulationRepositoryProvider = Provider<SimulationRepository>(
  (ref) => SimulationRepository(ref.watch(apiClientProvider)),
);

/// Filter difficulty dikirim ke server, bukan disaring dari dataset lokal.
final modulesProvider = FutureProvider.family<List<LearningModule>, Difficulty?>(
  (ref, difficulty) =>
      ref.watch(moduleRepositoryProvider).list(difficulty: difficulty),
);

final moduleDetailProvider = FutureProvider.family<LearningModule, int>(
  (ref, id) => ref.watch(moduleRepositoryProvider).detail(id),
);

/// Progres simulator mobile (bukan floor web).
final simulationProgressProvider =
    FutureProvider<Map<String, SimulationProgress>>(
      (ref) => ref.watch(simulationRepositoryProvider).progress(),
    );
