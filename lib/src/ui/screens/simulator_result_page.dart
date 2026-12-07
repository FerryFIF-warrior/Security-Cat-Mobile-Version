import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class SimulatorResultPage extends ConsumerStatefulWidget {
  final String sim;
  final SimResult? result;
  const SimulatorResultPage({super.key, required this.sim, this.result});

  @override
  ConsumerState<SimulatorResultPage> createState() => _SimulatorResultPageState();
}

class _SimulatorResultPageState extends ConsumerState<SimulatorResultPage> {
  @override
  void initState() {
    super.initState();
    final result = widget.result;
    if (result != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(appStateProvider.notifier).completeSimulation(result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);
    final sim = state.sims.firstWhere(
      (s) => s.key == widget.sim,
      orElse: () => state.sims.first,
    );
    final result = widget.result;
    final correct = result?.correct ?? false;
    final score = result?.score ?? 0;
    final xp = result?.xp ?? 0;

    return ClayScaffold(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
              children: [
                TopBack(label: 'Simulasi', onTap: () => context.go('/simulasi')),
                const SizedBox(height: S.sm),
                ClayChip('${sim.title.toUpperCase()} · HASIL'),
                const SizedBox(height: S.md),
                Center(
                  child: Column(
                    children: [
                      Mascot(correct ? Mascots.proud : Mascots.stretching, width: 130, height: 120),
                      const SizedBox(height: S.sm),
                      Text('SKOR', style: AppText.label(9, c.muted)),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '$score', style: AppText.display(30, c.ink)),
                            TextSpan(text: '/100', style: AppText.display(13, c.muted)),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.xs),
                      ClayChip(
                        '+$xp XP',
                        color: correct ? Clay.accent3 : Clay.danger,
                        tint: .24,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: S.md),
                Text(
                  result?.headline ??
                      (sim.progress >= 100
                          ? 'Simulator ini sudah kamu selesaikan.'
                          : 'Belum ada hasil tersimpan. Coba mainkan dulu.'),
                  style: AppText.head(19, c.ink),
                ),
                const SizedBox(height: S.xs),
                Text(
                  result?.detail ??
                      'Kerjakan simulator ini dari awal untuk mendapatkan skor dan XP.',
                  style: AppText.body(13, c.muted),
                ),
                const SizedBox(height: S.md),
                SegmentedBar(value: sim.progress / 100, color: Clay.accent3),
                const SizedBox(height: S.lg),
                ClayCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DEFENSE INSIGHT', style: AppText.label(10, c.muted)),
                      const SizedBox(height: S.xs),
                      for (var i = 0; i < sim.insights.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: S.xs),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('◆', style: AppText.label(10, c.signal)),
                              const SizedBox(width: S.xs),
                              Expanded(child: Text(sim.insights[i], style: AppText.body(13, c.ink))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: S.md),
                ClayDivider(),
                const SizedBox(height: S.xs),
                Text(
                  'Semua data simulasi fiktif. XP dan progres dikirim ke akunmu.',
                  style: AppText.label(9, c.muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: S.gutter, vertical: S.sm),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.line, width: 2)),
              boxShadow: [BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, -10))],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      'COBA LAGI',
                      variant: ClayButtonVariant.secondary,
                      compact: true,
                      onPressed: () => context.pushReplacement('/simulasi/${sim.key}/intro'),
                    ),
                  ),
                  const SizedBox(width: S.xs),
                  Expanded(
                    child: ClayButton(
                      'SELESAI',
                      compact: true,
                      onPressed: () => context.go('/simulasi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
