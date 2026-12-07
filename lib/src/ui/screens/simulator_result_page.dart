import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/controllers/auth_controller.dart';
import '../../data/controllers/content_controllers.dart';
import '../../data/models.dart';
import '../../data/repositories/simulation_repository.dart';
import '../widgets/clay_widgets.dart';

class SimulatorResultPage extends ConsumerStatefulWidget {
  final String sim;
  final SimResult? result;
  const SimulatorResultPage({super.key, required this.sim, this.result});

  @override
  ConsumerState<SimulatorResultPage> createState() =>
      _SimulatorResultPageState();
}

class _SimulatorResultPageState extends ConsumerState<SimulatorResultPage> {
  /// Satu id per percobaan: retry memakai id yang sama, jadi server tidak
  /// membuat attempt kedua.
  late final String _attemptId =
      'mob-${widget.sim}-${DateTime.now().millisecondsSinceEpoch}';
  late final SimulationRepository _repo = ref.read(simulationRepositoryProvider);

  SimulationAttemptResult? _saved;
  String? _error;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    if (widget.result != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _submit();
      });
    }
  }

  Future<void> _submit() async {
    final result = widget.result;
    if (result == null || _syncing) return;

    setState(() {
      _syncing = true;
      _error = null;
    });

    try {
      final saved = await _repo.finish(
        key: result.sim,
        attemptId: _attemptId,
        answers: result.answers,
        durationSeconds: result.durationSeconds,
      );
      if (!mounted) return;
      setState(() {
        _syncing = false;
        _saved = saved;
      });
      ref.invalidate(simulationProgressProvider);
      // XP tidak berubah karena simulator mobile, tapi angka di layar harus
      // sama dengan server.
      await ref.read(authControllerProvider.notifier).refreshProgression();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _syncing = false;
        _error = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final progressMap =
        ref.watch(simulationProgressProvider).value ??
        const <String, SimulationProgress>{};
    final auth = ref.watch(authControllerProvider).value;
    final c = Clay.of(context);

    final sim = state.sims.firstWhere(
      (s) => s.key == widget.sim,
      orElse: () => state.sims.first,
    );
    final result = widget.result;
    final correct = _saved?.correct ?? result?.correct ?? false;
    final score = _saved?.score ?? result?.score ?? 0;
    final maxScore = _saved?.maxScore ?? 100;
    final percent =
        progressMap[SimulationRepository.canonicalKey(widget.sim)]?.percent ?? 0;
    final totalXp = auth is AuthAuthenticated ? auth.progression.xp : null;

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
                      Mascot(
                        correct ? Mascots.proud : Mascots.stretching,
                        width: 130,
                        height: 120,
                      ),
                      const SizedBox(height: S.sm),
                      Text('SKOR', style: AppText.label(9, c.muted)),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$score',
                              style: AppText.display(30, c.ink),
                            ),
                            TextSpan(
                              text: '/$maxScore',
                              style: AppText.display(13, c.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.xs),
                      ClayChip(
                        _syncLabel,
                        color: _error != null ? Clay.danger : Clay.accent3,
                        tint: .24,
                      ),
                      if (totalXp != null) ...[
                        const SizedBox(height: S.xxs),
                        Text(
                          'TOTAL XP AKUN: $totalXp',
                          style: AppText.label(9, c.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: S.md),
                Text(
                  result?.headline ??
                      (percent >= 100
                          ? 'Simulator ini sudah kamu selesaikan.'
                          : 'Belum ada hasil tersimpan. Coba mainkan dulu.'),
                  style: AppText.head(19, c.ink),
                ),
                const SizedBox(height: S.xs),
                Text(
                  result?.detail ??
                      'Kerjakan simulator ini dari awal untuk mendapatkan skor.',
                  style: AppText.body(13, c.muted),
                ),
                if (_error != null) ...[
                  const SizedBox(height: S.md),
                  ClayCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HASIL BELUM TERSIMPAN',
                          style: AppText.label(10, c.dangerText),
                        ),
                        const SizedBox(height: S.xxs),
                        Text(_error!, style: AppText.body(12.5, c.muted)),
                        const SizedBox(height: S.sm),
                        ClayButton(
                          'COBA KIRIM ULANG',
                          compact: true,
                          showSuffix: false,
                          variant: ClayButtonVariant.ghost,
                          loading: _syncing,
                          onPressed: _syncing ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: S.md),
                SegmentedBar(value: percent / 100, color: Clay.accent3),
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
                              Expanded(
                                child: Text(
                                  sim.insights[i],
                                  style: AppText.body(13, c.ink),
                                ),
                              ),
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
                  'Skor dihitung server dari jawabanmu. Simulator mobile tidak '
                  'menambah XP dan bukan progres level/floor web.',
                  style: AppText.label(9, c.muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: S.gutter,
              vertical: S.sm,
            ),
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
              child: Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      'COBA LAGI',
                      variant: ClayButtonVariant.secondary,
                      compact: true,
                      onPressed: () => context.pushReplacement(
                        '/simulasi/${sim.key}/intro',
                      ),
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

  String get _syncLabel {
    if (_syncing) return 'MENGIRIM...';
    if (_error != null) return 'BELUM TERSINKRON';
    if (_saved != null) return 'TERSIMPAN';
    return 'TANPA HASIL';
  }
}
