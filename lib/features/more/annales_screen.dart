import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/ui.dart';
import '../../data/content.dart';
import '../../data/curriculum.dart';
import '../../data/state.dart';
import '../study/chapter_screen.dart';

/// Annales : index des sujets par session, chaque partie renvoie au chapitre.
class AnnalesScreen extends StatefulWidget {
  const AnnalesScreen({super.key});

  @override
  State<AnnalesScreen> createState() => _AnnalesScreenState();
}

class _AnnalesScreenState extends State<AnnalesScreen> {
  int _f = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final all = annalesFor(s.profile, lv2: s.lv2);
    final subs = <String>[];
    for (final a in all) {
      if (!subs.contains(a.subject)) subs.add(a.subject);
    }
    final list = _f == 0 ? all : all.where((a) => a.subject == subs[_f - 1]).toList();
    final years = <int, List<Annale>>{};
    for (final a in list) {
      years.putIfAbsent(a.year, () => []).add(a);
    }
    final top = MediaQuery.paddingOf(context).top;
    return ListView(
      physics: scrollPhysics,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 28),
      children: [
        Text('Annales', style: T.display).appear(0),
        const SizedBox(height: 4),
        Text('${s.profile.examName.split(' ').first} · ${all.length} sujets · disponibles hors ligne', style: T.bodySm).appear(1),
        const SizedBox(height: 16),
        FilterChips(
          options: ['Toutes', for (final id in subs) subjectDefs[id]!.short],
          index: _f,
          onChanged: (i) => setState(() => _f = i),
        ).appear(2),
        const SizedBox(height: 12),
        NoteBlock(
          tone: Tone.blue,
          child: Text('Version de démonstration : les énoncés officiels seront ajoutés avec le corpus. Chaque partie ouvre le chapitre concerné.',
              style: T.caption.copyWith(color: C.blue)),
        ).appear(3),
        const SizedBox(height: 18),
        for (final e in years.entries) ...[
          Overline('Session ${e.key}'),
          const SizedBox(height: 10),
          Group(children: [
            for (final a in e.value)
              RowTile(
                leading: IconTile(subjectDefs[a.subject]!.icon),
                title: subjectName(a.subject, lv2: s.lv2),
                subtitle: '${a.title} · ${a.hours} h · ${a.parts.length} parties',
                trailing: CoefBadge(s.profile.coefs[a.subject]!, strong: s.profile.coefs[a.subject]! >= 4),
                onTap: () => _open(context, s, a),
              ),
          ]),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  void _open(BuildContext context, AppState s, Annale a) {
    final chapters = chaptersFor(a.subject, s.profile, lv2: s.lv2);
    showAppSheet<void>(context, builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${subjectName(a.subject, lv2: s.lv2)} · ${a.title}', style: T.h2),
          const SizedBox(height: 4),
          Text('Durée ${a.hours} h · sur 20 points', style: T.caption),
          const SizedBox(height: 16),
          Group(children: [
            for (final p in a.parts)
              RowTile(
                title: p.title,
                subtitle: p.chapter,
                trailing: Text('${p.points} pts', style: T.num.copyWith(fontSize: 14)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  push(context, ChapterScreen(subjectId: a.subject, index: chapters.indexOf(p.chapter).clamp(0, chapters.length - 1)));
                },
              ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            const Icon(I.timer, size: 15, color: C.ink3),
            const SizedBox(width: 6),
            Expanded(child: Text('Conseil : traite le sujet en conditions réelles, puis compare avec les corrigés des chapitres.', style: T.caption)),
          ]),
        ]),
      );
    });
  }
}
