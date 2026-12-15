import 'package:go_router/go_router.dart';

import '../../features/constellation/presentation/pages/constellation_page.dart';
import '../../features/forge/presentation/pages/forge_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/universe/presentation/pages/universe_page.dart';
import 'app_routes.dart';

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
        final rawId = state.pathParameters['discoveryId'] ?? '';
        return ForgePage(discoveryId: Uri.decodeComponent(rawId));
      },
    ),
  ],
);
