import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ui.dart';
import '../../data/content.dart';
import '../../data/curriculum.dart';
import '../../data/state.dart';
import '../shell/shell.dart';

/// Test de niveau initial (EF7).
class LevelTestScreen extends StatelessWidget {
  const LevelTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.read(context);
    final qs = levelTestFor(s.profile, lv2: s.lv2);
    return QuizScreen(
      title: 'Test de niveau',
      subtitle: '${s.profile.label} · questions d\'annales vérifiées',
      questions: qs,
      onFinish: (ctx, results) {
        final per = <String, (int, int)>{};
        for (var i = 0; i < qs.length; i++) {
          final r = per[qs[i].subject] ?? (0, 0);
          per[qs[i].subject] = (r.$1 + (results[i] ? 1 : 0), r.$2 + 1);
        }
        s.applyLevelTest(per);
        replaceWith(ctx, _LevelResult(per: per), anim: PageAnim.scale);
      },
    );
  }
}

class _LevelResult extends StatelessWidget {
  const _LevelResult({required this.per});
  final Map<String, (int, int)> per;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final (ps, pi) = s.priority;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: scrollPhysics,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  Center(child: SizedBox(width: 150, height: 150, child: Lottie.asset('assets/lottie/success.json', repeat: false))),
                  Text('Ton point de départ', style: T.display, textAlign: TextAlign.center).appear(0),
                  const SizedBox(height: 6),
                  Text('Tes priorités sont calculées avec les coefficients de ${s.profile.label}.',
                          style: T.body.copyWith(color: C.ink2), textAlign: TextAlign.center)
                      .appear(1),
                  const SizedBox(height: 22),
                  Panel(
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Overline('Moyenne estimée'),
                          const SizedBox(height: 6),
                          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            CountUp(s.estimatedMark, decimals: 1, style: T.hero.copyWith(fontSize: 44, color: C.indigo)),
                            Padding(padding: const EdgeInsets.only(bottom: 6, left: 4), child: Text('/ 20', style: T.title.copyWith(color: C.ink3))),
                          ]),
                        ]),
                      ),
                      ProgressRing(value: s.index, size: 70, color: C.level(s.index), child: Text('${s.index.round()} %', style: T.num.copyWith(fontSize: 14))),
                    ]),
                  ).appear(2),
                  const SizedBox(height: 12),
                  Group(children: [
                    for (final e in per.entries)
                      RowTile(
                        leading: IconTile(subjectDefs[e.key]!.icon),
                        title: subjectName(e.key, lv2: s.lv2),
                        subtitle: '${e.value.$1} bonne(s) réponse(s) sur ${e.value.$2}',
                        trailing: Pill(levelLabel(s.subject(e.key).level), tone: levelTone(s.subject(e.key).level)),
                      ),
                  ]).appear(3),
                  const SizedBox(height: 12),
                  NoteBlock(
                    title: 'Priorité conseillée',
                    icon: I.target,
                    child: Text('${ps.name} · ${ps.chapters[pi]} (coef. ${ps.coef})', style: T.title.copyWith(color: C.indigo)),
                  ).appear(4),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Btn('Découvrir mon tableau de bord', onTap: () => resetTo(context, const Shell())),
            ),
          ],
        ),
      ),
    );
  }
}

