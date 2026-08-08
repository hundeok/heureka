import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router/app_router.dart';
import 'app/theme/universe_theme.dart';
import 'core/debug/startup_profile_probe.dart';

void main() {
  StartupProfileProbe.start();
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: HeurekaApp()));
}

class HeurekaApp extends StatelessWidget {
  const HeurekaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'HEUREKA',
      theme: HeurekaTokens.materialTheme(),
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
