import 'package:hive/hive.dart';

// ============================================
// PARAMÈTRES DU SOL (APSIM Soil Module)
// ============================================

@HiveType(typeId: 10)
class SoilParameters extends HiveObject {
  @HiveField(0)
  final String soilType; // Type de sol

  @HiveField(1)
  final double organicCarbon; // % Carbone organique
  @HiveField(2)
  final double totalNitrogen; // % Azote total
  @HiveField(3)
  final double clayContent; // % Argile
  @HiveField(4)
  final double siltContent; // % Limon
  @HiveField(5)
  final double sandContent; // % Sable

  // Propriétés hydriques
  @HiveField(6)
  final double saturation; // % Saturation (volumétrique)
  @HiveField(7)
  final double fieldCapacity; // % Capacité au champ
  @HiveField(8)
  final double wiltingPoint; // % Point de flétrissement
  @HiveField(9)
  final double bulkDensity; // g/cm³ Densité apparente

  // Nitrate et ammoniac (kg/ha)
  @HiveField(10)
  final double nitrateN;
  @HiveField(11)
  final double ammoniumN;

  // Profondeur du sol (mm)
  @HiveField(12)
  final double soilDepth;

  SoilParameters({
    required this.soilType,
    required this.organicCarbon,
    required this.totalNitrogen,
    required this.clayContent,
    required this.siltContent,
    required this.sandContent,
    required this.saturation,
    required this.fieldCapacity,
    required this.wiltingPoint,
    required this.bulkDensity,
    required this.nitrateN,
    required this.ammoniumN,
    required this.soilDepth,
  });

  // Précipitations moyennes du sol (mm)
  double get plantAvailableWater =>
      (fieldCapacity - wiltingPoint) * soilDepth / 100;

  // Type de texture du sol
  String get textureClass {
    if (clayContent >= 40) return 'Argile';
    if (clayContent >= 20) return 'Argilo-limoneux';
    if (siltContent >= 40) return 'Limoneux';
    if (sandContent >= 70) return 'Sableux';
    return 'Loameux';
  }

  static SoilParameters defaultSoil() {
    return SoilParameters(
      soilType: 'Sandy loam',
      organicCarbon: 0.8,
      totalNitrogen: 0.08,
      clayContent: 15,
      siltContent: 25,
      sandContent: 60,
      saturation: 45,
      fieldCapacity: 25,
      wiltingPoint: 10,
      bulkDensity: 1.5,
      nitrateN: 30,
      ammoniumN: 10,
      soilDepth: 1200, // 1.2m
    );
  }

  Map<String, dynamic> toJson() => {
        'soil_type': soilType,
        'organic_carbon': organicCarbon,
        'total_nitrogen': totalNitrogen,
        'clay': clayContent,
        'silt': siltContent,
        'sand': sandContent,
        'saturation': saturation,
        'field_capacity': fieldCapacity,
        'wilting_point': wiltingPoint,
        'bulk_density': bulkDensity,
        'no3_n': nitrateN,
        'nh4_n': ammoniumN,
        'depth': soilDepth,
      };
}

// ============================================
// DONNÉES MÉTÉO JOURNALIÈRES (APSIM Weather)
// ============================================

@HiveType(typeId: 11)
class DailyWeather extends HiveObject {
  @HiveField(0)
  final int dayOfYear;
  @HiveField(1)
  final double rainfall; // mm
  @HiveField(2)
  final double maxTemp; // °C
  @HiveField(3)
  final double minTemp; // °C
  @HiveField(4)
  final double radiation; // MJ/m²
  @HiveField(5)
  final double humidity; // %
  @HiveField(6)
  final double windSpeed; // m/s

  DailyWeather({
    required this.dayOfYear,
    required this.rainfall,
    required this.maxTemp,
    required this.minTemp,
    required this.radiation,
    required this.humidity,
    required this.windSpeed,
  });

  double get meanTemp => (maxTemp + minTemp) / 2;

  // Température de base pour les cultures tropicales (10°C)
  double get gdd {
    double baseTemp = 10.0;
    double tempEffect = meanTemp - baseTemp;
    return tempEffect > 0 ? tempEffect : 0;
  }

