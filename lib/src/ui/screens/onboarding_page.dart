import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../widgets/clay_widgets.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    (
      mascot: Mascots.playing,
      title: 'EMPAT SIMULATOR',
      body:
          'Simulasi Phishing, Brute Force, SQL Injection, dan Authentication Attack berjalan layar penuh dalam mode landscape.',
      note:
          'Semua email, query, dan kredensial di dalamnya fiktif. Tidak ada sistem nyata yang diakses atau diserang.',
      chips: ['BEGINNER', 'INTERMEDIATE', 'ADVANCED'],
    ),
    (
      mascot: Mascots.curious,
      title: 'TANYA, JANGAN TEBAK',
      body:
          'AI Tutor menjawab berdasarkan materi Security Cat dan menyertakan sumbernya di bawah jawaban, jadi kamu bisa memeriksa ulang.',
      note:
          'Satu jawaban dibatasi 200 kata. Topik di luar edukasi keamanan siber ditolak dengan pesan aman.',
      chips: ['RAG', 'SUMBER JAWABAN', 'MAKS 200 KATA'],
    ),
    (
      mascot: Mascots.proud,
      title: 'NAIK LEVEL, KUMPULKAN BADGE',
      body:
          'XP bertambah setiap kali kamu menuntaskan materi atau simulator. Level dan rank mengikuti aturan yang sudah ada di backend.',
      note: 'Badge baru dikirim sebagai notifikasi, sedangkan naik level tidak.',
      chips: [],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    Store.put('onboarded', true);
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    final last = _page == _slides.length - 1;
    return ClayScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: S.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${(_page + 1).toString().padLeft(2, '0')} / 03',
                  style: AppText.label(10, c.muted),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _finish,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: S.sm),
                    child: Text('LEWATI >', style: AppText.label(10, c.signal)),
                  ),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return ListView(
                    padding: const EdgeInsets.only(top: S.lg),
                    children: [
                      Center(child: Mascot(slide.mascot, width: 150, height: 140)),
                      const SizedBox(height: S.lg),
                      Text(slide.title, style: AppText.head(21, c.ink)),
                      const SizedBox(height: S.sm),
                      Text(slide.body, style: AppText.body(14, c.ink)),
                      const SizedBox(height: S.sm),
                      Text(slide.note, style: AppText.body(13, c.muted)),
                      if (slide.chips.isNotEmpty) ...[
                        const SizedBox(height: S.md),
                        Wrap(
                          spacing: S.xs,
                          runSpacing: S.xs,
                          children: [
                            for (var i = 0; i < slide.chips.length; i++)
                              ClayChip(
                                slide.chips[i],
                                color: i == 0
                                    ? Clay.accent
                                    : i == 1
                                    ? Clay.accent2
                                    : Clay.accent3,
                              ),
                          ],
                        ),
                      ],
                      if (index == 2) ...[
                        const SizedBox(height: S.lg),
                        SegmentedBar(value: .6, color: Clay.accent3),
                        const SizedBox(height: S.xs),
                        Text(
                          'CONTOH · LV 03 · APPRENTICE · XP 0600',
                          style: AppText.label(9, c.muted),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: S.md),
            Row(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        width: i == _page ? 22 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: i == _page ? Clay.accent : c.line,
                          borderRadius: BorderRadius.circular(R.pill),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                ClayButton(
                  last ? 'MULAI' : 'LANJUT',
                  showSuffix: true,
                  onPressed: () {
                    if (last) {
                      _finish();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: S.xs),
            Text('Geser ke samping, atau pakai tombol Lanjut.', style: AppText.label(9, c.muted)),
            const SizedBox(height: S.md),
          ],
        ),
      ),
    );
  }
}
