import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../widgets/clay_widgets.dart';

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = Clay.of(context);
    return ClayScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
        children: [
          TopBack(label: 'Pengaturan', onTap: () => context.pop()),
          const SizedBox(height: S.lg),
          Center(
            child: Column(
              children: [
                const Mascot(Mascots.relaxed, width: 104, height: 98),
                const SizedBox(height: S.sm),
                Text(
                  'Security Cat',
                  style: AppText.display(19, c.ink).copyWith(
                    shadows: [
                      Shadow(color: Clay.accent.withValues(alpha: .28), blurRadius: 26, offset: const Offset(0, 4)),
                    ],
                  ),
                ),
                const SizedBox(height: S.xs),
                Text(
                  'EXPLORE YOUR MIND. MASTER YOUR PATTERNS.\nLEVEL UP YOUR LIFE.',
                  textAlign: TextAlign.center,
                  style: AppText.label(9, c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: S.lg),
          const Center(child: ClayChip('H-18a · TENTANG')),
          const SizedBox(height: S.md),
          Text(
            'Aplikasi latihan keamanan siber untuk mahasiswa. Materi singkat, empat simulator interaktif, dan AI Tutor yang menjawab dengan sumber. Semua skenario memakai data fiktif — tidak ada sistem nyata yang diakses.',
            style: AppText.body(14, c.ink),
          ),
          const SizedBox(height: S.md),
          ClayDivider(),
          const SizedBox(height: S.md),
          ClayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('KREDIT', style: AppText.label(10, c.muted)),
                const SizedBox(height: S.sm),
                for (final row in [
                  ('Tim', 'Kelompok Tacet Discord'),
                  ('Dokumen', 'SKPL v2.5'),
                  ('Versi app', 'v1.0.0 (Prototype)'),
                  ('Platform', 'Flutter · Android'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: S.xs),
                    child: Row(
                      children: [
                        Expanded(child: Text(row.$1, style: AppText.body(13, c.muted))),
                        Text(row.$2, style: AppText.body(13, c.ink, weight: FontWeight.w500)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: S.md),
          ClayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CATATAN', style: AppText.label(10, c.muted)),
                const SizedBox(height: S.xs),
                for (final note in [
                  'Email, domain, dan tautan di simulator Phishing seluruhnya fiktif.',
                  'Query SQL di simulator hanya teks statis; tidak ada database yang dijalankan.',
                  'Chat AI Tutor disimpan maksimal 30 hari, lalu dihapus otomatis.',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: S.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('◆', style: AppText.label(9, c.signal)),
                        const SizedBox(width: S.xs),
                        Expanded(child: Text(note, style: AppText.body(12.5, c.muted))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: S.lg),
          ClayButton(
            'KEMBALI',
            variant: ClayButtonVariant.ghost,
            block: true,
            prefix: '<',
            onPressed: () => context.pop(),
          ),
          const SizedBox(height: S.md),
          Text(
            'Prototipe untuk keperluan akademik, bukan produk komersial.',
            style: AppText.label(9, c.muted),
          ),
        ],
      ),
    );
  }
}
