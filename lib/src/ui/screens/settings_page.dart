import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/controllers/auth_controller.dart';
import '../../data/controllers/chat_controllers.dart';
import '../../data/controllers/content_controllers.dart';
import '../widgets/clay_widgets.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _cacheCleared = false;

  Future<void> _clearCache() async {
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-0x · HAPUS CACHE',
      title: 'Hapus cache offline?',
      body:
          'Materi yang tersimpan untuk dibaca offline akan dihapus. Progres akun dan riwayat chat tidak terpengaruh.',
      confirmLabel: 'HAPUS CACHE',
    );
    if (!ok || !mounted) return;
    await Store.clearAllCache();
    if (!mounted) return;
    // Provider memegang salinan memori; buang supaya layar kembali ke server.
    ref.invalidate(modulesProvider);
    ref.invalidate(moduleDetailProvider);
    ref.invalidate(simulationProgressProvider);
    ref.invalidate(badgesProvider);
    ref.invalidate(chatSessionsProvider);
    ref.read(authControllerProvider.notifier).refreshProgression();
    setState(() => _cacheCleared = true);
  }

  Future<void> _logout() async {
    final ok = await showClayDialog(
      context,
      eyebrow: 'D-01 · LOGOUT',
      title: 'Keluar dari akun?',
      body:
          'Token di server dicabut dan sesi lokal dihapus. Kamu perlu login lagi untuk masuk.',
      confirmLabel: 'YA, LOGOUT',
    );
    if (!ok || !mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    // Router mengarahkan ke /login setelah state menjadi Unauthenticated.
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final mode = ref.watch(themeModeProvider);
    final c = Clay.of(context);

    return ClayScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(S.gutter, S.md, S.gutter, S.lg),
        children: [
          TopBack(label: 'Home', onTap: () => context.pop()),
          const SizedBox(height: S.sm),
          const ClayChip('H-17a · SETTINGS'),
          const SizedBox(height: S.sm),
          Text('Pengaturan', style: AppText.head(22, c.ink)),
          const SizedBox(height: 2),
          Text('Preferensi tampil di perangkat ini', style: AppText.label(9, c.muted)),
          const SizedBox(height: S.md),
          ClayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PREFERENSI', style: AppText.label(10, c.muted)),
                const SizedBox(height: S.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notifikasi', style: AppText.body(14, c.ink, weight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                            'Badge baru dan balasan AI Tutor.',
                            style: AppText.body(12, c.muted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            notifications ? 'AKTIF' : 'NONAKTIF',
                            style: AppText.label(9, c.muted),
                          ),
                        ],
                      ),
                    ),
                    _ClaySwitch(
                      value: notifications,
                      onChanged: (value) =>
                          ref.read(notificationsProvider.notifier).set(value),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: S.sm),
                  child: Divider(height: 1, color: c.line.withValues(alpha: .6)),
                ),
                Text('MODE TAMPILAN', style: AppText.body(14, c.ink, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  'Berlaku langsung tanpa menutup aplikasi. Tersimpan di perangkat.',
                  style: AppText.body(12, c.muted),
                ),
                const SizedBox(height: S.sm),
                Row(
                  children: [
                    Expanded(
                      child: PickCard(
                        selected: mode == ThemeMode.light,
                        onTap: () =>
                            ref.read(themeModeProvider.notifier).setMode(ThemeMode.light),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('White', style: AppText.label(13, c.ink)),
                            const SizedBox(height: 2),
                            Text('Tampilan utama, kontras terang.', style: AppText.body(11.5, c.muted)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: S.xs),
                    Expanded(
                      child: PickCard(
                        selected: mode == ThemeMode.dark,
                        onTap: () => ref.read(themeModeProvider.notifier).setMode(ThemeMode.dark),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dark', style: AppText.label(13, c.ink)),
                            const SizedBox(height: 2),
                            Text('Latar gelap, aksen neon tetap.', style: AppText.body(11.5, c.muted)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: S.xs),
                Text(
                  'MODE AKTIF · ${mode == ThemeMode.dark ? 'DARK' : 'WHITE'}',
                  style: AppText.label(9, c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: S.md),
          ClayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DATA & APLIKASI', style: AppText.label(10, c.muted)),
                const SizedBox(height: S.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hapus cache', style: AppText.body(14, c.ink, weight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                            'Materi dan daftar yang tersimpan offline. Progres akun tidak terhapus.',
                            style: AppText.body(12, c.muted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _cacheCleared ? 'CACHE DIBERSIHKAN' : 'CACHE TERSIMPAN DI PERANGKAT',
                            style: AppText.label(9, _cacheCleared ? c.successText : c.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: S.sm),
                    ClayButton(
                      'HAPUS',
                      compact: true,
                      showSuffix: false,
                      prefix: '>',
                      variant: ClayButtonVariant.danger,
                      onPressed: _cacheCleared ? null : _clearCache,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: S.sm),
                  child: Divider(height: 1, color: c.line.withValues(alpha: .6)),
                ),
                GestureDetector(
                  onTap: () => context.push('/settings/about'),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tentang app', style: AppText.body(14, c.ink, weight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text('Logo, kredit, dan versi dokumen.', style: AppText.body(12, c.muted)),
                          ],
                        ),
                      ),
                      Text('>', style: AppText.label(14, c.muted)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: S.sm),
                  child: Divider(height: 1, color: c.line.withValues(alpha: .6)),
                ),
                Row(
                  children: [
                    Expanded(child: Text('Versi app', style: AppText.body(14, c.ink, weight: FontWeight.w600))),
                    Text('v1.0.0 (Prototype)', style: AppText.label(10, c.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: S.lg),
          Text('AKUN', style: AppText.label(10, c.muted)),
          const SizedBox(height: S.xs),
          ClayButton(
            'LOGOUT',
            variant: ClayButtonVariant.danger,
            block: true,
            onPressed: _logout,
          ),
          const SizedBox(height: S.xs),
          Text(
            'Logout mencabut token di server dan menghapus sesi lokal.',
            style: AppText.label(9, c.muted),
          ),
          const SizedBox(height: S.md),
          Text(
            'Mode gelap hanya pilihan tampilan. Data dan progres tetap sama.',
            style: AppText.label(9, c.muted),
          ),
        ],
      ),
    );
  }
}

class _ClaySwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ClaySwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 58,
        height: 32,
        padding: const EdgeInsets.all(3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? Clay.accent : c.inset,
          border: Border.all(color: value ? Clay.accentDeep : c.line, width: 2),
          borderRadius: BorderRadius.circular(R.pill),
        ),
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: c.surface,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: c.shadowKey, blurRadius: 4, offset: const Offset(0, 2))],
          ),
        ),
      ),
    );
  }
}
