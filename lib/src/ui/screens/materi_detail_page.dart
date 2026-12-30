import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/models.dart';
import '../../data/progress_debouncer.dart';
import '../../data/repositories/module_repository.dart';
import '../widgets/api_states.dart';
import '../widgets/clay_widgets.dart';

class MateriDetailPage extends ConsumerStatefulWidget {
  final String moduleId;
  const MateriDetailPage({super.key, required this.moduleId});

  @override
  ConsumerState<MateriDetailPage> createState() => _MateriDetailPageState();
}

class _MateriDetailPageState extends ConsumerState<MateriDetailPage> {
  final _scroll = ScrollController();
  late final int _id = int.tryParse(widget.moduleId) ?? 0;
  late final ModuleRepository _repo = ref.read(moduleRepositoryProvider);
  late final ProgressDebouncer _progress = ProgressDebouncer(
    send: (percent) => _repo.saveProgress(_id, percent),
  );

  int _read = 0;
  bool _seeded = false;
  bool _finishing = false;
  bool _finished = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackRead);
  }

  @override
  void dispose() {
    // Kirim progres terakhir sebelum layar hilang.
    _progress.flush();
    _progress.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _trackRead() {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    final percent = max <= 0
        ? 100
        : ((_scroll.offset / max) * 100).round().clamp(0, 100);

    if (percent > _read) setState(() => _read = percent);
    _progress.update(percent);
  }

  Future<void> _finish() async {
    setState(() {
      _finishing = true;
      _message = null;
    });

    try {
      final read = await _repo.complete(_id);
      if (!mounted) return;
      setState(() {
        _finishing = false;
        _finished = true;
        _read = read.progress;
        _message = 'Materi ditandai selesai. Membaca modul tidak menambah XP.';
      });
      ref.invalidate(modulesProvider);
      ref.invalidate(moduleDetailProvider(_id));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _finishing = false;
        _message = error.message;
      });
    }
  }

  Future<void> _askAi(LearningModule module) async {
    final prompt =
        'Jelaskan tentang ${module.title} dengan bahasa yang lebih sederhana.';
    try {
      final session = await ref.read(chatRepositoryProvider).createSession();
      if (!mounted) return;
      ref.invalidate(chatSessionsProvider);
      context.push(
        '/ai/session/${session.id}?prefill=${Uri.encodeComponent(prompt)}',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Nilai awal progres diambil sekali dari cache/server, bukan ditimpa tiap build.
    ref.listen(moduleDetailProvider(_id), (previous, next) {
      final module = next.value?.data;
      if (module == null || _seeded) return;
      _seeded = true;
      setState(() {
        _read = module.readProgress;
        _finished = module.markedDone;
      });
    });

    final async = ref.watch(moduleDetailProvider(_id));
    final cached = async.value?.data;
    final stale = async.value?.stale == true ? async.value : null;

    return ClayScaffold(
      child: cached != null
          ? Column(
              children: [
                if (stale != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      S.gutter,
                      S.sm,
                      S.gutter,
                      0,
                    ),
                    child: StaleBanner(
                      cachedAt: stale.cachedAt,
                      onRetry: () => ref
                          .read(moduleDetailProvider(_id).notifier)
                          .reload(),
                    ),
                  ),
                Expanded(child: _body(context, cached)),
              ],
            )
          : async.isLoading
          ? const Center(child: ApiLoading(label: 'Memuat materi'))
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(S.gutter),
                child: ApiError(
                  message: async.error is ApiException
                      ? (async.error as ApiException).message
                      : 'Server tidak bisa dihubungi. Coba lagi.',
                  onRetry: () => ref
                      .read(moduleDetailProvider(_id).notifier)
                      .reload(),
                ),
              ),
            ),
    );
  }

  Widget _body(BuildContext context, LearningModule module) {
    final c = Clay.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
            children: [
              TopBack(label: 'Materi', onTap: () => context.pop()),
              const SizedBox(height: S.sm),
              ClayCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: S.sm,
                  vertical: S.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('SUDAH DIBACA', style: AppText.label(9, c.muted)),
                        const Spacer(),
                        Text('$_read%', style: AppText.label(12, c.ink)),
                      ],
                    ),
                    const SizedBox(height: S.xs),
                    SegmentedBar(value: _read / 100),
                  ],
                ),
              ),
              const SizedBox(height: S.md),
              Wrap(
                spacing: S.xs,
                runSpacing: S.xs,
                children: [
                  DifficultyTag(module.difficulty),
                  if (module.minutes != null)
                    ClayChip('${module.minutes} menit baca'),
                  ClayChip('Modul ${module.number.toString().padLeft(2, '0')}'),
                ],
              ),
              const SizedBox(height: S.sm),
              Text(module.title, style: AppText.head(21, c.ink)),
              const SizedBox(height: S.xs),
              Text(module.summary, style: AppText.body(13.5, c.muted)),
              const SizedBox(height: S.md),
              if (module.sections.isEmpty)
                EmptyState(
                  title: 'Isi materi belum tersedia.',
                  body:
                      'Server mengirim metadata modul tanpa isi. Coba muat ulang nanti.',
                )
              else
                for (final section in module.sections) _Section(section: section),
              const SizedBox(height: S.md),
              ClayDivider(),
              const SizedBox(height: S.md),
              ClayCard(
                accent: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Mascot(Mascots.sitting, width: 46, height: 42),
                    const SizedBox(width: S.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LATIHAN BERIKUTNYA',
                            style: AppText.label(10, c.ink),
                          ),
                          const SizedBox(height: S.xxs),
                          Text(
                            'Coba simulatornya. Semua skenario memakai data fiktif, tidak ada sistem nyata yang diakses.',
                            style: AppText.body(12.5, c.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(S.gutter, S.sm, S.gutter, S.sm),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.line, width: 2)),
            boxShadow: [
              BoxShadow(
                color: c.shadow,
                blurRadius: 24,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_message != null) ...[
                  Text(
                    _message!,
                    style: AppText.label(
                      9,
                      _finished ? c.successText : c.muted,
                    ),
                  ),
                  const SizedBox(height: S.xs),
                ],
                Row(
                  children: [
                    Expanded(
                      child: ClayButton(
                        _finished ? 'SELESAI' : 'TANDAI SELESAI',
                        loading: _finishing,
                        variant: _finished
                            ? ClayButtonVariant.cta
                            : ClayButtonVariant.primary,
                        compact: true,
                        onPressed: _finished || _finishing ? null : _finish,
                      ),
                    ),
                    const SizedBox(width: S.xs),
                    Expanded(
                      child: ClayButton(
                        'TANYA AI',
                        variant: ClayButtonVariant.secondary,
                        compact: true,
                        onPressed: () => _askAi(module),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final ModuleSection section;
  const _Section({required this.section});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: S.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (section.heading != null) ...[
            Text(
              section.heading!,
              style: AppText.label(17, c.ink, spacing: .3),
            ),
            const SizedBox(height: S.xs),
          ],
          for (final p in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: S.xs),
              child: Text(p, style: AppText.body(14, c.ink)),
            ),
          if (section.steps.isNotEmpty)
            for (var i = 0; i < section.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: S.xs),
                child: Container(
                  padding: const EdgeInsets.all(S.sm),
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border.all(color: c.line, width: 2),
                    borderRadius: BorderRadius.circular(R.inset),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: AppText.label(11, c.signal),
                      ),
                      const SizedBox(width: S.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              section.steps[i].title,
                              style: AppText.body(
                                13,
                                c.ink,
                                weight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              section.steps[i].body,
                              style: AppText.body(12.5, c.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (section.code != null) ...[
            const SizedBox(height: S.xs),
            CodeBox(
              title: section.code!.title,
              code: section.code!.code,
              safe: section.code!.safe,
            ),
          ],
        ],
      ),
    );
  }
}