  factory DailyWeather.fromJson(Map<String, dynamic> json) {
    return DailyWeather(
      dayOfYear: json['day'],
      rainfall: (json['rain'] as num?)?.toDouble() ?? 0,
      maxTemp: (json['max_temp'] as num?)?.toDouble() ?? 30,
      minTemp: (json['min_temp'] as num?)?.toDouble() ?? 20,
      radiation: (json['radn'] as num?)?.toDouble() ?? 20,
      humidity: (json['humidity'] as num?)?.toDouble() ?? 60,
      windSpeed: (json['wind'] as num?)?.toDouble() ?? 2,
    );
  }

  Map<String, dynamic> toJson() => {
        'day': dayOfYear,
        'rain': rainfall,
        'max_temp': maxTemp,
        'min_temp': minTemp,
        'radn': radiation,
        'humidity': humidity,
        'wind': windSpeed,
      };
}

// ============================================
// PARAMÈTRES DE LA CULTURE (APSIM Crop Module)
// ============================================

@HiveType(typeId: 12)
class CropParameters extends HiveObject {
  @HiveField(0)
  final String cropType;

  // Phénologie (jours)
  @HiveField(1)
  final double thermalTimeToEmergence;
  @HiveField(2)
  final double thermalTimeToFlowering;
  @HiveField(3)
  final double thermalTimeToMaturity;

  // Paramètres de croissance
  @HiveField(4)
  final double radiationUseEfficiency; // g/MJ
  @HiveField(5)
  final double conversionEfficiency; // biomasse assimilée
  @HiveField(6)
  final double harvestIndex; // indice de récolte

  // Besoins en eau
  @HiveField(7)
  final double kcMid; // coeff-cultural mi-saison
  @HiveField(8)
  final double kcEnd; // coeff-cultural fin saison
  @HiveField(9)
  final double rootDepthMax; // mm

  // Besoins en azote
  @HiveField(10)
  final double nitrogenUptakeMax;
  @HiveField(11)
  final double criticalNConcentration;

  // Températures critiques
  @HiveField(12)
  final double baseTemp;
  @HiveField(13)
  final double optTemp;
  @HiveField(14)
  final double maxTemp;

  CropParameters({
    required this.cropType,
    required this.thermalTimeToEmergence,
    required this.thermalTimeToFlowering,
    required this.thermalTimeToMaturity,
    required this.radiationUseEfficiency,
    required this.conversionEfficiency,
    required this.harvestIndex,
    required this.kcMid,
    required this.kcEnd,
    required this.rootDepthMax,
    required this.nitrogenUptakeMax,
    required this.criticalNConcentration,
    required this.baseTemp,
    required this.optTemp,
    required this.maxTemp,
  });

  static CropParameters getDefault(String crop) {
    switch (crop.toLowerCase()) {
      case 'mil':
        return CropParameters(
          cropType: 'Mil',
          thermalTimeToEmergence: 100,
          thermalTimeToFlowering: 900,
          thermalTimeToMaturity: 1600,
          radiationUseEfficiency: 1.5,
          conversionEfficiency: 0.72,
          harvestIndex: 0.35,
          kcMid: 1.0,
          kcEnd: 0.4,
          rootDepthMax: 1500,
          nitrogenUptakeMax: 3.0,
          criticalNConcentration: 0.02,
          baseTemp: 10,
          optTemp: 30,
          maxTemp: 45,
        );
      case 'sorgho':
        return CropParameters(
          cropType: 'Sorgho',
          thermalTimeToEmergence: 120,
          thermalTimeToFlowering: 950,
          thermalTimeToMaturity: 1700,
          radiationUseEfficiency: 1.6,
          conversionEfficiency: 0.72,
          harvestIndex: 0.40,
          kcMid: 1.1,
          kcEnd: 0.4,
          rootDepthMax: 1800,
          nitrogenUptakeMax: 3.5,
          criticalNConcentration: 0.018,
          baseTemp: 10,
          optTemp: 32,
          maxTemp: 45,
        );
      case 'mais':
        return CropParameters(
          cropType: 'Maïs',
          thermalTimeToEmergence: 120,
          thermalTimeToFlowering: 1000,
          thermalTimeToMaturity: 1800,
          radiationUseEfficiency: 1.8,
          conversionEfficiency: 0.72,
          harvestIndex: 0.50,
          kcMid: 1.2,
          kcEnd: 0.4,
          rootDepthMax: 2000,
          nitrogenUptakeMax: 4.0,
          criticalNConcentration: 0.015,
          baseTemp: 10,
          optTemp: 30,
          maxTemp: 45,
        );
      case 'arachide':
        return CropParameters(
          cropType: 'Arachide',
          thermalTimeToEmergence: 100,
          thermalTimeToFlowering: 700,
          thermalTimeToMaturity: 1400,
          radiationUseEfficiency: 1.4,
          conversionEfficiency: 0.70,
          harvestIndex: 0.45,
          kcMid: 1.0,
          kcEnd: 0.5,
          rootDepthMax: 1200,
          nitrogenUptakeMax: 3.0,
          criticalNConcentration: 0.025,
          baseTemp: 12,
          optTemp: 30,
          maxTemp: 42,
        );
      default:
        return CropParameters.getDefault('mil');
    }
  }

