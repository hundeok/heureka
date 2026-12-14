import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/router/app_router.dart';
import 'app/theme/universe_theme.dart';
import 'core/debug/startup_profile_probe.dart';

void main() {
  StartupProfileProbe.start();
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: HeurekaApp()));
}

class HeurekaApp extends StatefulWidget {
  const HeurekaApp({super.key});

  @override
  State<HeurekaApp> createState() => _HeurekaAppState();
}

class _HeurekaAppState extends State<HeurekaApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'HEUREKA',
      theme: HeurekaTokens.materialTheme(),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
