import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/ui.dart';
import '../../data/curriculum.dart';
import '../../data/state.dart';
import 'subject_screen.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  int _sort = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final list = s.subjects;
    final top = MediaQuery.paddingOf(context).top;
    final groups = <Category, List<SubjectState>>{};
    for (final x in list) {
      groups.putIfAbsent(x.def.category, () => []).add(x);
    }
    final weakFirst = [...list]..sort((a, b) => a.level.compareTo(b.level));
    return ListView(
      physics: scrollPhysics,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 28),
      children: [
        Text('Matières', style: T.display).appear(0),
        const SizedBox(height: 4),
        Text('${s.profile.label} · ${list.length} matières · ${s.profile.total} coefficients', style: T.bodySm).appear(1),
        const SizedBox(height: 16),
        Segmented(options: const ['Par domaine', 'À renforcer d\'abord'], index: _sort, onChanged: (i) => setState(() => _sort = i)).appear(2),
        const SizedBox(height: 20),
        if (_sort == 0)
          for (final (i, e) in groups.entries.indexed) ...[
            Overline(e.key.label).appear(3 + i),
            const SizedBox(height: 10),
            Group(children: [for (final x in e.value) _row(context, x)]).appear(3 + i),
            const SizedBox(height: 22),
          ]
        else
          Group(children: [for (final x in weakFirst.where((x) => !x.def.practical)) _row(context, x)]).appear(3),
      ],
    );
  }

  Widget _row(BuildContext context, SubjectState x) {
    return RowTile(
      leading: IconTile(x.def.icon),
      title: x.name,
      subtitle: x.def.practical ? 'Épreuve pratique · sans module IA' : '${x.chapters.length} chapitres · ${x.mastered} maîtrisé(s)',
      below: MasteryBar(x.level),
      trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        CoefBadge(x.coef, strong: x.coef >= 4),
        const SizedBox(height: 6),
        Text('${x.level.round()} %', style: T.num.copyWith(fontSize: 13, color: C.level(x.level))),
      ]),
      onTap: () => push(context, SubjectScreen(subjectId: x.id)),
    );
  }
}
