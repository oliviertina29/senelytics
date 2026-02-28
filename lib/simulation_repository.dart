import 'dart:math';
import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:senelytics/simulation_models.dart';

class SimulationRepository {
  final Dio _dio;
  final Box<SimulationSession> _box;

  SimulationRepository(this._dio, this._box);

  Future<List<SimulationDayResult>> runSimulation(
    SimulationParams params,
  ) async {
    try {
      // En production :
      // final response = await _dio.post('/simulate', data: params.toJson());
      // return (response.data as List).map((e) => SimulationDayResult.fromJson(e)).toList();

      // Pour la démo : Mock des données
      await Future.delayed(
        const Duration(seconds: 2),
      ); // Simuler latence réseau
      return _generateMockData(params);
    } catch (e) {
      // Si erreur réseau, on pourrait vérifier le cache, mais ici c'est une nouvelle simulation
      rethrow;
    }
  }

  Future<void> saveSimulation(SimulationSession session) async {
    await _box.put(session.id, session);
  }

  List<SimulationSession> getSavedSimulations() {
    return _box.values.toList();
  }

  // Générateur de données fictives pour la démo
  List<SimulationDayResult> _generateMockData(SimulationParams params) {
    List<SimulationDayResult> results = [];
    double currentHeight = 5.0;
    double currentBiomass = 10.0;
    Random rng = Random();

    // Facteurs basés sur les inputs
    double growthRate = params.fertilizerDose / 100.0;
    bool isStress = params.location == "Mopti"; // Mopti est plus sec

    for (int i = 1; i <= 120; i++) {
      // Logique métier simplifiée
      double waterStress = isStress && i > 60 ? 0.7 : 0.1;
      double nitrogenStress =
          params.fertilizerDose < 30 && i > 40 ? 0.65 : 0.05;

      // Croissance logistique simple
      double dailyGrowth =
          (150 - currentHeight) * 0.05 * (1 - waterStress) * (1 + growthRate);
      currentHeight += dailyGrowth;
      currentBiomass += dailyGrowth * 2.5;

      results.add(
        SimulationDayResult(
          day: i,
          height: currentHeight,
          biomass: currentBiomass,
          lai: currentHeight / 50.0,
          waterStress: waterStress,
          nitrogenStress: nitrogenStress,
        ),
      );
    }
    return results;
  }
}
