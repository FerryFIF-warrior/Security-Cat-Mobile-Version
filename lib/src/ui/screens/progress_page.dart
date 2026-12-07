import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);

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
          Text(
            '${state.modulesDone} dari ${state.modules.length} modul · ${state.simsDone} dari ${state.sims.length} simulator',
            style: AppText.label(9, c.muted),
          ),
          const SizedBox(height: S.md),
          SegmentedBar(value: state.simsDone / state.sims.length, segments: state.sims.length),
          const SizedBox(height: S.lg),
          SectionHead('Modul', trailing: '${(state.modulesDone / state.modules.length * 100).round()}%'),
          const SizedBox(height: S.xs),
          for (final m in state.modules)
            Padding(
              padding: const EdgeInsets.only(bottom: S.md),
              child: _Row(
                title: m.title,
                difficulty: m.difficulty,
                percent: m.percent,
                success: m.done,
                note: m.done ? '✓ Selesai' : (m.readProgress > 0 ? 'Sedang dibaca' : 'Belum dibuka'),
              ),
            ),
          const SizedBox(height: S.xs),
          ClayDivider(),
          const SizedBox(height: S.md),
          SectionHead(
            'Simulasi',
            trailing: '${(state.sims.fold<int>(0, (a, s) => a + s.progress) / state.sims.length).round()}%',
          ),
          const SizedBox(height: S.xs),
          for (final sim in state.sims)
            Padding(
              padding: const EdgeInsets.only(bottom: S.md),
              child: _Row(
                title: sim.title,
                difficulty: sim.difficulty,
                percent: sim.progress,
                success: sim.progress >= 100,
                note: sim.best != null
                    ? 'Best ${sim.best}'
                    : (sim.progress > 0 ? 'Sedang dimainkan' : 'Belum dimainkan'),
              ),
            ),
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
                        state.modulesDone < 3
                            ? 'Selesaikan tiga modul Beginner untuk membuka badge Bookworm.'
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
