import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/models.dart';
import '../widgets/api_states.dart';
import '../widgets/clay_widgets.dart';

class MateriPage extends ConsumerStatefulWidget {
  const MateriPage({super.key});

  @override
  ConsumerState<MateriPage> createState() => _MateriPageState();
}

class _MateriPageState extends ConsumerState<MateriPage> {
  final _search = TextEditingController();
  Difficulty? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final async = ref.watch(modulesProvider(_filter));
    final modules = async.value?.data ?? const <LearningModule>[];
    final stale = async.value?.stale == true ? async.value : null;
    final done = modules.where((m) => m.done).length;

    final query = _search.text.trim().toLowerCase();
    final visible = modules.where((m) {
      return query.isEmpty ||
          m.title.toLowerCase().contains(query) ||
          m.summary.toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
      children: [
        ScreenHead(
          chip: 'FR-03 · MATERI',
          title: 'Materi',
          subtitle: async.isLoading
              ? 'Memuat modul dari server...'
              : '$done dari ${modules.length} modul selesai',
          trailing: Mascot(Mascots.walking, width: 52, height: 48),
        ),
        const SizedBox(height: S.md),
        if (stale != null)
          StaleBanner(
            cachedAt: stale.cachedAt,
            onRetry: () =>
                ref.read(modulesProvider(_filter).notifier).reload(),
          ),
        SegmentedBar(
          value: modules.isEmpty ? 0 : done / modules.length,
          segments: modules.isEmpty ? 1 : modules.length,
        ),
        const SizedBox(height: S.lg),
        ClayField(
          label: 'Cari modul',
          controller: _search,
          hint: 'Judul atau topik',
          onChanged: (_) => setState(() {}),
          helper: 'Pencarian menyaring daftar yang sudah dimuat.',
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
        SectionHead('Daftar modul', trailing: '${visible.length} MODUL'),
        const SizedBox(height: S.xs),
        if (async.isLoading)
          const ApiLoading(label: 'Memuat modul')
        else if (async.hasError && modules.isEmpty)
          ApiError(
            message: _messageOf(async.error),
            onRetry: () =>
                ref.read(modulesProvider(_filter).notifier).reload(),
          )
        else if (visible.isEmpty)
          EmptyState(
            title: modules.isEmpty
                ? 'Belum ada modul di server, Hero.'
                : 'Belum ada modul yang cocok, Hero.',
            body: modules.isEmpty
                ? 'Materi akan muncul di sini setelah admin mempublikasikannya.'
                : 'Coba kata kunci lain, atau kembalikan filter ke Semua.',
            action: ClayButton(
              'RESET FILTER',
              compact: true,
              showSuffix: false,
              prefix: '<',
              variant: ClayButtonVariant.ghost,
              onPressed: () => setState(() {
                _filter = null;
                _search.clear();
              }),
            ),
          )
        else
          for (final m in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: S.xs),
              child: _ModuleCard(module: m),
            ),
        const SizedBox(height: S.md),
        Text(
          'Materi dibaca dari server. Progres baca disimpan per akun.',
          style: AppText.label(9, c.muted),
        ),
      ],
    );
  }
}

String _messageOf(Object? error) => error is ApiException
    ? error.message
    : 'Server tidak bisa dihubungi. Coba lagi.';

class _ModuleCard extends StatelessWidget {
  final LearningModule module;
  const _ModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return GestureDetector(
      onTap: () => context.push('/materi/${module.id}'),
      child: ClayCard(
        padding: const EdgeInsets.all(S.sm + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              module.number.toString().padLeft(2, '0'),
              style: AppText.display(12, c.muted),
            ),
            const SizedBox(width: S.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    style: AppText.label(16, c.ink, spacing: .4),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    module.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(12.5, c.muted),
                  ),
                  const SizedBox(height: S.xs),
                  Row(
                    children: [
                      DifficultyTag(module.difficulty),
                      if (module.minutes != null) ...[
                        const SizedBox(width: S.xs),
                        Text(
                          '${module.minutes} MENIT',
                          style: AppText.label(9, c.muted),
                        ),
                      ],
                      if (module.done) ...[
                        const SizedBox(width: S.xs),
                        Text('SELESAI', style: AppText.label(9, c.successText)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: S.xs),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: module.done ? Clay.accent3 : c.inset,
                border: Border.all(
                  color: module.done ? Clay.accent3Deep : c.line,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                module.done ? '✓' : '>',
                style: AppText.label(11, module.done ? Clay.accentInk : c.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
