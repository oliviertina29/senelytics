import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:senelytics/simulation_models.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:senelytics/procedural_plant_3d.dart';

class VisualizationScreen extends StatefulWidget {
  final SimulationSession session;

  const VisualizationScreen({super.key, required this.session});

  @override
  State<VisualizationScreen> createState() => _VisualizationScreenState();
}

class _VisualizationScreenState extends State<VisualizationScreen> {
  int _currentDay = 0;

  @override
  Widget build(BuildContext context) {
    final dayData = widget.session.results[_currentDay];
    final maxDays = widget.session.results.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text("Jour ${dayData.day} - ${widget.session.params.crop}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _exportPdf(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Zone 3D
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.lightBlueAccent, Colors.white],
                ),
              ),
              child: Center(
                child: ProceduralPlant3D(
                  height: dayData.height,
                  biomass: dayData.biomass,
                  nitrogenStress: dayData.nitrogenStress,
                  waterStress: dayData.waterStress,
                ),
              ),
            ),
          ),
          // Contrôles et Infos
          Expanded(
            flex: 2,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Jour 1"),
                      Expanded(
                        child: Slider(
                          value: _currentDay.toDouble(),
                          min: 0,
                          max: maxDays.toDouble(),
                          divisions: maxDays,
                          label: "Jour ${dayData.day}",
                          onChanged: (val) =>
                              setState(() => _currentDay = val.toInt()),
                        ),
                      ),
                      Text("Jour 120"),
                    ],
                  ),
                  const Divider(),
                  _buildInfoRow(
                    "Hauteur",
                    "${dayData.height.toStringAsFixed(1)} cm",
                  ),
                  _buildInfoRow(
                    "Biomasse",
                    "${dayData.biomass.toStringAsFixed(1)} g",
                  ),
                  _buildInfoRow(
                    "Stress Hydrique",
                    dayData.waterStress > 0.6 ? "CRITIQUE" : "Normal",
                    color:
                        dayData.waterStress > 0.6 ? Colors.red : Colors.green,
                  ),
                  _buildInfoRow(
                    "Stress Azoté",
                    dayData.nitrogenStress > 0.6 ? "CRITIQUE" : "Normal",
                    color: dayData.nitrogenStress > 0.6
                        ? Colors.orange
                        : Colors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Color color = Colors.black,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  "Rapport Senelytics",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text("Culture: ${widget.session.params.crop}"),
                pw.Text("Localité: ${widget.session.params.location}"),
                pw.Text(
                  "Rendement Final: ${widget.session.finalYield.toStringAsFixed(2)} kg/ha",
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  "Recommandation: ${widget.session.finalYield < 1000 ? 'Augmenter engrais' : 'Culture optimale'}",
                ),
              ],
            ),
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }
}
