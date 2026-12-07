import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../widgets/clay_widgets.dart';

class SimulatorIntroPage extends ConsumerStatefulWidget {
  final String sim;
  const SimulatorIntroPage({super.key, required this.sim});

  @override
  ConsumerState<SimulatorIntroPage> createState() => _SimulatorIntroPageState();
}

class _SimulatorIntroPageState extends ConsumerState<SimulatorIntroPage> {
  Difficulty? _level;

  static const _notes = {
    'phishing': {
      Difficulty.beginner: 'Satu email jelas mencurigakan; tautan shortener terlihat.',
      Difficulty.intermediate: 'Dua email samar; pengirim meniru domain kampus.',
      Difficulty.advanced: 'Tiga email; social engineering tanpa tautan mencurigakan.',
    },
    'bruteforce': {
      Difficulty.beginner: '5 percobaan lalu rate limit aktif.',
      Difficulty.intermediate: '10 percobaan sebelum blokir.',
      Difficulty.advanced: 'Ambang lebih tinggi; jeda antar percobaan makin panjang.',
    },
    'sqli': {
      Difficulty.beginner: "Preset payload ' OR 1=1 -- tersedia.",
      Difficulty.intermediate: 'Ketik payload sendiri di kolom dummy.',
      Difficulty.advanced: 'Multi-layer: dua query bertumpuk.',
    },
    'authattack': {
      Difficulty.beginner: 'Password-only, lalu MFA memblokir.',
      Difficulty.intermediate: 'Ditambah percobaan session fixation.',
      Difficulty.advanced: 'Ditambah token theft dan rotasi sesi.',
    },
  };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final c = Clay.of(context);
    final sim = state.sims.firstWhere(
      (s) => s.key == widget.sim,
      orElse: () => state.sims.first,
    );
    final level = _level ?? sim.difficulty;
    final note = _notes[sim.key]?[level] ?? '';

    return ClayScaffold(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
              children: [
                TopBack(label: 'Simulasi', onTap: () => context.pop()),
                const SizedBox(height: S.sm),
                Wrap(
                  spacing: S.xs,
                  runSpacing: S.xs,
                  children: [
                    const ClayChip('INTRO'),
                    DifficultyTag(level),
                    ClayChip(sim.meta.split('·').last.trim()),
                  ],
                ),
                const SizedBox(height: S.md),
                Text(
                  sim.title,
                  style: AppText.display(21, c.ink).copyWith(
                    shadows: [
                      Shadow(color: Clay.accent.withValues(alpha: .28), blurRadius: 26, offset: const Offset(0, 4)),
                    ],
                  ),
                ),
                const SizedBox(height: S.sm),
                Text(sim.mission, style: AppText.body(14, c.ink)),
                const SizedBox(height: S.lg),
                ClayCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MISI', style: AppText.label(10, c.muted)),
                      const SizedBox(height: S.xs),
                      Text(
                        sim.key == 'phishing'
                            ? 'Baca pengirim, subjek, isi, dan tautan tiap email. Pilih satu email yang menurutmu phishing, lalu konfirmasi. Kamu hanya punya satu percobaan per level.'
                            : sim.key == 'bruteforce'
                            ? 'Kirim percobaan login sampai server membalas 429. Setelah itu hasil dan insight pertahanan muncul.'
                            : sim.key == 'sqli'
                            ? 'Masukkan payload ke form dummy, lihat query rentan berubah, lalu bandingkan dengan query protected.'
                            : 'Ikuti alur serangan langkah demi langkah. Panel status menunjukkan pertahanan mana yang aktif.',
                        style: AppText.body(13, c.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: S.lg),
                Text('CARA MAIN', style: AppText.label(10, c.muted)),
                const SizedBox(height: S.xs),
                for (var i = 0; i < sim.howTo.length; i++)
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
                          Text((i + 1).toString().padLeft(2, '0'), style: AppText.label(11, c.signal)),
                          const SizedBox(width: S.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(sim.howTo[i].title, style: AppText.body(13, c.ink, weight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(sim.howTo[i].body, style: AppText.body(12.5, c.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: S.sm),
                Text('PILIH TINGKAT', style: AppText.label(10, c.muted)),
                const SizedBox(height: S.xs),
                Wrap(
                  spacing: S.xs,
                  runSpacing: S.xs,
                  children: [
                    for (final d in Difficulty.values)
                      ClayFilter(
                        label: d.label,
                        color: d.color,
                        selected: level == d,
                        onTap: () => setState(() => _level = d),
                      ),
                  ],
                ),
                const SizedBox(height: S.xs),
                Text(note, style: AppText.label(9, c.muted)),
                const SizedBox(height: S.lg),
                ClayCard(
                  accent: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Mascot(
                        sim.key == 'phishing' ? Mascots.playing : Mascots.defensive,
                        width: 46,
                        height: 42,
                      ),
                      const SizedBox(width: S.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AMAN UNTUK DICOBA', style: AppText.label(10, c.ink)),
                            const SizedBox(height: S.xxs),
                            Text(sim.notifMission, style: AppText.body(12.5, c.muted)),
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
              boxShadow: [BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, -10))],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClayButton(
                    'MULAI',
                    block: true,
                    onPressed: () => context.push('/simulasi/${sim.key}/play?d=${level.key}'),
                  ),
                  const SizedBox(height: S.xs),
                  Text(
                    'Mode bermain berjalan landscape penuh, tanpa status bar.',
                    style: AppText.label(9, c.muted),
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
