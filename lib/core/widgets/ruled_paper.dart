import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Reglure Seyes (cahier d'ecolier) : la signature visuelle de MboaPrepa.
///
/// Lignes principales tous les [unit] px, trois lignes fines entre deux,
/// verticales tous les [unit] px et marge rose a gauche. Toujours fixe, sauf
/// au splash ou [progress] (0..1) trace les lignes une a une.
class RuledPaper extends StatelessWidget {
  const RuledPaper({
    super.key,
    this.unit = 32,
    this.lineColor = const Color(0x1FFFFFFF),
    this.fineColor = const Color(0x0DFFFFFF),
    this.marginColor = const Color(0x66F08AA6),
    this.marginX = 34,
    this.progress = 1,
    this.showVertical = true,
    this.showMargin = true,
  });

  /// Version pour fond clair.
  const RuledPaper.light({super.key, this.unit = 28, this.progress = 1, this.showVertical = true, this.showMargin = true})
      : lineColor = const Color(0x1A4C1D95),
        fineColor = const Color(0x0C4C1D95),
        marginColor = const Color(0x55F08AA6),
        marginX = 30;

  final double unit;
  final Color lineColor;
  final Color fineColor;
  final Color marginColor;
  final double marginX;
  final double progress;
  final bool showVertical;
  final bool showMargin;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SeyesPainter(this),
      size: Size.infinite,
    );
  }
}

class _SeyesPainter extends CustomPainter {
  _SeyesPainter(this.w);
  final RuledPaper w;

  @override
  void paint(Canvas canvas, Size size) {
    final main = Paint()
      ..color = w.lineColor
      ..strokeWidth = 1;
    final fine = Paint()
      ..color = w.fineColor
      ..strokeWidth = 0.8;
    final step = w.unit / 4;
    final rows = (size.height / step).ceil() + 1;

    // horizontales : tracees de gauche a droite, une rangee apres l'autre
    for (var i = 0; i < rows; i++) {
      final y = i * step + 0.5;
      final isMain = i % 4 == 0;
      final start = i / rows * 0.55;
      final p = ((w.progress - start) / 0.45).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final eased = Curves.easeOutCubic.transform(p);
      canvas.drawLine(Offset(0, y), Offset(size.width * eased, y), isMain ? main : fine);
    }

    // verticales
    if (w.showVertical) {
      final vp = Curves.easeOut.transform(((w.progress - 0.35) / 0.65).clamp(0.0, 1.0));
      if (vp > 0) {
        final v = Paint()
          ..color = w.fineColor
          ..strokeWidth = 0.8;
        for (double x = w.marginX + w.unit; x < size.width; x += w.unit) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height * vp), v);
        }
      }
    }

    // marge rose
    if (w.showMargin) {
      final mp = Curves.easeInOutCubic.transform(((w.progress - 0.15) / 0.6).clamp(0.0, 1.0));
      if (mp > 0) {
        final m = Paint()
          ..color = w.marginColor
          ..strokeWidth = 1.4;
        canvas.drawLine(Offset(w.marginX, 0), Offset(w.marginX, size.height * mp), m);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SeyesPainter old) => old.w.progress != w.progress || old.w.unit != w.unit;
}

/// Petit motif de la marge (utilise pour la decoration des cartes heros).
double degToRad(double d) => d * math.pi / 180;

/// Fond de carte heros : violet profond + reglure fixe.
class HeroSurface extends StatelessWidget {
  const HeroSurface({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.radius = 22});

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: C.brandGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: RuledPaper(unit: 28, marginX: 18)),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}
