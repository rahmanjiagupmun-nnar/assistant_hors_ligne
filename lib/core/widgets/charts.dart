import 'package:flutter/material.dart';

import '../motion.dart';
import '../theme/colors.dart';
import '../theme/text.dart';

/// Couleur du rang d'une matiere dans la repartition des coefficients :
/// une seule teinte (violet), du plus fonce au plus clair.
Color coefRankColor(int rank) {
  const ramp = [C.violet, C.violetMid, C.violetLight, Color(0xFFCFC2FB)];
  return rank < ramp.length ? ramp[rank] : const Color(0xFFE4E0EE);
}

/// Bande de repartition des coefficients (part de chaque matiere dans la note).
class CoefStrip extends StatelessWidget {
  const CoefStrip({super.key, required this.entries, required this.total, this.height = 12});
  final List<MapEntry<String, int>> entries; // triees par coef decroissant
  final int total;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.d(1000),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return LayoutBuilder(builder: (context, c) {
          final gap = 2.0;
          final usable = c.maxWidth - gap * (entries.length - 1);
          var drawn = 0.0;
          final limit = c.maxWidth * t;
          final children = <Widget>[];
          for (var i = 0; i < entries.length; i++) {
            final w = usable * entries[i].value / total;
            final visible = (limit - drawn).clamp(0.0, w);
            children.add(Container(
              width: visible,
              height: height,
              decoration: BoxDecoration(
                color: coefRankColor(i),
                borderRadius: BorderRadius.horizontal(
                  left: i == 0 ? Radius.circular(height / 2) : const Radius.circular(2),
                  right: i == entries.length - 1 ? Radius.circular(height / 2) : const Radius.circular(2),
                ),
              ),
            ));
            if (i < entries.length - 1) children.add(SizedBox(width: visible > 0 ? gap : 0));
            drawn += w + gap;
          }
          return SizedBox(height: height, child: Row(children: children));
        });
      },
    );
  }
}

/// Histogramme des minutes de revision sur 7 jours.
class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.values, required this.labels, this.height = 120, this.highlightLast = true});
  final List<int> values;
  final List<String> labels;
  final double height;
  final bool highlightLast;

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (a, b) => a > b ? a : b);
    return SizedBox(
      height: height + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${values[i]}',
                      style: T.caption.copyWith(fontSize: 11, color: i == values.length - 1 && highlightLast ? C.violet : C.ink3)),
                  const SizedBox(height: 4),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: values[i] / maxV),
                    duration: Motion.d(700 + i * 70),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) => Container(
                      height: (height * v).clamp(4.0, height),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: i == values.length - 1 && highlightLast ? C.violet : C.violetSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(labels[i],
                      style: T.caption.copyWith(
                          fontSize: 11.5,
                          color: i == values.length - 1 && highlightLast ? C.ink : C.ink3,
                          fontWeight: i == values.length - 1 ? FontWeight.w800 : FontWeight.w600)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
