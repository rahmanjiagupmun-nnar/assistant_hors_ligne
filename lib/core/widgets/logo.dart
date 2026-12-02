import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Elements du logo officiel MboaPrepa IA (extraits par tools/extract_brand.py).
abstract final class Brand {
  static const icon = 'assets/brand/icon.png';
  static const cap = 'assets/brand/cap.png';
  static const pill = 'assets/brand/ia_pill.png';
  static const tile = 'assets/brand/tile_bg.png';
  static const wordmark = 'assets/brand/wordmark.png';

  /// Proportions du nom complet (largeur / hauteur).
  static const wordmarkRatio = 960 / 229;
}

/// Icone de l'app (tuile degradee, toque, pastille « IA »).
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(Brand.icon, width: size, height: size, filterQuality: FilterQuality.high);
  }
}

/// Nom complet avec arc vert et slogan « Apprendre • Réussir • Briller ».
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.width = 240});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(Brand.wordmark, width: width, height: width / Brand.wordmarkRatio, filterQuality: FilterQuality.high);
  }
}

/// Pastille « IA » dans le style du logo : vert plein, italique, coins doux.
class IaBadge extends StatelessWidget {
  const IaBadge({super.key, this.height = 18});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: height * 0.34),
      decoration: BoxDecoration(color: C.green, borderRadius: BorderRadius.circular(height * 0.32)),
      alignment: Alignment.center,
      child: Text(
        'IA',
        style: TextStyle(
          fontFamily: 'Jakarta',
          fontSize: height * 0.56,
          fontWeight: FontWeight.w800,
          fontStyle: FontStyle.italic,
          color: Colors.white,
          height: 1.0,
        ),
      ),
    );
  }
}

/// Avatar de l'assistant : la tuile du logo en petit.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.26),
      child: Image.asset(Brand.icon, width: size, height: size, filterQuality: FilterQuality.medium),
    );
  }
}