  Map<String, dynamic> toJson() => {
        'crop': cropType,
        'tt_emergence': thermalTimeToEmergence,
        'tt_flowering': thermalTimeToFlowering,
        'tt_maturity': thermalTimeToMaturity,
        'rue': radiationUseEfficiency,
        'eff_conversion': conversionEfficiency,
        'hi': harvestIndex,
        'kc_mid': kcMid,
        'kc_end': kcEnd,
        'root_depth': rootDepthMax,
        'n_uptake_max': nitrogenUptakeMax,
        'n_crit': criticalNConcentration,
      };
}

// ============================================
// PRATIQUES AGRICOLES (APSIM Management)
// ============================================

@HiveType(typeId: 13)
class ManagementPractices extends HiveObject {
  // Semis
  @HiveField(0)
  final DateTime sowingDate;
  @HiveField(1)
  final double sowingDepth; // mm
  @HiveField(2)
  final double plantDensity; // plants/m²

  // Fertilisation
  @HiveField(3)
  final List<FertilizerApplication> fertilizerApplications;

  // Irrigation
  @HiveField(4)
  final List<IrrigationApplication> irrigationApplications;

  // Travail du sol
  @HiveField(5)
  final List<TillageOperation> tillageOperations;

  // Résidus de culture
  @HiveField(6)
  final double residueManagement; // 0-1

  // Rotation précédente
  @HiveField(7)
  final String previousCrop;

  ManagementPractices({
    required this.sowingDate,
    required this.sowingDepth,
    required this.plantDensity,
    required this.fertilizerApplications,
    required this.irrigationApplications,
    required this.tillageOperations,
    required this.residueManagement,
    required this.previousCrop,
  });

  static ManagementPractices defaultPractices() {
    return ManagementPractices(
      sowingDate: DateTime.now(),
      sowingDepth: 30,
      plantDensity: 25,
      fertilizerApplications: [
        FertilizerApplication(
          date: DateTime.now(),
          amount: 50,
          type: FertilizerType.urea,
          method: ApplicationMethod.broadcast,
        ),
      ],
      irrigationApplications: [],
      tillageOperations: [],
      residueManagement: 0.3,
      previousCrop: 'none',
    );
  }

  Map<String, dynamic> toJson() => {
        'sowing_date': sowingDate.toIso8601String(),
        'sowing_depth': sowingDepth,
        'plant_density': plantDensity,
        'fertilizer': fertilizerApplications.map((f) => f.toJson()).toList(),
        'irrigation': irrigationApplications.map((i) => i.toJson()).toList(),
        'residue': residueManagement,
        'previous_crop': previousCrop,
      };
}

@HiveType(typeId: 14)
class FertilizerApplication extends HiveObject {
  @HiveField(0)
  final DateTime date;
  @HiveField(1)
  final double amount; // kg/ha
  @HiveField(2)
  final FertilizerType type;
  @HiveField(3)
  final ApplicationMethod method;

