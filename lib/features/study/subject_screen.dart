import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/ui.dart';
import '../../data/curriculum.dart';
import '../../data/state.dart';
import '../assistant/assistant_screen.dart';
import 'chapter_screen.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subjectId});
  final String subjectId;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final x = s.subject(subjectId);
    final share = (x.coef / s.profile.total * 100).round();
    var next = x.levels.indexWhere((l) => l < 75);
    if (next < 0) next = 0;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(title: x.name, subtitle: s.profile.label),
          Expanded(
            child: ListView(
              physics: scrollPhysics,
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
              children: [
                Row(children: [
                  IconTile(x.def.icon, size: 52, bg: C.violetSoft, fg: C.violet, radius: 16),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(x.name, style: T.h1),
                      if (subjectLongNames[x.id] != null) Text(subjectLongNames[x.id]!, style: T.caption, maxLines: 2),
                    ]),
                  ),
                ]).appear(0),
                const SizedBox(height: 18),
                Panel(
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Overline('Maîtrise'),
                        const SizedBox(height: 4),
                        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          CountUp(x.level, style: T.hero.copyWith(fontSize: 40, color: C.indigo)),
                          Padding(padding: const EdgeInsets.only(bottom: 4, left: 2), child: Text('%', style: T.h2.copyWith(color: C.ink3))),
                        ]),
                        const SizedBox(height: 4),
                        Pill(levelLabel(x.level), tone: levelTone(x.level)),
                      ]),
                    ),
                    Container(width: 1, height: 70, color: C.line),
                    const SizedBox(width: 16),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _Kv('Coefficient', '${x.coef}'),
                      const SizedBox(height: 8),
                      _Kv('Poids dans la note', '$share %'),
                      const SizedBox(height: 8),
                      _Kv('Chapitres maîtrisés', '${x.mastered}/${x.chapters.length}'),
                    ]),
                  ]),
                ).appear(1),
                const SizedBox(height: 24),
                SectionHeader('Chapitres', subtitle: x.def.practical ? 'Épreuve pratique : pas de module IA' : 'Programme officiel ${s.profile.short}').appear(2),
                Group(children: [
                  for (var i = 0; i < x.chapters.length; i++)
                    RowTile(
                      leading: _ChapterBadge(index: i, level: x.levels[i]),
                      title: x.chapters[i],
                      subtitle: [
                        s.quizScore(x.id, i) != null ? 'Quiz ${s.quizScore(x.id, i)}/5' : 'Quiz à faire',
                        'maîtrise ${x.levels[i]} %',
                      ].join(' · '),
                      trailing: i == next && !x.def.practical ? const Pill('Conseillé', tone: Tone.green) : null,
                      onTap: x.def.practical ? null : () => push(context, ChapterScreen(subjectId: x.id, index: i)),
                    ),
                ]).appear(3),
                if (!x.def.practical) ...[
                  const SizedBox(height: 16),
                  Btn.secondary('Poser une question sur ${x.name}', icon: I.assistant,
                      onTap: () => push(context, AssistantScreen(subjectId: x.id, chapterIndex: next, standalone: true))).appear(4),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(v, style: T.num.copyWith(fontSize: 15)),
        Text(k, style: T.caption.copyWith(fontSize: 11.5)),
      ]);
}

class _ChapterBadge extends StatelessWidget {
  const _ChapterBadge({required this.index, required this.level});
  final int index;
  final int level;

  @override
  Widget build(BuildContext context) {
    final done = level >= 75;
    return ProgressRing(
      value: level.toDouble(),
      size: 38,
      stroke: 3.5,
      color: C.level(level),
      child: done ? const Icon(I.check, size: 16, color: C.green) : Text('${index + 1}', style: T.num.copyWith(fontSize: 13)),
    );
  }
}
