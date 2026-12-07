import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../../data/app_state.dart';
import '../../data/controllers/auth_controller.dart';
import '../widgets/clay_widgets.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  int _step = 0;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _boot();
  }

  Future<void> _boot() async {
    final auth = ref.read(authControllerProvider.notifier);
    for (var i = 1; i <= 3; i++) {
      await Future.delayed(const Duration(milliseconds: 320));
      if (!mounted) return;
      setState(() => _step = i);
    }
    await auth.restore();
    await Future.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    final state = ref.read(authControllerProvider).value;
    if (state is AuthAuthenticated) {
      context.go('/home');
    } else if (!Store.getFlag('onboarded')) {
      context.go('/onboarding');
    } else {
      context.go('/login');
    }
  }

  static const _tasks = [
    'Memuat preferensi tema',
    'Memeriksa token sesi',
    'Menyegarkan token bila perlu',
    'Menyiapkan layar awal',
  ];

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return ClayScaffold(
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 500),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: S.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const ClayChip('P1', fill: true),
                  const Spacer(),
                  Text('v1.0 · PROTOTIPE', style: AppText.label(9, c.muted)),
                ],
              ),
              const Spacer(flex: 3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Mascot(Mascots.relaxed, width: 96, height: 92),
                  const SizedBox(width: S.md),
                  Flexible(
                    child: Text(
                      'SECURITY\nCAT',
                      style: AppText.display(24, c.ink).copyWith(shadows: [
                        Shadow(color: Clay.accent.withValues(alpha: .28), blurRadius: 26, offset: const Offset(0, 4)),
                      ]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: S.lg),
              Text(
                'EXPLORE YOUR MIND.\nMASTER YOUR PATTERNS.\nLEVEL UP YOUR LIFE.',
                style: AppText.label(10, c.muted, spacing: 1.2),
              ),
              const Spacer(flex: 2),
              Container(height: 2, color: c.line),
              const SizedBox(height: S.md),
              Row(
                children: [
                  Text('MEMUAT', style: AppText.label(10, c.ink)),
                  const Spacer(),
                  TypingDots(color: c.signal),
                ],
              ),
              const SizedBox(height: S.sm),
              SegmentedBar(value: _step / 4, segments: 4),
              const SizedBox(height: S.md),
              for (var i = 0; i < _tasks.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: S.xs),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: i < _step
                              ? Clay.accent
                              : i == _step
                              ? Clay.accent3
                              : c.surface,
                          border: Border.all(
                            color: i < _step
                                ? Clay.accentDeep
                                : i == _step
                                ? Clay.accent3Deep
                                : c.line,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: S.sm),
                      Expanded(child: Text(_tasks[i], style: AppText.label(9, c.muted))),
                      Text(
                        i < _step ? 'SIAP' : (i == _step ? 'MEMUAT' : 'MENUNGGU'),
                        style: AppText.label(9, i < _step ? c.signal : c.muted),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: S.lg),
            ],
          ),
        ),
      ),
    );
  }
}
