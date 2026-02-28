import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class SimulationParams extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String location;
  @HiveField(2)
  final String crop;
  @HiveField(3)
  final DateTime sowingDate;
  @HiveField(4)
  final double fertilizerDose;
  @HiveField(5)
  final double plantDensity;

  SimulationParams({
    required this.id,
    required this.location,
    required this.crop,
    required this.sowingDate,
    required this.fertilizerDose,
    required this.plantDensity,
  });

  Map<String, dynamic> toJson() {
    return {
      "location": location,
      "crop": crop,
      "sowing_date": sowingDate.toIso8601String().split('T')[0],
      "fertilizer_dose": fertilizerDose,
      "plant_density": plantDensity,
    };
  }
}

@HiveType(typeId: 1)
class SimulationDayResult extends HiveObject {
  @HiveField(0)
  final int day;
  @HiveField(1)
  final double height;
  @HiveField(2)
  final double biomass;
  @HiveField(3)
  final double lai;
  @HiveField(4)
  final double waterStress;
  @HiveField(5)
  final double nitrogenStress;

  SimulationDayResult({
    required this.day,
    required this.height,
    required this.biomass,
    required this.lai,
    required this.waterStress,
    required this.nitrogenStress,
  });

  factory SimulationDayResult.fromJson(Map<String, dynamic> json) {
    return SimulationDayResult(
      day: json['day'],
      height: (json['height'] as num).toDouble(),
      biomass: (json['biomass'] as num).toDouble(),
      lai: (json['lai'] as num).toDouble(),
      waterStress: (json['water_stress'] as num).toDouble(),
      nitrogenStress: (json['nitrogen_stress'] as num).toDouble(),
    );
  }
}

@HiveType(typeId: 2)
class SimulationSession extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final SimulationParams params;
  @HiveField(2)
  final List<SimulationDayResult> results;
  @HiveField(3)
  final DateTime createdAt;

  SimulationSession({
    required this.id,
    required this.params,
    required this.results,
    required this.createdAt,
  });

  double get finalYield {
    if (results.isEmpty) return 0.0;
    // Logique métier simple : Rendement basé sur la biomasse finale
    return results.last.biomass * 0.45; // Indice de récolte fictif
  }
}
