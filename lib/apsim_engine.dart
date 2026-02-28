import 'dart:math';
import 'package:senelytics/apsim_models.dart';

/// Moteur de simulation APSIM
/// Simule les processus biophysiques du système sol-plante-atmosphère
/// Basé sur les principes agronomiques réels d'APSIM (Agricultural Production Systems sIMulator)
class ApsimEngine {
  final ApsimSimulationParams params;
  final Random _random = Random();

  // État du sol
  double _soilWater = 0;
  double _soilNitrate = 0;
  double _soilAmmonium = 0;

  // État de la plante
  double _accumulatedGdd = 0;
  double _totalBiomass = 0;
  double _leafBiomass = 0;
  double _stemBiomass = 0;
  double _rootBiomass = 0;
  double _grainBiomass = 0;
  double _plantHeight = 0;
  double _leafAreaIndex = 0;
  double _rootDepth = 0;
  double _plantNitrogen = 0;

  // Stade phénologique
  String _stage = 'sowing';

  // Résultat journalier
  final List<ApsimDailyResult> _dailyResults = [];

  // Pourcentage d'azote dans le grain (variable par culture)
  double get _grainNConcentration {
    switch (params.crop.cropType) {
      case 'Mil':
        return 0.015; // 1.5% N dans le grain
      case 'Sorgho':
        return 0.018;
      case 'Maïs':
        return 0.014;
      case 'Arachide':
        return 0.035; // Plus protéines
      default:
        return 0.015;
    }
  }

  ApsimEngine(this.params) {
    // Initialiser l'état du sol
    _soilWater = params.soil.fieldCapacity * params.soil.soilDepth / 100 * 0.5;
    _soilNitrate = params.soil.nitrateN;
    _soilAmmonium = params.soil.ammoniumN;
  }

  /// Exécuter la simulation complète
  List<ApsimDailyResult> run() {
    // Générer les données météo si non fournies
    List<DailyWeather> weather =
        params.weather.isEmpty ? _generateWeather() : params.weather;

    // Itérer sur chaque jour
    for (int i = 0; i < params.duration; i++) {
      DateTime currentDate = params.startDate.add(Duration(days: i));
      DailyWeather dayWeather =
          i < weather.length ? weather[i] : _generateTypicalDay(currentDate);

      // Appliquer la fertilisation du jour
      _applyFertilization(currentDate);

      // Appliquer l'irrigation du jour
      _applyIrrigation(currentDate);

      // Exécuter les modules APSIM
      _runPhenology(dayWeather);
      _runSoilWaterBalance(dayWeather);
      _runNitrogenCycle(dayWeather);
      _runCropGrowth(dayWeather);

      // Enregistrer le résultat
      _dailyResults.add(_createDailyResult(i, currentDate, dayWeather));
    }

    return _dailyResults;
  }

  /// Appliquer la fertilisation
  void _applyFertilization(DateTime date) {
    for (var fert in params.management.fertilizerApplications) {
      if (_isSameDay(fert.date, date)) {
        // Ajouter l'azote au sol
        // L'urée (46-0-0) se décompose en ammoniac puis en nitrate
        double nitrogenAdded =
            fert.amount * _getFertilizerNitrogenContent(fert.type);

        // 50% immediate as ammonium, 50% as nitrate after hydrolysis
        _soilAmmonium += nitrogenAdded * 0.5;
        _soilNitrate += nitrogenAdded * 0.5;
      }
    }
  }

  double _getFertilizerNitrogenContent(FertilizerType type) {
    switch (type) {
      case FertilizerType.urea:
        return 0.46; // 46% N
      case FertilizerType.dap:
        return 0.18; // 18% N (et 46% P2O5)
      case FertilizerType.npk:
        return 0.15; // Assume NPK 15-15-15
      case FertilizerType.ammoniumNitrate:
        return 0.33; // 33% N
      case FertilizerType.manure:
        return 0.02; // 2% N average manure
    }
  }