/// Moteur de quiz commun (test de niveau EF7, quiz de chapitre EF14).
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.title, required this.subtitle, required this.questions, required this.onFinish});
  final String title;
  final String subtitle;
  final List<Question> questions;
  final void Function(BuildContext context, List<bool> results) onFinish;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _i = 0;
  int? _sel;
  bool _checked = false;
  final List<bool> _results = [];

  Question get _q => widget.questions[_i];

  void _validate() {
    final ok = _sel == _q.answer;
    ok ? Haptics.success() : Haptics.error();
    setState(() {
      _checked = true;
      _results.add(ok);
    });
  }

  void _next() {
    if (_i == widget.questions.length - 1) {
      widget.onFinish(context, _results);
      return;
    }
    setState(() {
      _i++;
      _sel = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.questions.length;
    final s = AppScope.read(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final ok = _checked && _sel == _q.answer;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 6),
              child: Row(children: [
                RoundIconBtn(I.close, onTap: () => Navigator.of(context).maybePop(), border: false, bg: Colors.transparent),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.title, style: T.title),
                    Text(widget.subtitle, style: T.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
                Text('${_i + 1}/$n', style: T.num.copyWith(color: C.violet)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Row(children: [
                for (var k = 0; k < n; k++) ...[
                  Expanded(
                    child: AnimatedContainer(
                      duration: Motion.d(300),
                      height: 5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: k < _results.length ? (_results[k] ? C.green : C.red) : (k == _i ? C.violet : C.line),
                      ),
                    ),
                  ),
                  if (k < n - 1) const SizedBox(width: 5),
                ],
              ]),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.d(360),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a), child: c),
                ),
                child: ListView(
                  key: ValueKey(_i),
                  physics: scrollPhysics,
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  children: [
                    Row(children: [
                      Pill(subjectName(_q.subject, lv2: s.lv2), icon: subjectDefs[_q.subject]?.icon, tone: Tone.violet),
                      const SizedBox(width: 8),
                      Text('Réponse vérifiée', style: T.caption),
                    ]),
                    const SizedBox(height: 16),
                    Text(_q.q, style: T.h1.copyWith(fontSize: 21)),
                    const SizedBox(height: 22),
                    for (var k = 0; k < _q.options.length; k++) ...[
                      _Option(
                        letter: String.fromCharCode(65 + k),
                        text: _q.options[k],
                        state: !_checked
                            ? (_sel == k ? _OptState.selected : _OptState.idle)
                            : (k == _q.answer ? _OptState.correct : (k == _sel ? _OptState.wrong : _OptState.dim)),
                        onTap: _checked ? null : () => setState(() => _sel = k),
                      ),
                      const SizedBox(height: 10),
                    ],
                    AnimatedSize(
                      duration: Motion.d(300),
                      curve: Curves.easeOutCubic,
                      child: !_checked
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: NoteBlock(
                                tone: ok ? Tone.green : Tone.amber,
                                title: ok ? 'Bonne réponse' : 'Pas tout à fait',
                                icon: ok ? I.checkCircle : I.warn,
                                child: Text(
                                  _q.explain.isNotEmpty ? _q.explain : 'La bonne réponse est : ${_q.options[_q.answer]}.',
                                  style: T.bodySm.copyWith(color: C.ink),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottom),
              decoration: const BoxDecoration(color: C.surface, border: Border(top: BorderSide(color: C.line))),
              child: _checked
                  ? Btn(_i == n - 1 ? 'Voir le résultat' : 'Question suivante', onTap: _next, trailingIcon: I.arrowRight)
                  : Btn('Valider', onTap: _sel == null ? null : _validate),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OptState { idle, selected, correct, wrong, dim }

class _Option extends StatelessWidget {
  const _Option({required this.letter, required this.text, required this.state, this.onTap});
  final String letter;
  final String text;
  final _OptState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, badgeBg, badgeFg) = switch (state) {
      _OptState.selected => (C.violetWash, C.violet, C.violet, Colors.white),
      _OptState.correct => (C.greenSoft, C.green, C.green, Colors.white),
      _OptState.wrong => (C.redSoft, C.red, C.red, Colors.white),
      _OptState.dim => (C.surface, C.line, C.fill, C.ink3),
      _OptState.idle => (C.surface, C.line, C.fill, C.ink2),
    };
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: AnimatedContainer(
        duration: Motion.d(220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: border, width: state == _OptState.idle || state == _OptState.dim ? 1 : 1.6),
        ),
        child: Row(children: [
          AnimatedContainer(
            duration: Motion.d(220),
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(9)),
            child: state == _OptState.correct
                ? const Icon(I.check, size: 16, color: Colors.white)
                : state == _OptState.wrong
                    ? const Icon(I.close, size: 15, color: Colors.white)
                    : Text(letter, style: T.num.copyWith(fontSize: 13, color: badgeFg)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: T.title.copyWith(fontWeight: FontWeight.w600, color: state == _OptState.dim ? C.ink3 : C.ink))),
        ]),
      ),
    );
  }
}
