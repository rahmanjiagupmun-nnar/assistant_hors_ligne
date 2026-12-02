import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/charts.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ruled_paper.dart';
import '../../core/widgets/ui.dart';
import '../../data/state.dart';
import '../shell/shell.dart';
import '../study/chapter_screen.dart';
import '../study/subject_screen.dart';

/// Accueil. Hierarchie : 1) moyenne estimee (heros), 2) une seule action
/// principale (priorite du jour), 3) poids des matieres, 4) liste, 5) activite.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _filter = 0;

  String get _hello {
    final h = DateTime.now().hour;
    return h < 12 ? 'Bonjour' : (h < 18 ? 'Bon après-midi' : 'Bonsoir');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.profile;
    final subjects = s.subjects;
    final (ps, pi) = s.priority;
    final entries = p.coefs.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final filtered = subjects.where((x) {
      if (_filter == 1) return x.coef >= 4;
      if (_filter == 2) return x.level < 60 && !x.def.practical;
      return true;
    }).toList();
    final top = MediaQuery.paddingOf(context).top;

    return ListView(
      physics: scrollPhysics,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 28),
      children: [
        // 0. en-tete : salutation + profil visible en permanence
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_hello, style: T.bodySm),
              Text(s.pseudo, style: T.display, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          Pressable(onTap: () => Shell.goTab(context, 4), child: Initials(s.pseudo, size: 44)),
        ]).appear(0),
        const SizedBox(height: 10),
        Row(children: [
          Pill(p.label, tone: Tone.violet),
          const SizedBox(width: 8),
          Pill('${p.total} coef.'),
          const SizedBox(width: 8),
          const OfflinePill(),
        ]).appear(1),
        const SizedBox(height: 20),

        // 1. heros : moyenne estimee ponderee
        HeroSurface(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Overline('Moyenne estimée à l\'examen', color: Color(0xCCFFFFFF)),
              const Spacer(),
              Text('Objectif 14', style: T.caption.copyWith(color: Colors.white70)),
            ]),
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              CountUp(s.estimatedMark, decimals: 1, style: T.hero.copyWith(color: Colors.white)),
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 7),
                child: Text('/ 20', style: T.h2.copyWith(color: Colors.white60)),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Pill(levelLabel(s.index), tone: Tone.onDark),
              ),
            ]),
            const SizedBox(height: 14),
            _TargetBar(value: s.estimatedMark, target: 14),
            const SizedBox(height: 16),
            Container(height: 1, color: const Color(0x22FFFFFF)),
            const SizedBox(height: 14),
            Row(children: [
              _HeroStat('${s.masteredChapters}/${s.totalChapters}', 'notions maîtrisées'),
              _HeroStat('${s.streak} j', 'de révision d\'affilée'),
              _HeroStat('${(s.weekMinutes.fold(0, (a, b) => a + b) / 60).toStringAsFixed(1).replaceAll('.', ',')} h', 'cette semaine'),
            ]),
          ]),
        ).appear(2),
        const SizedBox(height: 14),

        // 2. une seule action principale
        Panel(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Overline('Priorité du jour', color: C.green),
              const Spacer(),
              CoefBadge(ps.coef, strong: ps.coef >= 4),
            ]),
            const SizedBox(height: 8),
            Text(ps.chapters[pi], style: T.h2),
            const SizedBox(height: 4),
            Text('${ps.name} · maîtrise ${ps.levels[pi]} %', style: T.bodySm),
            const SizedBox(height: 12),
            MasteryBar(ps.levels[pi].toDouble()),
            const SizedBox(height: 10),
            Text('Le chapitre qui te rapporte le plus de points à ton niveau actuel.', style: T.caption),
            const SizedBox(height: 14),
            Btn('Reprendre ce chapitre', icon: I.play, onTap: () => push(context, ChapterScreen(subjectId: ps.id, index: pi))),
          ]),
        ).appear(3),
        const SizedBox(height: 26),

        // 3. poids des matieres
        const SectionHeader('Ce qui compte le plus', subtitle: 'Part de chaque matière dans ta note finale').appear(4),
        Panel(
          child: Column(children: [
            CoefStrip(entries: entries, total: p.total),
            const SizedBox(height: 14),
            for (var i = 0; i < 4 && i < entries.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: coefRankColor(i), borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s.subject(entries[i].key).name, style: T.bodySm.copyWith(color: C.ink, fontWeight: FontWeight.w600))),
                  Text('${(entries[i].value / p.total * 100).round()} %', style: T.num.copyWith(fontSize: 14)),
                ]),
              ),
          ]),
        ).appear(5),
        const SizedBox(height: 26),

        // 4. matieres
        SectionHeader('Tes matières', action: 'Tout voir', onAction: () => Shell.goTab(context, 1)).appear(6),
        FilterChips(
          options: const ['Toutes', 'Fort coef. (≥ 4)', 'À renforcer'],
          index: _filter,
          onChanged: (i) => setState(() => _filter = i),
        ).appear(7),
        const SizedBox(height: 12),
        AnimatedSize(
          duration: Motion.d(300),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: filtered.isEmpty
              ? Panel(child: Text('Aucune matière dans ce filtre. Bon travail.', style: T.bodySm))
              : Group(children: [
                  for (final x in filtered.take(6))
                    RowTile(
                      leading: IconTile(x.def.icon),
                      title: x.name,
                      subtitle: x.def.practical ? 'Épreuve pratique' : '${x.chapters.length} chapitres · ${x.mastered} maîtrisé(s)',
                      below: MasteryBar(x.level),
                      trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        CoefBadge(x.coef, strong: x.coef >= 4),
                        const SizedBox(height: 6),
                        Text('${x.level.round()} %', style: T.num.copyWith(fontSize: 13, color: C.level(x.level))),
                      ]),
                      onTap: () => push(context, SubjectScreen(subjectId: x.id)),
                    ),
                ]),
        ).appear(8),
        if (s.activity.isNotEmpty) ...[
          const SizedBox(height: 26),
          const SectionHeader('Activité récente').appear(9),
          Group(children: [
            for (final a in s.activity.take(4))
              RowTile(
                dense: true,
                leading: IconTile(_activityIcon(a.kind), size: 36, fg: a.kind == 'abstain' ? C.amber : C.ink2),
                title: a.title,
                subtitle: '${a.detail} · ${DateFormat('d MMM, HH:mm', 'fr_FR').format(a.at)}',
              ),
          ]).appear(10),
        ],
      ],
    );
  }
}

IconData _activityIcon(String k) => switch (k) {
      'quiz' => I.list,
      'test' => I.target,
      'exercise' => I.pencil,
      'ask' => I.assistant,
      'abstain' => I.shieldNo,
      'pack' => I.download,
      'export' => I.export,
      _ => I.clock,
    };

class _HeroStat extends StatelessWidget {
  const _HeroStat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: T.num.copyWith(color: Colors.white, fontSize: 17)),
        const SizedBox(height: 2),
        Text(label, style: T.caption.copyWith(color: Colors.white60, fontSize: 11.5)),
      ]),
    );
  }
}

/// Barre de progression vers l'objectif (repere vert sur l'objectif).
class _TargetBar extends StatelessWidget {
  const _TargetBar({required this.value, required this.target});
  final double value;
  final double target;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      return SizedBox(
        height: 14,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 4, child: MasteryBar(value / 20 * 100, color: C.greenBright, track: const Color(0x26FFFFFF))),
          Positioned(
            left: c.maxWidth * target / 20 - 1,
            top: 0,
            child: Container(width: 2, height: 14, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(1))),
          ),
        ]),
      );
    });
  }
}
