import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ui.dart';
import '../../data/content.dart';
import '../../data/state.dart';
import '../assistant/assistant_screen.dart';
import '../setup/level_test_screen.dart' show QuizScreen;

/// Chapitre : parcours ajuste au niveau (EF8), cours, exercices (EF9),
/// quiz du chapitre propose a l'ouverture (EF14).
class ChapterScreen extends StatefulWidget {
  const ChapterScreen({super.key, required this.subjectId, required this.index});
  final String subjectId;
  final int index;

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  int _tab = 0;
  int _seed = DateTime.now().millisecondsSinceEpoch % 1000;
  int? _varSel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = AppScope.read(context);
      if (s.quizScore(widget.subjectId, widget.index) == null) _offerQuiz();
    });
  }

  void _offerQuiz() {
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      showAppSheet<void>(context, builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const IconTile(I.list, size: 46, bg: C.violetSoft, fg: C.violet),
            const SizedBox(height: 14),
            Text('Faisons le point sur ce chapitre', style: T.h1),
            const SizedBox(height: 8),
            Text('5 questions, environ 3 minutes, sans connexion. Le résultat règle l\'ordre des explications et des exercices.',
                style: T.body.copyWith(color: C.ink2)),
            const SizedBox(height: 20),
            Btn('Commencer le quiz', onTap: () {
              Navigator.of(ctx).pop();
              _startQuiz();
            }),
            const SizedBox(height: 8),
            Center(child: Btn.ghost('Plus tard', onTap: () => Navigator.of(ctx).pop())),
          ]),
        );
      });
    });
  }

  void _startQuiz() {
    final s = AppScope.read(context);
    final x = s.subject(widget.subjectId);
    final qs = quizFor(x.id, x.chapters[widget.index], s.profile, lv2: s.lv2);
    push(
      context,
      QuizScreen(
        title: 'Quiz du chapitre',
        subtitle: x.chapters[widget.index],
        questions: qs,
        onFinish: (ctx, r) {
          final score = r.where((e) => e).length;
          final (old, nv) = s.applyQuiz(x.id, widget.index, score, qs.length);
          Navigator.of(ctx).pushReplacement(pageRoute(_QuizResult(score: score, total: qs.length, before: old, after: nv), anim: PageAnim.scale));
        },
      ),
      anim: PageAnim.axisY,
      fullscreen: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final x = s.subject(widget.subjectId);
    final chapter = x.chapters[widget.index];
    final level = s.chapterLevel(x.id, widget.index);
    final sheet = courseFor(x.id, chapter, s.profile);
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(title: chapter, subtitle: '${x.name} · ${s.profile.short}', actions: [
            RoundIconBtn(I.assistant, onTap: () => push(context, AssistantScreen(subjectId: x.id, chapterIndex: widget.index, standalone: true))),
          ]),
          Expanded(
            child: ListView(
              physics: scrollPhysics,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                Text(chapter, style: T.display.copyWith(fontSize: 25)).appear(0),
                const SizedBox(height: 14),
                _Path(level: level, quiz: s.quizScore(x.id, widget.index), onQuiz: _startQuiz, onTab: (t) => setState(() => _tab = t)).appear(1),
                const SizedBox(height: 18),
                Segmented(options: const ['Cours', 'Exercices', 'Quiz'], index: _tab, onChanged: (i) => setState(() => _tab = i)).appear(2),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: Motion.d(300),
                  transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
                  child: KeyedSubtree(
                    key: ValueKey(_tab),
                    child: switch (_tab) {
                      0 => _course(sheet),
                      1 => _exercises(s, x.id, chapter),
                      _ => _quizTab(s, x.id),
                    },
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _course(CourseSheet c) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Overline(c.detailed ? 'L\'essentiel' : 'Ce chapitre'),
          const SizedBox(height: 8),
          Text(c.essential, style: T.body),
        ]),
      ),
      const SizedBox(height: 12),
      NoteBlock(
        title: c.detailed ? 'À retenir' : 'Compétences attendues',
        icon: I.bookmark,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final k in c.keyPoints)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(k, style: c.detailed ? T.formula.copyWith(fontSize: 14.5) : T.bodySm.copyWith(color: C.ink)),
            ),
        ]),
      ),
      const SizedBox(height: 12),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Overline('Méthode d\'examen'),
          const SizedBox(height: 10),
          for (final (i, m) in c.method.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(7)),
                  child: Text('${i + 1}', style: T.num.copyWith(fontSize: 12, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(m, style: T.bodySm.copyWith(color: C.ink))),
              ]),
            ),
        ]),
      ),
      if (c.example.isNotEmpty) ...[
        const SizedBox(height: 12),
        NoteBlock(
          tone: Tone.green,
          title: c.exampleTitle,
          icon: I.check,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final l in c.example) Padding(padding: const EdgeInsets.only(bottom: 5), child: Text(l, style: T.formula.copyWith(fontSize: 14))),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      NoteBlock(
        tone: Tone.amber,
        title: 'Erreurs fréquentes',
        icon: I.warn,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final p in c.pitfalls) Padding(padding: const EdgeInsets.only(bottom: 5), child: Text('• $p', style: T.bodySm.copyWith(color: C.ink))),
        ]),
      ),
      const SizedBox(height: 14),
      Text('Source : programme officiel MINESEC · corpus local', style: T.caption),
    ]);
  }

  Widget _exercises(AppState s, String subjectId, String chapter) {
    final ex = exercisesFor(subjectId, chapter);
    final v = variantFor(subjectId, chapter, s.profile, _seed);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (ex.isEmpty && v == null)
        Panel(child: Text('Les sujets d\'annales de ce chapitre sont livrés avec le pack complet. Entraîne-toi avec le quiz en attendant.', style: T.bodySm)),
      for (final e in ex) _ExerciseCard(exercise: e, solved: s.isSolved(subjectId, widget.index), onSolved: () {
        s.markSolved(subjectId, widget.index, e.title);
        Haptics.success();
        showToast(context, 'Exercice résolu · maîtrise +4 %');
      }),
      if (v != null) ...[
        const SizedBox(height: 14),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Pill(v.kind, tone: Tone.blue),
              const Spacer(),
              Pressable(
                onTap: () => setState(() {
                  _seed++;
                  _varSel = null;
                }),
                child: Row(children: [
                  const Icon(I.refresh, size: 15, color: C.violet),
                  const SizedBox(width: 4),
                  Text('Nouvelle variante', style: T.caption.copyWith(color: C.violet, fontWeight: FontWeight.w800)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Text(v.prompt, style: T.formula.copyWith(fontSize: 17)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < v.options.length; i++)
                Pressable(
                  onTap: _varSel != null ? null : () {
                    i == v.answer ? Haptics.success() : Haptics.error();
                    setState(() => _varSel = i);
                  },
                  child: AnimatedContainer(
                    duration: Motion.d(200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _varSel == null ? C.surface : (i == v.answer ? C.greenSoft : (i == _varSel ? C.redSoft : C.surface)),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _varSel == null ? C.lineStrong : (i == v.answer ? C.green : (i == _varSel ? C.red : C.line))),
                    ),
                    child: Text(v.options[i], style: T.formula.copyWith(fontSize: 14.5)),
                  ),
                ),
            ]),
            if (_varSel != null) ...[
              const SizedBox(height: 12),
              Text(_varSel == v.answer ? 'Correct · vérifié automatiquement. ${v.solution}' : 'Réponse attendue : ${v.options[v.answer]}. ${v.solution}',
                  style: T.bodySm.copyWith(color: _varSel == v.answer ? C.greenInk : C.ink)),
            ],
          ]),
        ),
      ],
    ]);
  }

  Widget _quizTab(AppState s, String subjectId) {
    final q = s.quizScore(subjectId, widget.index);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Overline('Quiz du chapitre'),
        const SizedBox(height: 8),
        Text(q == null ? 'Pas encore évalué' : 'Dernier résultat : $q/5', style: T.h2),
        const SizedBox(height: 6),
        Text('5 questions d\'annales ou de gabarits vérifiés. Le résultat met à jour ton niveau sur ce chapitre.', style: T.bodySm),
        const SizedBox(height: 16),
        Btn(q == null ? 'Commencer le quiz' : 'Refaire le quiz', icon: I.play, onTap: _startQuiz),
      ]),
    );
  }
}

