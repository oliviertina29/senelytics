import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:senelytics/simulation_models.dart';

import 'package:senelytics/simulation_repository.dart';

// Dio Provider
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(baseUrl: 'https://api.senelytics.ml'));
});

// Hive Box Provider
final simulationBoxProvider = Provider<Box<SimulationSession>>((ref) {
  return Hive.box<SimulationSession>('simulations');
});

// Repository Provider
final simulationRepositoryProvider = Provider<SimulationRepository>((ref) {
  return SimulationRepository(
    ref.watch(dioProvider),
    ref.watch(simulationBoxProvider),
  );
});

// Saved Simulations Provider
final savedSimulationsProvider =
    StateNotifierProvider<SavedSimulationsNotifier, List<SimulationSession>>((
  ref,
) {
  return SavedSimulationsNotifier(ref.watch(simulationRepositoryProvider));
});

class SavedSimulationsNotifier extends StateNotifier<List<SimulationSession>> {
  final SimulationRepository _repository;

  SavedSimulationsNotifier(this._repository) : super([]) {
    loadSimulations();
  }

  void loadSimulations() {
    state = _repository.getSavedSimulations();
  }

  Future<void> save(SimulationSession session) async {
    await _repository.saveSimulation(session);
    loadSimulations();
  }
}