  /// Appliquer l'irrigation
  void _applyIrrigation(DateTime date) {
    for (var irr in params.management.irrigationApplications) {
      if (_isSameDay(irr.date, date)) {
        _soilWater += irr.amount;
        // Limiter à la capacité au champ
        double maxWater = params.soil.saturation * params.soil.soilDepth / 100;
        _soilWater = _soilWater.clamp(0, maxWater);
      }
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Module de phénologie - Détermine le stade de développement de la culture
  void _runPhenology(DailyWeather weather) {
    double gdd = weather.gdd;
    _accumulatedGdd += gdd;

    final crop = params.crop;
    double relativeStage = _accumulatedGdd / crop.thermalTimeToMaturity;

    if (_accumulatedGdd < crop.thermalTimeToEmergence) {
      _stage = 'sowing';
    } else if (relativeStage < 0.25) {
      _stage = 'vegetative'; // Croissance végétative
    } else if (relativeStage < 0.5) {
      _stage = 'flowering'; // Floraison
    } else if (relativeStage < 0.8) {
      _stage = 'grain_fill'; // Remplissage du grain
    } else {
      _stage = 'maturity'; // Maturation
    }
  }

  /// Module de bilan hydrique du sol - Eau disponible pour la plante
  void _runSoilWaterBalance(DailyWeather weather) {
    final soil = params.soil;

    // Ruissellement (SCS curve number simplifié)
    double runoff = 0;
    if (weather.rainfall > 0) {
      // Curve number varient selon le type de sol
      double cn = _getCurveNumber();
      double ia = 0.2 * cn / (cn + 23.8); // Abstraction initiale
      if (weather.rainfall > ia) {
        runoff =
            pow((weather.rainfall - ia) / (weather.rainfall - ia + 4.3), 2) *
                (weather.rainfall - ia);
        runoff = runoff.clamp(0, weather.rainfall * 0.5);
      }
    }

    // Infiltration
    double infiltration = weather.rainfall - runoff;

    // Évaporation du sol (Soil evaporation - ES)
    double evaporation = _calculateSoilEvaporation(weather);

    // Transpiration (Crop transpiration - TR)
    double transpiration = _calculateTranspiration(weather);

    // Drainage (Deep drainage - DD)
    double drainage = _calculateDrainage();

    // Mise à jour de l'eau du sol
    double maxWater = soil.saturation * soil.soilDepth / 100;
    _soilWater =
        _soilWater + infiltration - evaporation - transpiration - drainage;
    _soilWater = _soilWater.clamp(0, maxWater);
  }

  double _getCurveNumber() {
    // CN selon la texture du sol (sol nu, condition moyenne)
    double clay = params.soil.clayContent;
    if (clay > 40) return 78; // Argile
    if (clay > 25) return 75; // Argilo-limoneux
    if (clay > 15) return 72; // Limono-argilo-sableux
    return 68; // Sableux
  }

  double _calculateSoilEvaporation(DailyWeather weather) {
    // Available energy (AE)
    double availableEnergy = weather.radiation * 0.8;

    // Facteur de réduction par le LAI
    double soilEvapFactor = 1 - (_leafAreaIndex / 3).clamp(0, 1);

    // Two-stage evaporation (référence: Ritchie)
    double et0 = _calculateET0(weather);
    double evaporation;

    if (_soilWater >
        0.25 * params.soil.fieldCapacity * params.soil.soilDepth / 100) {
      // Stage 1: energy limited
      evaporation = et0 * 0.8 * soilEvapFactor;
    } else {
      // Stage 2: soil limited
      evaporation = min(4.0, et0 * soilEvapFactor);
    }

    return evaporation.clamp(0, 8);
  }

  double _calculateET0(DailyWeather weather) {
    // ET0 calculé avec la formule de Hargreaves
    // ET0 = 0.0023 * (Tmax - Tmin + 17) * sqrt(Tmean - 10) * Ra * 0.408

    double tempRange = weather.maxTemp - weather.minTemp;
    double tempMean = weather.meanTemp;

    // Radiation extraterrestre simplifiée (Mali, ~12°N)
    double dayOfYear = weather.dayOfYear.toDouble();
    double dr = 1 + 0.033 * cos(2 * pi * dayOfYear / 365);
    double latRad = params.latitude * pi / 180;
    double ws = acos(
        -tan(latRad) * tan(23.45 * pi / 180 * cos(2 * pi * dayOfYear / 365)));
    double Ra = 24 *
        60 /
        pi *
        0.082 *
        dr *
        (ws *
                sin(latRad) *
                sin(23.45 * pi / 180 * cos(2 * pi * dayOfYear / 365)) +
            cos(latRad) *
                cos(23.45 * pi / 180 * cos(2 * pi * dayOfYear / 365)) *
                sin(ws));
    Ra = Ra.clamp(10, 50); //MJ/m²/jour

    double et0 = 0.0023 *
        (tempRange + 17) *
        sqrt((tempMean - 10).clamp(0, 30)) *
        Ra *
        0.408;

    return et0.clamp(2, 12);
  }

  double _calculateTranspiration(DailyWeather weather) {
    final crop = params.crop;

    // Coefficient cultural (Kc) selon FAO-56
    double kc;
    switch (_stage) {
      case 'sowing':
        kc = 0.3;
        break;
      case 'vegetative':
        // Kc augmente progressivement
        double progress = _accumulatedGdd / crop.thermalTimeToFlowering;
        kc = 0.3 + progress * (crop.kcMid - 0.3);
        break;
      case 'flowering':
        kc = crop.kcMid;
        break;
      case 'grain_fill':
        kc = (crop.kcMid + crop.kcEnd) / 2;
        break;
      default:
        kc = crop.kcEnd;
    }

    double et0 = _calculateET0(weather);
    double potentialTranspiration = et0 * kc;

    // Réduire selon le stress hydrique
    double waterStress = _calculateWaterStress();

    return potentialTranspiration * waterStress;
  }

  double _calculateDrainage() {
    double fieldCapacity =
        params.soil.fieldCapacity * params.soil.soilDepth / 100;
    double saturation = params.soil.saturation * params.soil.soilDepth / 100;

    double excessWater = _soilWater - fieldCapacity;
    if (excessWater > 0) {
      // Drainage proportionnel à l'excès
      // Ksat (conductivité hydraulique) varie selon la texture
      double ksat = _getKsat();
      return min(excessWater, ksat);
    }
    return 0;
  }

  double _getKsat() {
    // Conductivité hydraulique saturée (mm/jour) selon USDA
    double clay = params.soil.clayContent;
    if (clay > 40) return 2.5; // Argile
    if (clay > 25) return 8.0; // Argilo-limoneux
    if (clay > 15) return 15.0; // Limono-argilo-sableux
    return 25.0; // Sableux
  }

  double _calculateWaterStress() {
    // Calcul basé sur l'eau disponible
    double pawc = params.soil.fieldCapacity - params.soil.wiltingPoint;
    double availableWater = _soilWater / (pawc * params.soil.soilDepth / 100);

    // Stress begins when available water < 50% of PAWC
    if (availableWater > 0.5) return 1.0;
    if (availableWater > 0.25) return 0.7;
    if (availableWater > 0.1) return 0.4;
    return 0.1;
  }

  /// Module du cycle de l'azote
  void _runNitrogenCycle(DailyWeather weather) {
    // Minéralisation de l'azote organique du sol
    double mineralizationRate =
        params.soil.organicCarbon * 0.02; // Taux de minéralisation
    double tempFactor = (weather.meanTemp / 30).clamp(0, 1.5);
    double mineralization = mineralizationRate * tempFactor;

    // Nitrification de l'ammonium en nitrate
    double nitrificationRate = 0.15;
    double nitrification = _soilAmmonium * nitrificationRate;

    // Denitrification (pertes en conditions anaérobies)
    double waterFilledPoreSpace =
        _soilWater / (params.soil.saturation * params.soil.soilDepth / 100);
    double denitrification = 0.0;
    if (waterFilledPoreSpace > 0.8) {
      denitrification = _soilNitrate * 0.05 * (waterFilledPoreSpace - 0.8);
    }

    // Mise à jour
    _soilAmmonium = _soilAmmonium + mineralization - nitrification;
    _soilNitrate = _soilNitrate + nitrification - denitrification;

    // Absorption d'azote par la plante (dans cropGrowth)
  }

  /// Module de croissance des cultures
  void _runCropGrowth(DailyWeather weather) {
    if (_stage == 'sowing') return;

    final crop = params.crop;

    // Radiation photosynthétiquement active (PAR) - ~45% du rayonnement global
    double par = weather.radiation * 0.45;

    // Absorption de la radiation par le couvert
    double radiationAbsorbed = par * (1 - exp(-0.5 * _leafAreaIndex));

    // Production de biomasse potentielle (CMS - cover matter synthesis)
    double potentialBiomass = radiationAbsorbed * crop.radiationUseEfficiency;

    // Application des stress
    double waterStress = _calculateWaterStress();
    double nitrogenStress = _calculateNitrogenStress();
    double temperatureStress = _calculateTemperatureStress(weather);

    // Stress total (multiplicatif)
    double totalStress = waterStress * nitrogenStress * temperatureStress;

    // Biomasse réelle avec efficacité de conversion
    double actualBiomass =
        potentialBiomass * totalStress * crop.conversionEfficiency;

    // Minimum biomass for survival
    actualBiomass = max(0, actualBiomass);

    // Distribution de la biomasse selon le stade
    double leafFraction;
    double stemFraction;
    double rootFraction;
    double grainFraction;

    if (_stage == 'vegetative') {
      // Phase végétative: plus de feuilles et racines
      leafFraction = 0.45;
      stemFraction = 0.30;
      rootFraction = 0.25;
      grainFraction = 0;
    } else if (_stage == 'flowering') {
      // Transition: début du remplissage
      leafFraction = 0.25;
      stemFraction = 0.30;
      rootFraction = 0.20;
      grainFraction = 0.25;
    } else if (_stage == 'grain_fill') {
      // Remplissage: majority vers le grain
      leafFraction = 0.10;
      stemFraction = 0.15;
      rootFraction = 0.10;
      grainFraction = 0.65;
    } else {
      // Maturation: presque tout vers le grain
      leafFraction = 0.05;
      stemFraction = 0.10;
      rootFraction = 0.05;
      grainFraction = 0.80;
    }

    // Mise à jour des composantes
    _totalBiomass += actualBiomass;
    _leafBiomass += actualBiomass * leafFraction;
    _stemBiomass += actualBiomass * stemFraction;
    _rootBiomass += actualBiomass * rootFraction;
    _grainBiomass += actualBiomass * grainFraction;

    // Mise à jour du LAI (Leaf Area Index)
    // SLA (Specific Leaf Area) varie selon l'espèce
    double sla;
    switch (crop.cropType) {
      case 'Mil':
        sla = 25; // mm²/g
        break;
      case 'Sorgho':
        sla = 22;
        break;
      case 'Maïs':
        sla = 20;
        break;
      case 'Arachide':
        sla = 30;
        break;
      default:
        sla = 25;
    }
    _leafAreaIndex = _leafBiomass * sla / 10000;
    _leafAreaIndex = _leafAreaIndex.clamp(0, 6);

    // Hauteur de la plante (modèle logistic)
    double maxHeight = crop.rootDepthMax / 10;
    double heightProgress = _accumulatedGdd / crop.thermalTimeToMaturity;
    _plantHeight = maxHeight *
        (1 - exp(-3 * heightProgress)) /
        (1 + exp(-3 * (heightProgress - 0.5)));
    _plantHeight = _plantHeight.clamp(0, maxHeight);

    // Absorption d'azote
    double nitrogenDemand = _calculateNitrogenDemand();
    double availableN = _soilNitrate + _soilAmmonium * 0.5;
    double nitrogenUptake = min(nitrogenDemand, availableN);

    _plantNitrogen += nitrogenUptake;
    _soilNitrate -= nitrogenUptake * 0.8;
    _soilAmmonium -= nitrogenUptake * 0.2;

    // Profondeur racinaire
    double rootProgress = _accumulatedGdd / crop.thermalTimeToMaturity;
    _rootDepth = crop.rootDepthMax * (1 - exp(-2 * rootProgress));
  }

  double _calculateNitrogenDemand() {
    // Demande en azote basée sur la croissance et la concentration critique
    if (_totalBiomass == 0) return 0;

    double criticalN = params.crop.criticalNConcentration;
    double currentN = _plantNitrogen / _totalBiomass;

    // Si insuffisant, demande plus
    if (currentN < criticalN) {
      return params.crop.nitrogenUptakeMax * (1 + (criticalN - currentN) * 10);
    }
    return params.crop.nitrogenUptakeMax;
  }

  double _calculateNitrogenStress() {
    if (_totalBiomass == 0) return 1.0;

    double actualN = _plantNitrogen / _totalBiomass;
    double criticalN = params.crop.criticalNConcentration;

    if (actualN >= criticalN) return 1.0;
    if (actualN >= criticalN * 0.5) return 0.7;
    return 0.3;
  }

  double _calculateTemperatureStress(DailyWeather weather) {
    final crop = params.crop;
    double t = weather.meanTemp;

    // Températures extrêmes: stress
    if (t < crop.baseTemp) return 0.1;
    if (t > crop.maxTemp) return 0.1;

    // Températures optimales
    if (t >= crop.optTemp - 3 && t <= crop.optTemp + 3) {
      return 1.0;
    }

    // Stress modéré
    if (t > crop.optTemp) {
      return 1 - (t - crop.optTemp) / (crop.maxTemp - crop.optTemp) * 0.5;
    }
    if (t < crop.optTemp - 3) {
      return 0.7;
    }
    return 1.0;
  }

  /// Créer le résultat journalier
  ApsimDailyResult _createDailyResult(
      int day, DateTime date, DailyWeather weather) {
    // Calculer le rendement basé sur la biomasse grain
    double yield_ = 0;
    if (_stage == 'maturity' || _stage == 'grain_fill') {
      // Rendement = biomasse grain * indice de récolte ajusté
      yield_ = _grainBiomass * params.crop.harvestIndex;
    }

    // Extraire l'eau du sol
    double soilWaterExtract = 0;
    double prevWater = day > 0 && _dailyResults.isNotEmpty
        ? _dailyResults.last.soilWater
        : _soilWater;
    if (_soilWater < prevWater) {
      soilWaterExtract = prevWater - _soilWater;
    }

    return ApsimDailyResult(
      day: day + 1,
      date: date,
      stage: _stage,
      accumulatedGdd: _accumulatedGdd,
      leafAreaIndex: _leafAreaIndex,
      totalBiomass: _totalBiomass,
      grainBiomass: _grainBiomass,
      rootBiomass: _rootBiomass,
      stemBiomass: _stemBiomass,
      leafBiomass: _leafBiomass,
      plantHeight: _plantHeight,
      soilWater: _soilWater,
      soilWaterExtract: soilWaterExtract,
      transpiration: _calculateTranspiration(weather),
      evaporation: _calculateSoilEvaporation(weather),
      runoff: 0, // Calculé dans bilan hydrique
      drainage: _calculateDrainage(),
      soilNitrate: _soilNitrate,
      plantNitrogen: _plantNitrogen,
      nitrogenUptake: 0,
      nitrogenTranslocation: 0,
      waterStress: 1 - _calculateWaterStress(),
      nitrogenStress: 1 - _calculateNitrogenStress(),
      temperatureStress: 1 - _calculateTemperatureStress(weather),
      yield_: yield_,
      rainfall: weather.rainfall,
      maxTemp: weather.maxTemp,
      minTemp: weather.minTemp,
    );
  }

  /// Générer des données météo réalistes pour le Mali basées sur les normales climatiques
  List<DailyWeather> _generateWeather() {
    List<DailyWeather> weather = [];

    // Seed aléatoire basé sur la date de semis pour répétabilité
    int seed = params.startDate.year * 10000 +
        params.startDate.month * 100 +
        params.startDate.day;
    Random rng = Random(seed);

    for (int i = 0; i < params.duration; i++) {
      DateTime date = params.startDate.add(Duration(days: i));
      int dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
      double month = date.month.toDouble();

      // Facteur saisonnier de précipitation pour le Sahel
      double seasonalFactor = _getSeasonalRainfall(month);

      // Température selon le mois (climat sahélien)
      // Plus chaud en avril-mai (pré-saison des pluies), plus frais en décembre-janvier
      double tempOffset = -3 * cos((month - 4) * pi / 6);
      double baseMaxTemp = 33 + tempOffset;
      double baseMinTemp = 20 + tempOffset;

      // Variation journalière aléatoire
      double maxTemp = baseMaxTemp + rng.nextDouble() * 5 - 2.5;
      double minTemp = baseMinTemp + rng.nextDouble() * 4 - 2;

      // Précipitations avec probabilité basée sur la saison
      double rainfall = 0;
      if (rng.nextDouble() < seasonalFactor * 0.8) {
        // Intensité de pluie variable
        if (seasonalFactor > 0.7) {
          // Saison des fortes pluies
          rainfall = seasonalFactor * (10 + rng.nextDouble() * 50);
        } else {
          // Début/fin de saison
          rainfall = seasonalFactor * (5 + rng.nextDouble() * 25);
        }
      }
      rainfall = rainfall.clamp(0, 120);

      // Radiation solaire (plus élevée en saison sèche)
      double radiation = 20 + 6 * sin((month - 3) * pi / 6);

      // Humidité relative (plus élevée en saison des pluies)
      double humidity = 75 - 35 * sin((month - 6) * pi / 6);

      // Vitesse du vent (alizés)
      double windSpeed = 1.5 + rng.nextDouble() * 2;

      weather.add(DailyWeather(
        dayOfYear: dayOfYear,
        rainfall: rainfall,
        maxTemp: maxTemp,
        minTemp: minTemp,
        radiation: radiation,
        humidity: humidity.clamp(20, 95),
        windSpeed: windSpeed,
      ));
    }

    return weather;
  }

  double _getSeasonalRainfall(double month) {
    // Modèle de précipitation pour le Sahel (Mali)
    // Saison des pluies: juin (6) à octobre (10)
    // Pic en août (8)
    if (month < 5.5) return 0; // Saison sèche chaude
    if (month < 6.5) return 0.25; // Début des pluies
    if (month < 7.5) return 0.7; // Installation
    if (month < 8.5) return 1.0; // Pic de saison des pluies
    if (month < 9.5) return 0.6; // Fin de saison
    if (month < 10.5) return 0.25; // Tarissement
    if (month < 11.5) return 0.05; // Transition
    return 0; // Saison sèche froide
  }

  DailyWeather _generateTypicalDay(DateTime date) {
    int dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    double month = date.month.toDouble();
    double tempOffset = -3 * cos((month - 4) * pi / 6);

    return DailyWeather(
      dayOfYear: dayOfYear,
      rainfall: 0,
      maxTemp: 33 + tempOffset,
      minTemp: 20 + tempOffset,
      radiation: 22,
      humidity: 60,
      windSpeed: 2,
    );
  }
}

/// Fonction principale pour exécuter une simulation APSIM
ApsimSimulationResult runApsimSimulation(ApsimSimulationParams params) {
  final engine = ApsimEngine(params);
  final results = engine.run();

  return ApsimSimulationResult(
    id: params.id,
    params: params,
    dailyResults: results,
    createdAt: DateTime.now(),
  );
}
