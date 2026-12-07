import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class SimulasiPage extends ConsumerStatefulWidget {
  const SimulasiPage({super.key});

  @override
  ConsumerState<SimulasiPage> createState() => _SimulasiPageState();
}

class _SimulasiPageState extends ConsumerState<SimulasiPage> {
  Difficulty? _filter;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);
    final visible = state.sims
        .where((s) => _filter == null || s.difficulty == _filter)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
      children: [
        ScreenHead(
          chip: 'FR-04 · SIMULASI',
          title: 'Simulasi',
          subtitle: '${state.simsDone} dari ${state.sims.length} simulator selesai',
          trailing: Mascot(Mascots.running, width: 52, height: 48),
        ),
        const SizedBox(height: S.md),
        SegmentedBar(value: state.simsDone / state.sims.length, segments: state.sims.length),
        const SizedBox(height: S.lg),
        Text('TINGKAT KESULITAN', style: AppText.label(10, c.muted)),
        const SizedBox(height: S.xs),
        Wrap(
          spacing: S.xs,
          runSpacing: S.xs,
          children: [
            ClayFilter(label: 'Semua', selected: _filter == null, onTap: () => setState(() => _filter = null)),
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
        SectionHead('Pilih simulator', trailing: '${visible.length} SIMULATOR'),
        const SizedBox(height: S.xs),
        if (visible.isEmpty)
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
              child: _SimCard(sim: sim),
            ),
        const SizedBox(height: S.sm),
        Text(
          'Semua skenario memakai data fiktif. Tidak ada sistem nyata yang disentuh.',
          style: AppText.label(9, c.muted),
        ),
      ],
    );
  }
}

class _SimCard extends StatelessWidget {
  final SimInfo sim;
  const _SimCard({required this.sim});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final status = sim.progress >= 100
        ? (sim.best != null ? 'BEST ${sim.best}' : 'SELESAI')
        : sim.progress > 0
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
                      Expanded(child: Text(sim.title, style: AppText.label(17, c.ink, spacing: .3))),
                      ClayChip(
                        status,
                        fill: sim.progress >= 100,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(sim.desc, style: AppText.body(12.5, c.muted)),
                  const SizedBox(height: S.xs),
                  Row(
                    children: [
                      DifficultyTag(sim.difficulty),
                      const SizedBox(width: S.xs),
                      Expanded(child: Text(sim.meta.toUpperCase(), style: AppText.label(9, c.muted))),
                    ],
                  ),
                  const SizedBox(height: S.sm),
                  Row(
                    children: [
                      Text('PROGRES', style: AppText.label(9, c.muted)),
                      const Spacer(),
                      Text('${sim.progress}%', style: AppText.label(12, c.ink)),
                    ],
                  ),
                  const SizedBox(height: S.xxs),
                  SegmentedBar(value: sim.progress / 100, color: Clay.accent3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
