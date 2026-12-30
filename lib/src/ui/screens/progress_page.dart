import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/models.dart';
import '../../data/repositories/simulation_repository.dart';
import '../../data/seed.dart';
import '../widgets/api_states.dart';
import '../widgets/clay_widgets.dart';

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(modulesProvider(null));
    final simsAsync = ref.watch(simulationProgressProvider);
    final c = Clay.of(context);

    final modules = modulesAsync.value?.data ?? const <LearningModule>[];
    final progress =
        simsAsync.value?.data ?? const <String, SimulationProgress>{};
    final simCatalog = Seed.sims();

    int percentOf(SimInfo s) =>
        progress[SimulationRepository.canonicalKey(s.key)]?.percent ?? 0;
    String simNote(SimInfo s) {
      final p = progress[SimulationRepository.canonicalKey(s.key)];
      if (p == null || p.attempts == 0) return 'Belum dimainkan';
      if (p.percent >= 100) return 'Selesai';
      return 'Best ${p.bestScore}/${p.maxScore}';
    }

    final modulesDone = modules.where((m) => m.done).length;
    final simsDone = simCatalog.where((s) => percentOf(s) >= 100).length;
    final avgPercent = simCatalog.isEmpty
        ? 0
        : (simCatalog.fold<int>(0, (sum, s) => sum + percentOf(s)) /
                  simCatalog.length)
              .round();
    final staleAt = _staleAt([
      modulesAsync.value?.stale == true ? modulesAsync.value!.cachedAt : null,
      simsAsync.value?.stale == true ? simsAsync.value!.cachedAt : null,
    ]);
    final error = modulesAsync.error ?? simsAsync.error;

    return ClayScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
        children: [
          TopBack(label: 'Profil', onTap: () => context.pop()),
          const SizedBox(height: S.sm),
          const ClayChip('H-15a · PROGRESS'),
          const SizedBox(height: S.sm),
          Text('Progress', style: AppText.head(22, c.ink)),
          const SizedBox(height: 2),
          if (staleAt != null)
            Padding(
              padding: const EdgeInsets.only(top: S.xs),
              child: StaleBanner(
                cachedAt: staleAt,
                onRetry: () {
                  ref.invalidate(modulesProvider(null));
                  ref.invalidate(simulationProgressProvider);
                },
              ),
            ),
          if (error != null && modules.isEmpty && progress.isEmpty)
            ApiError(
              message: error is ApiException
                  ? error.message
                  : 'Server tidak bisa dihubungi. Coba lagi.',
              onRetry: () {
                ref.invalidate(modulesProvider(null));
                ref.invalidate(simulationProgressProvider);
              },
            )
          else ...[
            Text(
              '$modulesDone dari ${modules.length} modul · $simsDone dari ${simCatalog.length} simulator',
              style: AppText.label(9, c.muted),
            ),
            const SizedBox(height: S.md),
            SegmentedBar(
              value: simCatalog.isEmpty ? 0 : simsDone / simCatalog.length,
              segments: simCatalog.isEmpty ? 1 : simCatalog.length,
            ),
            const SizedBox(height: S.lg),
            SectionHead(
              'Modul',
              trailing: modules.isEmpty
                  ? '—'
                  : '${(modulesDone / modules.length * 100).round()}%',
            ),
            const SizedBox(height: S.xs),
            if (modules.isEmpty)
              const EmptyState(body: 'Belum ada modul dari server.')
            else
              for (final m in modules)
                Padding(
                  padding: const EdgeInsets.only(bottom: S.md),
                  child: _Row(
                    title: m.title,
                    difficulty: m.difficulty,
                    percent: m.percent,
                    success: m.done,
                    note: m.done
                        ? '✓ Selesai'
                        : (m.readProgress > 0
                              ? 'Sedang dibaca'
                              : 'Belum dibuka'),
                  ),
                ),
            const SizedBox(height: S.xs),
            ClayDivider(),
            const SizedBox(height: S.md),
            SectionHead('Simulasi', trailing: '$avgPercent%'),
            const SizedBox(height: S.xs),
            for (final sim in simCatalog)
              Padding(
                padding: const EdgeInsets.only(bottom: S.md),
                child: _Row(
                  title: sim.title,
                  difficulty: sim.difficulty,
                  percent: percentOf(sim),
                  success: percentOf(sim) >= 100,
                  note: simNote(sim),
                ),
              ),
          ],
          const SizedBox(height: S.xs),
          ClayCard(
            accent: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Mascot(Mascots.sitting, width: 46, height: 42),
                const SizedBox(width: S.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LANGKAH BERIKUTNYA', style: AppText.label(10, c.ink)),
                      const SizedBox(height: S.xxs),
                      Text(
                        modulesDone < 3
                            ? 'Selesaikan tiga modul Beginner di web untuk membuka badge Beginner.'
                            : 'Lanjutkan modul level Intermediate, lalu coba simulator Auth Attack.',
                        style: AppText.body(12.5, c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: S.md),
          ClayButton(
            'KEMBALI KE PROFIL',
            variant: ClayButtonVariant.ghost,
            block: true,
            prefix: '<',
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

DateTime? _staleAt(List<DateTime?> values) {
  final present = values.whereType<DateTime>().toList();
  if (present.isEmpty) return null;
  present.sort();
  return present.first;
}

class _Row extends StatelessWidget {
  final String title;
  final Difficulty difficulty;
  final int percent;
  final String note;
  final bool success;
  const _Row({
    required this.title,
    required this.difficulty,
    required this.percent,
    required this.note,
    required this.success,
  });

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: AppText.label(14, c.ink, spacing: .3))),
            Text('$percent%', style: AppText.label(11, c.ink)),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            DifficultyTag(difficulty),
            const SizedBox(width: S.xs),
            Text(note.toUpperCase(), style: AppText.label(8, success ? c.successText : c.muted)),
          ],
        ),
        const SizedBox(height: S.xxs),
        SegmentedBar(value: percent / 100, color: Clay.accent3),
      ],
    );
  }
}
