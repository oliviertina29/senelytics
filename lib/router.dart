import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:senelytics/simulation_models.dart';
import 'package:senelytics/comparison_screen.dart';
import 'package:senelytics/home_config_screens.dart';
import 'package:senelytics/visualization_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
          path: '/config', builder: (context, state) => const ConfigScreen()),
      GoRoute(
        path: '/visualize',
        builder: (context, state) {
          final session = state.extra as SimulationSession;
          return VisualizationScreen(session: session);
        },
      ),
      GoRoute(
        path: '/compare',
        builder: (context, state) => const ComparisonScreen(),
      ),
    ],
  );
});