/// Parcours conseille (EF8) : l'ordre depend du niveau sur le chapitre.
class _Path extends StatelessWidget {
  const _Path({required this.level, required this.quiz, required this.onQuiz, required this.onTab});
  final int level;
  final int? quiz;
  final VoidCallback onQuiz;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final steps = level >= 75
        ? [('Évaluation', 'Vérifie que c\'est acquis', 2), ('Exercices d\'annales', 'Entraînement type examen', 1), ('Cours', 'Rappel rapide', 0)]
        : level >= 50
            ? [('Exercices d\'annales', 'Consolide par la pratique', 1), ('Cours', 'Revois les points faibles', 0), ('Évaluation', 'Mesure tes progrès', 2)]
            : [('Cours', 'Commence par l\'essentiel', 0), ('Exercices d\'annales', 'Applique la méthode', 1), ('Évaluation', 'Mesure tes progrès', 2)];
    return Panel(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Overline('Ton parcours'),
          const Spacer(),
          Pill('$level % · ${levelLabel(level)}', tone: levelTone(level)),
        ]),
        const SizedBox(height: 12),
        for (final (i, st) in steps.indexed)
          Pressable(
            onTap: () => onTab(st.$3),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 0 ? C.violet : C.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: i == 0 ? C.violet : C.lineStrong, width: 1.4),
                  ),
                  child: Text('${i + 1}', style: T.num.copyWith(fontSize: 12, color: i == 0 ? Colors.white : C.ink2)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(st.$1, style: T.title.copyWith(fontSize: 14.5, color: i == 0 ? C.ink : C.ink2))),
                Text(st.$2, style: T.caption),
              ]),
            ),
          ),
        const SizedBox(height: 4),
        Text('Ordre ajusté à ton niveau${quiz != null ? ' (quiz : $quiz/5)' : ''}.', style: T.caption.copyWith(fontSize: 11.5)),
      ]),
    );
  }
}

