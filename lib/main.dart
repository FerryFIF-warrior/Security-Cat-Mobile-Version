import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/core/theme/clay.dart';
import 'src/data/app_state.dart';
import 'src/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  // Hydrate auth before the router runs so deep links and reloads keep the session.
  authGate.set(await Store.hasToken());
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ProviderScope(child: SecurityCatApp()));
}

class SecurityCatApp extends ConsumerWidget {
  const SecurityCatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Security Cat',
      theme: buildClayTheme(Brightness.light),
      darkTheme: buildClayTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
