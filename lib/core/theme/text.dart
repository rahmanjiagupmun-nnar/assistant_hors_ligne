import 'package:flutter/material.dart';

import 'colors.dart';

/// Echelle typographique (Plus Jakarta Sans).
///
/// Hierarchie : display > h1 > h2 > title > body > bodySm > caption > overline.
/// Les chiffres utilisent des figures tabulaires pour rester alignes.
abstract final class T {
  static const _f = 'Jakarta';
  static const _tab = [FontFeature.tabularFigures()];

  static const hero = TextStyle(
      fontFamily: _f, fontSize: 52, fontWeight: FontWeight.w800, height: 1.0, letterSpacing: -2.0, color: C.ink, fontFeatures: _tab);

  /// Grands titres d'ecran : indigo du logo.
  static const display = TextStyle(
      fontFamily: _f, fontSize: 28, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.9, color: C.indigo);

  static const h1 = TextStyle(
      fontFamily: _f, fontSize: 23, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -0.6, color: C.ink);

  static const h2 = TextStyle(
      fontFamily: _f, fontSize: 18, fontWeight: FontWeight.w700, height: 1.25, letterSpacing: -0.3, color: C.ink);

  static const title = TextStyle(
      fontFamily: _f, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.3, letterSpacing: -0.15, color: C.ink);

  static const body = TextStyle(
      fontFamily: _f, fontSize: 15, fontWeight: FontWeight.w500, height: 1.55, letterSpacing: -0.05, color: C.ink);

  static const bodySm = TextStyle(
      fontFamily: _f, fontSize: 13.5, fontWeight: FontWeight.w500, height: 1.45, letterSpacing: 0, color: C.ink2);

  static const caption = TextStyle(
      fontFamily: _f, fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.35, letterSpacing: 0, color: C.ink3);

  static const overline = TextStyle(
      fontFamily: _f, fontSize: 11, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: 0.9, color: C.ink3);

  static const button = TextStyle(
      fontFamily: _f, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.1);

  static const num = TextStyle(
      fontFamily: _f, fontSize: 15, fontWeight: FontWeight.w700, height: 1.2, color: C.ink, fontFeatures: _tab);

  /// Formules : meme police, chasse fixe pour les chiffres, couleur encre.
  static const formula = TextStyle(
      fontFamily: _f, fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.5, color: C.ink, fontFeatures: _tab);
}
