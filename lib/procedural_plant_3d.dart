import 'package:flutter/material.dart';

// Widget simulant une plante 3D procédurale sans assets externes
class ProceduralPlant3D extends StatelessWidget {
  final double height;
  final double biomass;
  final double nitrogenStress;
  final double waterStress;

  const ProceduralPlant3D({
    super.key,
    required this.height,
    required this.biomass,
    required this.nitrogenStress,
    required this.waterStress,
  });

  @override
  Widget build(BuildContext context) {
    // Couleur des feuilles : Jaune si manque d'azote
    final leafColor = Color.lerp(Colors.green, Colors.yellow, nitrogenStress)!;
    // Inclinaison si manque d'eau (flétrissement)
    final wiltingAngle = waterStress > 0.6 ? 0.5 : 0.0;

    // Facteur d'échelle pour la visualisation
    final scaleFactor = (height / 150.0).clamp(0.1, 1.5);

    return Transform.scale(
      scale: scaleFactor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Feuillage (Sphère simplifiée)
          Transform.rotate(
            angle: wiltingAngle,
            child: Container(
              width: 60 + (biomass / 5),
              height: 60 + (biomass / 5),
              decoration: BoxDecoration(
                color: leafColor,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black26)],
              ),
              child: const Icon(Icons.eco, color: Colors.white30, size: 40),
            ),
          ),
          // Tige
          Container(
            width: 8 + (biomass / 50),
            height: 100,
            color: Colors.brown[700],
          ),
          // Sol
          Container(
            width: 100,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.brown[400],
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ],
      ),
    );
  }
}
