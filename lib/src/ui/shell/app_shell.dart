import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/clay.dart';
import '../widgets/clay_widgets.dart';

class ClayNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const ClayNavBar({super.key, required this.currentIndex, required this.onTap});

  static const _tabs = [
    ('home', 'Home', PixelSprites.home),
    ('materi', 'Materi', PixelSprites.materi),
    ('simulasi', 'Simulasi', PixelSprites.simulasi),
    ('ai', 'AI Tutor', PixelSprites.ai),
    ('profil', 'Profil', PixelSprites.profil),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Clay.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line, width: 3)),
        boxShadow: [
          BoxShadow(color: c.shadow, blurRadius: 24, offset: const Offset(0, -10)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 34,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == currentIndex ? Clay.accent : Colors.transparent,
                            border: i == currentIndex
                                ? Border.all(color: Clay.accentDeep, width: 2)
                                : null,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: i == currentIndex
                                ? [const BoxShadow(color: Clay.accentDeep, offset: Offset(0, 3), blurRadius: 0)]
                                : null,
                          ),
                          child: PixelIcon(
                            _tabs[i].$3,
                            size: 20,
                            color: i == currentIndex ? Clay.accentInk : c.muted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _tabs[i].$2,
                          style: AppText.label(
                            8.5,
                            i == currentIndex ? c.ink : c.muted,
                            spacing: .2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const AppShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    return ClayScaffold(
      bottomNav: ClayNavBar(
        currentIndex: shell.currentIndex,
        onTap: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
      ),
      child: shell,
    );
  }
}
