import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senelytics/providers.dart';
import 'dart:math';

class ComparisonScreen extends ConsumerWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simulations = ref.watch(savedSimulationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Comparaison")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Évolution de la Biomasse (g)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: simulations.isEmpty
                  ? const Center(
                      child: Text("Pas assez de données pour comparer."))
                  : LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 20),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles:
                                SideTitles(showTitles: true, reservedSize: 40),
                          ),
                          topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: true),
                        lineBarsData: simulations.asMap().entries.map((entry) {
                          final index = entry.key;
                          final sim = entry.value;
                          final color =
                              Colors.primaries[index % Colors.primaries.length];

                          return LineChartBarData(
                            spots: sim.results
                                .map((r) => FlSpot(r.day.toDouble(), r.biomass))
                                .toList(),
                            isCurved: true,
                            color: color,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            // Légende
            SizedBox(
              height: 100,
              child: ListView(
                children: simulations.asMap().entries.map((entry) {
                  final color =
                      Colors.primaries[entry.key % Colors.primaries.length];
                  final sim = entry.value;
                  return ListTile(
                    leading: Icon(Icons.circle, color: color),
                    title: Text("${sim.params.crop} (${sim.params.location})"),
                    trailing: Text("Rdt: ${sim.finalYield.toStringAsFixed(0)}"),
                  );
                }).toList(),
              ),
            )
          ],
        ),
      ),
    );
  }
}
