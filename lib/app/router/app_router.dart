import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/constellation/presentation/pages/constellation_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/universe/presentation/pages/universe_page.dart';
import 'app_routes.dart';

// Placeholder widgets until implemented
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}

GoRouter createAppRouter() => GoRouter(
  initialLocation: AppRoutes.universe,
  routes: [
    GoRoute(
      path: AppRoutes.universe,
      builder: (context, state) => const UniversePage(),
    ),
    GoRoute(
      path: AppRoutes.constellation,
      builder: (context, state) => const ConstellationPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '${AppRoutes.forge}/:discoveryId',
      builder: (context, state) {
        final discoveryId = state.pathParameters['discoveryId'];
        return PlaceholderPage('Forge: $discoveryId');
      },
    ),
  ],
);
