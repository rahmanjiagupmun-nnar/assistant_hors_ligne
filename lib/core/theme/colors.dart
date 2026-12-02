import 'package:flutter/material.dart';

/// Palette MboaPrepa IA.
///
/// Regle d'usage : le violet guide (action principale, onglet actif, surfaces
/// « heros ») ; le vert dit « acquis / IA » ; l'ambre signale ce qui demande
/// de l'attention. Tout le reste est neutre.
abstract final class C {
  // Marque (releves sur le logo officiel : tuile #6500CF -> #002042,
  // nom « MboaPrepa » #1D037E, pastille « IA » #00AA67)
  static const violet = Color(0xFF4B0FD0);
  static const indigo = Color(0xFF1D037E);
  static const violetDeep = Color(0xFF1A0A6E);
  static const violetMid = Color(0xFF6A2CF0);
  static const violetLight = Color(0xFFA88BFA);
  static const violetSoft = Color(0xFFECE5FF);
  static const violetWash = Color(0xFFF6F2FF);

  static const green = Color(0xFF00AA67);
  static const greenBright = Color(0xFF2BD98C);
  static const greenSoft = Color(0xFFE0F5EB);
  static const greenInk = Color(0xFF00804D);

  /// Degrade de la tuile du logo (reserve aux surfaces heros).
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6203D2), Color(0xFF29109C), Color(0xFF0B1A5E)],
    stops: [0, 0.55, 1],
  );

  // Neutres (legerement teintes de violet pour rester dans la famille)
  static const bg = Color(0xFFF6F5F9);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF17141F);
  static const ink2 = Color(0xFF4B475A);
  static const ink3 = Color(0xFF8A869A);
  static const line = Color(0xFFE9E7F0);
  static const lineStrong = Color(0xFFD7D3E2);
  static const fill = Color(0xFFF0EEF5);

  // Semantique
  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFEF3DC);
  static const amberLine = Color(0xFFF2C46B);
  static const blue = Color(0xFF0B67A3);
  static const blueSoft = Color(0xFFE5F2FB);
  static const blueLine = Color(0xFF9CCBEA);
  static const red = Color(0xFFD92D20);
  static const redSoft = Color(0xFFFDECEA);

  // Marge rose du cahier Seyes (signature, uniquement sur les surfaces heros)
  static const margin = Color(0xFFF08AA6);

  /// Couleur d'un niveau de maitrise (0..100).
  static Color level(num v) {
    if (v >= 75) return green;
    if (v >= 50) return violetMid;
    return amber;
  }

  static Color levelSoft(num v) {
    if (v >= 75) return greenSoft;
    if (v >= 50) return violetSoft;
    return amberSoft;
  }
}