  FertilizerApplication({
    required this.date,
    required this.amount,
    required this.type,
    required this.method,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'amount': amount,
        'type': type.name,
        'method': method.name,
      };
}

enum FertilizerType { urea, dap, npk, ammoniumNitrate, manure }

enum ApplicationMethod { broadcast, banding, foliar }

@HiveType(typeId: 15)
class IrrigationApplication extends HiveObject {
  @HiveField(0)
  final DateTime date;
  @HiveField(1)
  final double amount; // mm
  @HiveField(2)
  final String method;

  IrrigationApplication({
    required this.date,
    required this.amount,
    required this.method,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'amount': amount,
        'method': method,
      };
}

@HiveType(typeId: 16)
class TillageOperation extends HiveObject {
  @HiveField(0)
  final DateTime date;
  @HiveField(1)
  final String type;
  @HiveField(2)
  final double depth;

  TillageOperation({
    required this.date,
    required this.type,
    required this.depth,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'type': type,
        'depth': depth,
      };
}

// ============================================
// PARAMÈTRES COMPLETS DE SIMULATION APSIM
// ============================================

@HiveType(typeId: 17)
class ApsimSimulationParams extends HiveObject {
  @HiveField(0)
  final String id;

  // Localisation
  @HiveField(1)
  final String location;
  @HiveField(2)
  final double latitude;
  @HiveField(3)
  final double longitude;
  @HiveField(4)
  final double altitude;

  // Paramètres du sol
  @HiveField(5)
  final SoilParameters soil;

  // Données météo (série temporelle)
  @HiveField(6)
  final List<DailyWeather> weather;

  // Paramètres culture
  @HiveField(7)
  final CropParameters crop;

  // Pratiques culturales
  @HiveField(8)
  final ManagementPractices management;

  // Date de début et durée
  @HiveField(9)
  final DateTime startDate;
  @HiveField(10)
  final int duration; // jours

  ApsimSimulationParams({
    required this.id,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.soil,
    required this.weather,
    required this.crop,
    required this.management,
    required this.startDate,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'altitude': altitude,
        'soil': soil.toJson(),
        'weather': weather.map((w) => w.toJson()).toList(),
        'crop': crop.toJson(),
        'management': management.toJson(),
        'start_date': startDate.toIso8601String(),
        'duration': duration,
      };

  // Créer une simulation APSIM simplifiée à partir des anciens paramètres
  factory ApsimSimulationParams.fromBasic(
    String id,
    String location,
    String cropType,
    DateTime sowingDate,
    double fertilizerDose,
    double plantDensity,
  ) {
    return ApsimSimulationParams(
      id: id,
      location: location,
      latitude: _getLocationLat(location),
      longitude: _getLocationLon(location),
      altitude: 300,
      soil: SoilParameters.defaultSoil(),
      weather: [], // Sera généré
      crop: CropParameters.getDefault(cropType),
      management: ManagementPractices(
        sowingDate: sowingDate,
        sowingDepth: 30,
        plantDensity: plantDensity,
        fertilizerApplications: [
          FertilizerApplication(
            date: sowingDate.add(const Duration(days: 30)),
            amount: fertilizerDose,
            type: FertilizerType.urea,
            method: ApplicationMethod.broadcast,
          ),
        ],
        irrigationApplications: [],
        tillageOperations: [],
        residueManagement: 0.3,
        previousCrop: 'none',
      ),
      startDate: sowingDate,
      duration: 120,
    );
  }

  static double _getLocationLat(String loc) {
    switch (loc) {
      case 'Bamako':
        return 12.65;
      case 'Sikasso':
        return 11.42;
      case 'Ségou':
        return 13.43;
      case 'Mopti':
        return 14.50;
      default:
        return 12.65;
    }
  }

  static double _getLocationLon(String loc) {
    switch (loc) {
      case 'Bamako':
        return -8.0;
      case 'Sikasso':
        return -5.7;
      case 'Ségou':
        return -4.2;
      case 'Mopti':
        return -4.2;
      default:
        return -8.0;
    }
  }
}

// ============================================
// RÉSULTATS JOURNALIERS APSIM
// ============================================

@HiveType(typeId: 18)
class ApsimDailyResult extends HiveObject {
  @HiveField(0)
  final int day;
  @HiveField(1)
  final DateTime date;

