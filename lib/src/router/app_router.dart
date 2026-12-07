import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/controllers/auth_controller.dart';
import '../data/models.dart';
import '../ui/screens/about_page.dart';
import '../ui/screens/ai_tutor_page.dart';
import '../ui/screens/badges_page.dart';
import '../ui/screens/chat_room_page.dart';
import '../ui/screens/home_page.dart';
import '../ui/screens/login_page.dart';
import '../ui/screens/materi_detail_page.dart';
import '../ui/screens/materi_page.dart';
import '../ui/screens/onboarding_page.dart';
import '../ui/screens/profil_page.dart';
import '../ui/screens/progress_page.dart';
import '../ui/screens/register_page.dart';
import '../ui/screens/settings_page.dart';
import '../ui/screens/simulasi_page.dart';
import '../ui/screens/simulator_intro_page.dart';
import '../ui/screens/simulator_play_page.dart';
import '../ui/screens/simulator_result_page.dart';
import '../ui/screens/splash_page.dart';
import '../ui/shell/app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Route map from ListKebutuhanHalaman §3. Guard memakai `AuthController`.
final appRouterProvider = Provider<GoRouter>((ref) {
  // GoRouter butuh Listenable; AuthController tidak. Counter cukup sebagai pemicu.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (previous, next) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      // Splash yang memutuskan tujuan selama boot dan validasi token.
      if (auth.isLoading) return null;
      final authed = auth.value is AuthAuthenticated;
      final location = state.matchedLocation;
      const public = {'/splash', '/onboarding', '/login', '/register'};
      if (!authed && !public.contains(location)) return '/login';
      if (authed && (location == '/login' || location == '/register')) {
        return '/home';
      }
      return null;
    },
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterPage()),

    // H-05 — five persistent tabs.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (context, state) => const HomePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/materi',
              builder: (context, state) => const MateriPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/simulasi',
              builder: (context, state) => const SimulasiPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/ai', builder: (context, state) => const AiTutorPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profil',
              builder: (context, state) => const ProfilPage(),
            ),
          ],
        ),
      ],
    ),

    // H-08
    GoRoute(
      path: '/materi/:id',
      builder: (context, state) =>
          MateriDetailPage(moduleId: state.pathParameters['id']!),
    ),

    // H-10…H-21 — intro, landscape play, result.
    GoRoute(
      path: '/simulasi/:sim/intro',
      builder: (context, state) =>
          SimulatorIntroPage(sim: state.pathParameters['sim']!),
    ),
    GoRoute(
      path: '/simulasi/:sim/play',
      builder: (context, state) => SimulatorPlayPage(
        sim: state.pathParameters['sim']!,
        difficulty: DifficultyX.parse(state.uri.queryParameters['d']),
      ),
    ),
    GoRoute(
      path: '/simulasi/:sim/result',
      builder: (context, state) => SimulatorResultPage(
        sim: state.pathParameters['sim']!,
        result: state.extra is SimResult ? state.extra as SimResult : null,
      ),
    ),

    // H-13a
    GoRoute(
      path: '/ai/session/:id',
      builder: (context, state) =>
          ChatRoomPage(sessionId: state.pathParameters['id']!),
    ),

    // H-15a / H-16a
    GoRoute(
      path: '/profil/progress',
      builder: (context, state) => const ProgressPage(),
    ),
    GoRoute(
      path: '/profil/badges',
      builder: (context, state) => const BadgesPage(),
    ),

    // H-17a / H-18a
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    GoRoute(
      path: '/settings/about',
      builder: (context, state) => const AboutPage(),
    ),
  ],
  );
});
