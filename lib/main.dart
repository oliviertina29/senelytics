import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:senelytics/router.dart';
import 'package:senelytics/theme.dart';
import 'package:senelytics/hive_adapters.dart';
import 'package:senelytics/simulation_models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Hive
  await Hive.initFlutter();

  // Register Hive adapters
  registerHiveAdapters();

  await Hive.openBox<SimulationSession>('simulations');

  runApp(const ProviderScope(child: SenelyticsApp()));
}

class SenelyticsApp extends ConsumerWidget {
  const SenelyticsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Senelytics',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
