import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/ui.dart';

export '../../core/widgets/charts.dart';
export '../../core/widgets/pressable.dart';

/// En-tete du parcours de premiere utilisation : etape 1 a 3.
class SetupHeader extends StatelessWidget {
  const SetupHeader({super.key, required this.step, this.title, this.showBack = false, this.onClose});
  final int step;
  final String? title;
  final bool showBack;
  final VoidCallback? onClose;

  static const _labels = ['Profil', 'Pack hors ligne', 'Test de niveau'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBack)
                RoundIconBtn(I.back, onTap: () => Navigator.of(context).maybePop(), border: false, bg: Colors.transparent)
              else
                const SizedBox(width: 8),
              const SizedBox(width: 4),
              Expanded(
                child: Text(title ?? 'Étape $step sur 3 · ${_labels[step - 1]}',
                    style: T.caption.copyWith(color: C.ink2, fontWeight: FontWeight.w700)),
              ),
              if (onClose != null) RoundIconBtn(I.close, onTap: onClose, size: 36, border: false, bg: C.fill),
            ],
          ),
          if (title == null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Row(
                children: [
                  for (var i = 1; i <= 3; i++) ...[
                    Expanded(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: i < step ? 1 : 0, end: i <= step ? 1 : 0),
                        duration: Motion.d(600),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => Container(
                          height: 4,
                          decoration: BoxDecoration(color: C.line, borderRadius: BorderRadius.circular(2)),
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: v,
                            child: Container(decoration: BoxDecoration(color: C.violet, borderRadius: BorderRadius.circular(2))),
                          ),
                        ),
                      ),
                    ),
                    if (i < 3) const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
