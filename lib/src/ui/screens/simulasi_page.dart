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

class SimulasiPage extends ConsumerStatefulWidget {
  const SimulasiPage({super.key});

  @override
  ConsumerState<SimulasiPage> createState() => _SimulasiPageState();
}

class _SimulasiPageState extends ConsumerState<SimulasiPage> {
  Difficulty? _filter;
  final _sims = Seed.sims();

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(simulationProgressProvider);
    final progress = async.value?.data ?? const <String, SimulationProgress>{};
    final c = Clay.of(context);

    SimulationProgress progressOf(SimInfo sim) =>
        progress[SimulationRepository.canonicalKey(sim.key)] ??
        const SimulationProgress();

    final done = _sims.where((s) => progressOf(s).percent >= 100).length;
    final visible = _sims
        .where((s) => _filter == null || s.difficulty == _filter)
        .toList();
    final noData = async.hasError && async.value == null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
      children: [
        ScreenHead(
          chip: 'FR-04 · SIMULASI',
          title: 'Simulasi',
          subtitle: async.isLoading && async.value == null
              ? 'Memuat progres dari server...'
              : '$done dari ${_sims.length} simulator selesai',
          trailing: Mascot(Mascots.running, width: 52, height: 48),
        ),
        const SizedBox(height: S.md),
        if (async.value?.stale == true)
          StaleBanner(
            cachedAt: async.value!.cachedAt,
            onRetry: () => ref.read(simulationProgressProvider.notifier).reload(),
          ),
        SegmentedBar(
          value: _sims.isEmpty ? 0 : done / _sims.length,
          segments: _sims.isEmpty ? 1 : _sims.length,
        ),
        const SizedBox(height: S.lg),
        Text('TINGKAT KESULITAN', style: AppText.label(10, c.muted)),
        const SizedBox(height: S.xs),
        Wrap(
          spacing: S.xs,
          runSpacing: S.xs,
          children: [
            ClayFilter(
              label: 'Semua',
              selected: _filter == null,
              onTap: () => setState(() => _filter = null),
            ),
            for (final d in Difficulty.values)
              ClayFilter(
                label: d.label,
                color: d.color,
                selected: _filter == d,
                onTap: () => setState(() => _filter = d),
              ),
          ],
        ),
        const SizedBox(height: S.lg),
        SectionHead(
          'Pilih simulator',
          trailing: '${visible.length} SIMULATOR',
        ),
        const SizedBox(height: S.xs),
        if (noData)
          ApiError(
            message: async.error is ApiException
                ? (async.error as ApiException).message
                : 'Server tidak bisa dihubungi. Coba lagi.',
            onRetry: () => ref.read(simulationProgressProvider.notifier).reload(),
          )
        else if (visible.isEmpty)
          EmptyState(
            title: 'Belum ada simulator di tingkat ini, Hero.',
            body: 'Kembalikan filter ke Semua untuk melihat empat simulator.',
            action: ClayButton(
              'RESET FILTER',
              compact: true,
              showSuffix: false,
              prefix: '<',
              variant: ClayButtonVariant.ghost,
              onPressed: () => setState(() => _filter = null),
            ),
          )
        else
          for (final sim in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: S.sm),
              child: _SimCard(sim: sim, progress: progressOf(sim)),
            ),
        const SizedBox(height: S.sm),
        Text(
          'Progres di sini adalah hasil simulator mobile, bukan level/floor web. '
          'Semua skenario memakai data fiktif.',
          style: AppText.label(9, c.muted),
        ),
      ],
    );
  }
}

class _SimCard extends StatelessWidget {
  final SimInfo sim;
  final SimulationProgress progress;
  const _SimCard({required this.sim, required this.progress});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final percent = progress.percent;
    final status = percent >= 100
        ? (progress.bestScore > 0 ? 'BEST ${progress.bestScore}' : 'SELESAI')
        : progress.attempts > 0
        ? 'DIMAINKAN'
        : 'BARU';

    return GestureDetector(
      onTap: () => context.push('/simulasi/${sim.key}/intro'),
      child: ClayCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.inset,
                border: Border.all(color: c.line, width: 2),
                borderRadius: BorderRadius.circular(R.inset - 4),
              ),
              child: PixelIcon(
                PixelSprites.simIcons[sim.key] ?? PixelSprites.simulasi,
                size: 32,
                color: c.signal,
              ),
            ),
            const SizedBox(width: S.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          sim.title,
                          style: AppText.label(17, c.ink, spacing: .3),
                        ),
                      ),
                      ClayChip(status, fill: percent >= 100),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(sim.desc, style: AppText.body(12.5, c.muted)),
                  const SizedBox(height: S.xs),
                  Row(
                    children: [
                      DifficultyTag(sim.difficulty),
                      const SizedBox(width: S.xs),
                      Expanded(
                        child: Text(
                          sim.meta.toUpperCase(),
                          style: AppText.label(9, c.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: S.sm),
                  Row(
                    children: [
                      Text(
                        'SKOR TERBAIK',
                        style: AppText.label(9, c.muted),
                      ),
                      const Spacer(),
                      Text(
                        progress.maxScore > 0
                            ? '${progress.bestScore}/${progress.maxScore}'
                            : '—',
                        style: AppText.label(12, c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: S.xxs),
                  SegmentedBar(value: percent / 100, color: Clay.accent3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
