import 'package:hive/hive.dart';
import 'package:senelytics/simulation_models.dart';

void registerHiveAdapters() {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(SimulationParamsAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(SimulationDayResultAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(SimulationSessionAdapter());
  }
}

class SimulationParamsAdapter extends TypeAdapter<SimulationParams> {
  @override
  final int typeId = 0;
  @override
  SimulationParams read(BinaryReader reader) => SimulationParams(
        id: reader.read(),
        location: reader.read(),
        crop: reader.read(),
        sowingDate: reader.read(),
        fertilizerDose: reader.read(),
        plantDensity: reader.read(),
      );
  @override
  void write(BinaryWriter writer, SimulationParams obj) {
    writer.write(obj.id);
    writer.write(obj.location);
    writer.write(obj.crop);
    writer.write(obj.sowingDate);
    writer.write(obj.fertilizerDose);
    writer.write(obj.plantDensity);
  }
}

class SimulationDayResultAdapter extends TypeAdapter<SimulationDayResult> {
  @override
  final int typeId = 1;
  @override
  SimulationDayResult read(BinaryReader reader) => SimulationDayResult(
        day: reader.read(),
        height: reader.read(),
        biomass: reader.read(),
        lai: reader.read(),
        waterStress: reader.read(),
        nitrogenStress: reader.read(),
      );
  @override
  void write(BinaryWriter writer, SimulationDayResult obj) {
    writer.write(obj.day);
    writer.write(obj.height);
    writer.write(obj.biomass);
    writer.write(obj.lai);
    writer.write(obj.waterStress);
    writer.write(obj.nitrogenStress);
  }
}

class SimulationSessionAdapter extends TypeAdapter<SimulationSession> {
  @override
  final int typeId = 2;
  @override
  SimulationSession read(BinaryReader reader) => SimulationSession(
        id: reader.read(),
        params: reader.read(),
        results: (reader.read() as List).cast<SimulationDayResult>(),
        createdAt: reader.read(),
      );
  @override
  void write(BinaryWriter writer, SimulationSession obj) {
    writer.write(obj.id);
    writer.write(obj.params);
    writer.write(obj.results);
    writer.write(obj.createdAt);
  }
}
