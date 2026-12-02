import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/logo.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ui.dart';
import '../../data/assistant_engine.dart';
import '../../data/state.dart';
import '../study/chapter_screen.dart';

class _Msg {
  _Msg.user(this.text)
      : user = true,
        reply = null;
  _Msg.ai(this.reply)
      : user = false,
        text = '';
  final bool user;
  final String text;
  final AssistantReply? reply;
  String phase = 'Vérification du périmètre…';
  int shownWords = 0;
  bool done = false;
  double seconds = 0;
}

/// Assistant hors ligne : toujours lie a une matiere et un chapitre du profil.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, this.subjectId, this.chapterIndex, this.standalone = false});
  final String? subjectId;
  final int? chapterIndex;
  final bool standalone;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  String? _subject;
  int _chapter = 0;
  bool _math = false;
  bool _busy = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _ensureContext(AppState s) {
    if (_subject != null) return;
    if (widget.subjectId != null) {
      _subject = widget.subjectId;
      _chapter = widget.chapterIndex ?? 0;
    } else {
      final (ps, pi) = s.priority;
      _subject = ps.id;
      _chapter = pi;
    }
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: Motion.d(300), curve: Curves.easeOutCubic);
    });
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _busy) return;
    final s = AppScope.read(context);
    final x = s.subject(_subject!);
    _ctrl.clear();
    Haptics.light();
    final reply = answer(text, profile: s.profile, subject: x.id, chapter: x.chapters[_chapter], lv2: s.lv2);
    final m = _Msg.ai(reply);
    setState(() {
      _busy = true;
      _msgs.add(_Msg.user(text));
      _msgs.add(m);
    });
    _toEnd();
    final sw = Stopwatch()..start();
    await Future<void>.delayed(Duration(milliseconds: Motion.reduced ? 100 : 550));
    if (!mounted) return;
    setState(() => m.phase = reply.verdict == Verdict.outOfScope ? 'Hors du périmètre du profil' : 'Recherche dans le programme local…');
    await Future<void>.delayed(Duration(milliseconds: Motion.reduced ? 100 : 650));
    if (!mounted) return;
    final words = reply.lines.join(' ').split(' ').length;
    final c = Completer<void>();
    Timer.periodic(Duration(milliseconds: Motion.reduced ? 1 : 28), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => m.shownWords = (m.shownWords + 2).clamp(0, words));
      if (m.shownWords % 12 == 0) _toEnd();
      if (m.shownWords >= words) {
        t.cancel();
        c.complete();
      }
    });
    await c.future;
    if (!mounted) return;
    m.seconds = sw.elapsedMilliseconds / 1000;
    setState(() {
      m.done = true;
      _busy = false;
    });
    reply.verdict == Verdict.answer ? Haptics.success() : Haptics.light();
    s.recordAsk(switch (reply.verdict) { Verdict.answer => 'answer', Verdict.outOfScope => 'scope', Verdict.lowConfidence => 'low' }, text);
    _toEnd();
  }

  void _pickContext(AppState s) {
    showAppSheet<void>(context, builder: (ctx) {
      final subs = s.subjects.where((e) => !e.def.practical).toList();
      return SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 8), child: Row(children: [Text('Contexte de la question', style: T.h2)])),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
              for (final x in subs) ...[
                Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 8), child: Overline(x.name)),
                Group(children: [
                  for (var i = 0; i < x.chapters.length; i++)
                    RowTile(
                      dense: true,
                      title: x.chapters[i],
                      titleStyle: T.bodySm.copyWith(color: C.ink, fontWeight: FontWeight.w600),
                      trailing: x.id == _subject && i == _chapter ? const Icon(I.checkCircle, color: C.violet, size: 20) : null,
                      chevron: false,
                      onTap: () {
                        setState(() {
                          _subject = x.id;
                          _chapter = i;
                        });
                        Navigator.of(ctx).pop();
                      },
                    ),
                ]),
              ],
            ]),
          ),
        ]),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    _ensureContext(s);
    final x = s.subject(_subject!);
    final chapter = x.chapters[_chapter];
    final top = widget.standalone ? 0.0 : MediaQuery.paddingOf(context).top;
    final body = Column(children: [
      // en-tete : contexte toujours visible
      Padding(
        padding: EdgeInsets.fromLTRB(widget.standalone ? 8 : 20, top + (widget.standalone ? 4 : 12), 16, 10),
        child: Row(children: [
          if (widget.standalone) RoundIconBtn(I.back, onTap: () => Navigator.of(context).maybePop(), border: false, bg: Colors.transparent),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Text('Assistant', style: T.h1), const SizedBox(width: 6), const IaBadge(height: 18)]),
              const SizedBox(height: 2),
              Text('Modèle local · aucune donnée envoyée', style: T.caption),
            ]),
          ),
          const OfflinePill(),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Pressable(
          onTap: () => _pickContext(s),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.line)),
            child: Row(children: [
              Icon(x.def.icon, size: 18, color: C.violet),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${x.name} · ', style: T.bodySm.copyWith(color: C.ink2, fontWeight: FontWeight.w700)),
                  TextSpan(text: chapter, style: T.bodySm.copyWith(color: C.ink, fontWeight: FontWeight.w700)),
                ]), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const Icon(I.chevronDown, size: 15, color: C.ink3),
            ]),
          ),
        ),
      ),
      Expanded(
        child: _msgs.isEmpty
            ? _empty(s, x.id, chapter)
            : ListView.builder(
                controller: _scroll,
                physics: scrollPhysics,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                itemCount: _msgs.length,
                itemBuilder: (context, i) => _bubble(_msgs[i], x.id),
              ),
      ),
      _composer(),
    ]);
    if (!widget.standalone) return body;
    return Scaffold(backgroundColor: C.bg, body: SafeArea(child: body));
  }

  Widget _empty(AppState s, String subjectId, String chapter) {
    final sug = suggestionsFor(s.profile, subjectId, chapter);
    return ListView(physics: scrollPhysics, padding: const EdgeInsets.fromLTRB(20, 28, 20, 20), children: [
      const Center(child: AssistantAvatar(size: 56)).appear(0),
      const SizedBox(height: 16),
      Text('Pose une question sur ton programme', style: T.h2, textAlign: TextAlign.center).appear(1),
      const SizedBox(height: 6),
      Text('Chaque réponse indique son niveau de confiance. Hors programme, l\'assistant s\'abstient.',
              style: T.bodySm, textAlign: TextAlign.center)
          .appear(2),
      const SizedBox(height: 24),
      const Overline('Suggestions').appear(3),
      const SizedBox(height: 10),
      for (final (i, q) in sug.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Pressable(
            onTap: () => _send(q),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.line)),
              child: Row(children: [
                Icon(i == sug.length - 1 ? I.shieldNo : I.assistant, size: 17, color: i == sug.length - 1 ? C.amber : C.ink3),
                const SizedBox(width: 10),
                Expanded(child: Text(q, style: T.bodySm.copyWith(color: C.ink, fontWeight: FontWeight.w600))),
                if (i == sug.length - 1) Text('test abstention', style: T.caption.copyWith(fontSize: 11)),
              ]),
            ),
          ),
        ).appear(4 + i),
    ]);
  }

  Widget _bubble(_Msg m, String subjectId) {
    if (m.user) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: const BoxDecoration(
            color: C.violet,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(5)),
          ),
          child: Text(m.text, style: T.body.copyWith(color: Colors.white, fontSize: 14.5)),
        ),
      ).appear(0, dy: 6);
    }
    final r = m.reply!;
    final allWords = r.lines.join('\n').split(' ');
    final visible = allWords.take(m.shownWords).join(' ');
    final started = m.shownWords > 0;
    final (bg, border) = switch (r.verdict) {
      Verdict.answer => (C.surface, C.line),
      Verdict.outOfScope => (C.amberSoft, C.amberLine),
      Verdict.lowConfidence => (C.blueSoft, C.blueLine),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const AssistantAvatar(size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: AnimatedContainer(
            duration: Motion.d(250),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: started ? bg : C.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: started ? border : C.line)),
            child: !started
                ? Row(children: [
                    const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: C.violet)),
                    const SizedBox(width: 10),
                    Text(m.phase, style: T.caption),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (r.verdict != Verdict.answer) ...[
                      Row(children: [
                        Icon(r.verdict == Verdict.outOfScope ? I.shieldNo : I.shieldWarn, size: 17, color: r.verdict == Verdict.outOfScope ? C.amber : C.blue),
                        const SizedBox(width: 6),
                        Text(r.verdict == Verdict.outOfScope ? 'Abstention · ${r.reason}' : 'Abstention · confiance insuffisante',
                            style: T.caption.copyWith(color: r.verdict == Verdict.outOfScope ? C.amber : C.blue, fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 8),
                    ],
                    Text(visible, style: T.body.copyWith(fontSize: 14.5, height: 1.55)),
                    if (m.done && r.excerpt != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(12)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Overline('Extrait du programme'),
                          const SizedBox(height: 6),
                          Text('« ${r.excerpt} »', style: T.bodySm.copyWith(color: C.ink, fontStyle: FontStyle.italic)),
                        ]),
                      ),
                    ],
                    if (m.done) ...[
                      const SizedBox(height: 12),
                      if (r.verdict == Verdict.answer) ...[
                        Row(children: [
                          ConfidenceMeter(r.confidence),
                          const SizedBox(width: 8),
                          Text(confidenceLabel(r.confidence), style: T.caption.copyWith(color: confidenceColor(r.confidence), fontWeight: FontWeight.w800)),
                          const Spacer(),
                          Text('${fmtNum(m.seconds, 1)} s · local', style: T.caption.copyWith(fontSize: 11)),
                        ]),
                        const SizedBox(height: 8),
                        for (final src in r.sources)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(children: [
                              const Icon(I.docCheck, size: 13, color: C.ink3),
                              const SizedBox(width: 6),
                              Expanded(child: Text(src, style: T.caption.copyWith(fontSize: 11.5))),
                            ]),
                          ),
                      ] else
                        Btn.secondary('Revenir au cours du chapitre', compact: true, icon: I.subjects, onTap: () {
                          final s = AppScope.read(context);
                          final x = s.subject(_subject!);
                          push(context, ChapterScreen(subjectId: x.id, index: _chapter));
                        }),
                    ],
                  ]),
          ),
        ),
      ]),
    ).appear(0, dy: 6);
  }

  Widget _composer() {
    const keys = ['√', 'x²', '∫', 'lim', '∑', '→', '≠', '≤', 'Δ', 'π', '∞'];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: const BoxDecoration(color: C.surface, border: Border(top: BorderSide(color: C.line))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedSize(
          duration: Motion.d(220),
          child: !_math
              ? const SizedBox(width: double.infinity)
              : SizedBox(
                  height: 44,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final k in keys)
                      Padding(
                        padding: const EdgeInsets.only(right: 6, bottom: 8),
                        child: Pressable(
                          onTap: () {
                            _ctrl.text += k;
                            _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
                          },
                          child: Container(
                            width: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(10)),
                            child: Text(k, style: T.formula.copyWith(fontSize: 15)),
                          ),
                        ),
                      ),
                  ]),
                ),
        ),
        Row(children: [
          RoundIconBtn(I.sum, size: 42, onTap: () => setState(() => _math = !_math), bg: _math ? C.violetSoft : C.fill, tint: _math ? C.violet : C.ink2, border: false),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _ctrl,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _send(),
              style: T.body.copyWith(fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Pose ta question…',
                hintStyle: T.body.copyWith(color: C.ink3, fontSize: 15),
                filled: true,
                fillColor: C.fill,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder(
            valueListenable: _ctrl,
            builder: (context, v, _) => RoundIconBtn(I.send, size: 42, onTap: v.text.trim().isEmpty || _busy ? null : _send,
                bg: v.text.trim().isEmpty || _busy ? C.fill : C.violet, tint: v.text.trim().isEmpty || _busy ? C.ink3 : Colors.white, border: false),
          ),
        ]),
      ]),
    );
  }
}