class _ExerciseCard extends StatefulWidget {
  const _ExerciseCard({required this.exercise, required this.solved, required this.onSolved});
  final Exercise exercise;
  final bool solved;
  final VoidCallback onSolved;

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.exercise;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(e.source, icon: I.annales),
          const Spacer(),
          Text('${e.points} pts · ${e.minutes} min', style: T.caption),
        ]),
        const SizedBox(height: 12),
        Text(e.title, style: T.h2),
        const SizedBox(height: 10),
        for (final l in e.statement) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(l, style: T.body.copyWith(fontSize: 14.5))),
        const SizedBox(height: 6),
        AnimatedSize(
          duration: Motion.d(320),
          curve: Curves.easeOutCubic,
          child: !_open
              ? const SizedBox(width: double.infinity)
              : NoteBlock(
                  tone: Tone.green,
                  title: 'Corrigé',
                  icon: I.check,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final (i, st) in e.steps.indexed)
                      Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('${i + 1}. $st', style: T.bodySm.copyWith(color: C.ink))),
                  ]),
                ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Btn.secondary(_open ? 'Masquer le corrigé' : 'Voir le corrigé', compact: true, icon: _open ? I.eyeOff : I.eye, onTap: () => setState(() => _open = !_open))),
          const SizedBox(width: 10),
          Expanded(
            child: widget.solved
                ? const Center(child: Pill('Résolu', icon: I.check, tone: Tone.green))
                : Btn('J\'ai réussi', compact: true, onTap: widget.onSolved),
          ),
        ]),
      ]),
    );
  }
}

class _QuizResult extends StatelessWidget {
  const _QuizResult({required this.score, required this.total, required this.before, required this.after});
  final int score;
  final int total;
  final int before;
  final int after;

  @override
  Widget build(BuildContext context) {
    final good = score >= (total * 0.6).ceil();
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(children: [
            const Spacer(),
            if (good) SizedBox(width: 150, height: 150, child: Lottie.asset('assets/lottie/success.json', repeat: false))
            else const IconTile(I.retry, size: 84, bg: C.amberSoft, fg: C.amber, radius: 28),
            const SizedBox(height: 12),
            Text('$score/$total', style: T.hero.copyWith(color: C.indigo)).appear(0),
            const SizedBox(height: 6),
            Text(good ? 'Beau travail' : 'On consolide', style: T.h1).appear(1),
            const SizedBox(height: 8),
            Text(good ? 'Ton niveau sur ce chapitre progresse.' : 'Reprends le cours puis refais le quiz : l\'ordre du parcours a été ajusté.',
                    textAlign: TextAlign.center, style: T.body.copyWith(color: C.ink2))
                .appear(2),
            const SizedBox(height: 24),
            Panel(
              child: Column(children: [
                Row(children: [
                  Text('Niveau du chapitre', style: T.bodySm),
                  const Spacer(),
                  Text('$before %', style: T.num.copyWith(color: C.ink3)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(I.arrowRight, size: 14, color: C.ink3)),
                  Text('$after %', style: T.num.copyWith(color: C.level(after))),
                ]),
                const SizedBox(height: 12),
                MasteryBar(after.toDouble(), delay: 300),
              ]),
            ).appear(3),
            const Spacer(),
            Btn('Revenir au chapitre', onTap: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}
