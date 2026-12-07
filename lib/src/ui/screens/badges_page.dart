import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class BadgesPage extends ConsumerWidget {
  const BadgesPage({super.key});

  void _detail(BuildContext context, BadgeItem badge) {
    final c = Clay.of(context);
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x730B1220),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: S.lg),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border.all(color: c.line, width: 2),
            borderRadius: BorderRadius.circular(R.dialog),
            boxShadow: [BoxShadow(color: c.shadow, blurRadius: 46, offset: const Offset(0, 24))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('D-06 · DETAIL BADGE', style: AppText.label(9, c.muted)),
              const SizedBox(height: S.xs),
              Text(badge.name, style: AppText.head(18, c.ink)),
              const SizedBox(height: S.xs),
              Text(badge.trigger, style: AppText.body(13, c.muted)),
              const SizedBox(height: S.md),
              ClayDivider(),
              const SizedBox(height: S.sm),
              Row(
                children: [
                  Text('DIRAIH', style: AppText.label(9, c.muted)),
                  const Spacer(),
                  Text(badge.earnedOn ?? '—', style: AppText.label(10, c.ink)),
                ],
              ),
              const SizedBox(height: S.lg),
              ClayButton(
                'TUTUP',
                block: true,
                variant: ClayButtonVariant.ghost,
                showSuffix: false,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);
    final earned = state.badges.where((b) => b.earned).toList();
    final locked = state.badges.where((b) => !b.earned).toList();

    return ClayScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
        children: [
          TopBack(label: 'Profil', onTap: () => context.pop()),
          const SizedBox(height: S.sm),
          const ClayChip('H-16a · BADGE'),
          const SizedBox(height: S.sm),
          Text('Badge Collection', style: AppText.head(22, c.ink)),
          const SizedBox(height: S.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${earned.length.toString().padLeft(2, '0')}/${state.badges.length}',
                style: AppText.display(18, c.ink),
              ),
              const SizedBox(width: S.xs),
              Text('DIRAIH', style: AppText.label(9, c.muted)),
            ],
          ),
          const SizedBox(height: S.sm),
          SegmentedBar(
            value: earned.length / state.badges.length,
            segments: state.badges.length,
            color: Clay.accent3,
          ),
          const SizedBox(height: S.lg),
          const SectionHead('Diraih'),
          const SizedBox(height: S.xs),
          _BadgeGrid(badges: earned, onTap: (b) => _detail(context, b)),
          const SizedBox(height: S.lg),
          SectionHead('Terkunci', trailing: '${locked.length} LAGI'),
          const SizedBox(height: S.xs),
          _BadgeGrid(badges: locked),
          const SizedBox(height: S.md),
          ClayCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Mascot(Mascots.lookingBack, width: 46, height: 42),
                const SizedBox(width: S.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BADGE TERKUNCI TETAP BISA DILIHAT', style: AppText.label(10, c.ink)),
                      const SizedBox(height: S.xxs),
                      Text(
                        'Ketuk badge berwarna untuk melihat syarat dan tanggal diraih. Badge abu-abu belum terbuka.',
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

class _BadgeGrid extends StatelessWidget {
  final List<BadgeItem> badges;
  final ValueChanged<BadgeItem>? onTap;
  const _BadgeGrid({required this.badges, this.onTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - S.xs * 2) / 3;
        return Wrap(
          spacing: S.xs,
          runSpacing: S.xs,
          children: [
            for (final badge in badges)
              SizedBox(
                width: width,
                child: ClayBadgeTile(
                  badge: badge,
                  onTap: badge.earned && onTap != null ? () => onTap!(badge) : null,
                ),
              ),
          ],
        );
      },
    );
  }
}