  // Phénologie
  @HiveField(2)
  final String stage; // seedling, vegetative, flowering, maturity
  @HiveField(3)
  final double accumulatedGdd;
  @HiveField(4)
  final double leafAreaIndex;

  // Croissance
  @HiveField(5)
  final double totalBiomass; // kg/ha
  @HiveField(6)
  final double grainBiomass; // kg/ha
  @HiveField(7)
  final double rootBiomass;
  @HiveField(8)
  final double stemBiomass;
  @HiveField(9)
  final double leafBiomass;
  @HiveField(10)
  final double plantHeight; // cm

  // Eau du sol
  @HiveField(11)
  final double soilWater; // mm
  @HiveField(12)
  final double soilWaterExtract; // mm
  @HiveField(13)
  final double transpiration; // mm
  @HiveField(14)
  final double evaporation; // mm
  @HiveField(15)
  final double runoff; // mm
  @HiveField(16)
  final double drainage; // mm

  // Azote
  @HiveField(17)
  final double soilNitrate; // kg/ha
  @HiveField(18)
  final double plantNitrogen; // kg/ha
  @HiveField(19)
  final double nitrogenUptake; // kg/ha
  @HiveField(20)
  final double nitrogenTranslocation; // kg/ha

  // Stress
  @HiveField(21)
  final double waterStress; // 0-1
  @HiveField(22)
  final double nitrogenStress; // 0-1
  @HiveField(23)
  final double temperatureStress; // 0-1

  // Rendement
  @HiveField(24)
  final double yield_; // kg/ha (final)

  // Météo du jour
  @HiveField(25)
  final double rainfall;
  @HiveField(26)
  final double maxTemp;
  @HiveField(27)
  final double minTemp;

  ApsimDailyResult({
    required this.day,
    required this.date,
    required this.stage,
    required this.accumulatedGdd,
    required this.leafAreaIndex,
    required this.totalBiomass,
    required this.grainBiomass,
    required this.rootBiomass,
    required this.stemBiomass,
    required this.leafBiomass,
    required this.plantHeight,
    required this.soilWater,
    required this.soilWaterExtract,
    required this.transpiration,
    required this.evaporation,
    required this.runoff,
    required this.drainage,
    required this.soilNitrate,
    required this.plantNitrogen,
    required this.nitrogenUptake,
    required this.nitrogenTranslocation,
    required this.waterStress,
    required this.nitrogenStress,
    required this.temperatureStress,
    required this.yield_,
    required this.rainfall,
    required this.maxTemp,
    required this.minTemp,
  });

  double get biomassBeforeGrain => totalBiomass - grainBiomass;
}

@HiveType(typeId: 19)
class ApsimSimulationResult extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final ApsimSimulationParams params;
  @HiveField(2)
  final List<ApsimDailyResult> dailyResults;
  @HiveField(3)
  final DateTime createdAt;

  ApsimSimulationResult({
    required this.id,
    required this.params,
    required this.dailyResults,
    required this.createdAt,
  });

  double get finalYield => dailyResults.isEmpty ? 0.0 : dailyResults.last.yield_;
  double get maxBiomass => dailyResults.isEmpty
       ? 0.0
      : dailyResults.map((r) => r.totalBiomass).reduce((a, b) => a > b ? a : b);
  double get totalRainfall =>
      dailyResults.fold(0.0, (sum, r) => sum + r.rainfall);
  double get totalTranspiration =>
      dailyResults.fold(0.0, (sum, r) => sum + r.transpiration);
  double get averageWaterStress =>
      dailyResults.fold(0.0, (sum, r) => sum + r.waterStress) /
      dailyResults.length;
  double get averageNitrogenStress =>
      dailyResults.fold(0.0, (sum, r) => sum + r.nitrogenStress) /
      dailyResults.length;
}
