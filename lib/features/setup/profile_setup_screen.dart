import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/ui.dart';
import '../../data/curriculum.dart';
import '../../data/state.dart';
import 'pack_screen.dart';
import 'setup_widgets.dart';

/// Creation du profil (EF1) : pseudo, examen, serie, langue vivante.
/// Aucune donnee personnelle : ni nom, ni e-mail, ni numero.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, this.editing = false});
  final bool editing;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _name = TextEditingController();
  Exam? _exam;
  String? _serie;
  String _lv2 = 'Allemand';

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context);
    if (s.hasProfile) {
      _name.text = s.pseudo;
      _exam = s.profile.exam;
      _serie = s.profile.serie;
      _lv2 = s.lv2 ?? 'Allemand';
    }
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  ProfileDef? get _profile {
    if (_exam == null) return null;
    if (_exam != Exam.bepc && _serie == null) return null;
    return profiles[profileKeyFor(_exam!, _serie)];
  }

  bool get _valid => _name.text.trim().isNotEmpty && _profile != null;

  void _submit() {
    final p = _profile!;
    final s = AppScope.read(context);
    final changed = s.hasProfile && s.profileKey != p.key;
    s.setProfile(pseudo: _name.text, key: p.key, lv2: _lv2);
    Haptics.success();
    if (widget.editing && !changed) {
      Navigator.of(context).pop();
      showToast(context, 'Profil mis à jour');
      return;
    }
    if (widget.editing) {
      resetTo(context, const PackScreen());
    } else {
      replaceWith(context, const PackScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SetupHeader(step: 1, title: widget.editing ? 'Modifier mon profil' : null, showBack: widget.editing),
            Expanded(
              child: ListView(
                physics: scrollPhysics,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  Text(widget.editing ? 'Ton profil' : 'Créons ton profil', style: T.display).appear(0),
                  const SizedBox(height: 8),
                  Text('Il reste sur ce téléphone. Pas de nom, pas d\'e-mail : un pseudo suffit.',
                          style: T.body.copyWith(color: C.ink2))
                      .appear(1),
                  const SizedBox(height: 26),
                  _Label('Ton pseudo').appear(2),
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 20,
                    style: T.title.copyWith(fontSize: 16.5),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'Ex. : Awa',
                      hintStyle: T.title.copyWith(color: C.ink3, fontWeight: FontWeight.w500),
                      filled: true,
                      fillColor: C.surface,
                      prefixIcon: const Icon(I.profile, color: C.ink3, size: 20),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: C.line)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: C.violet, width: 1.6)),
                    ),
                  ).appear(3),
                  const SizedBox(height: 26),
                  _Label('Quel examen prépares-tu ?').appear(4),
                  for (final (i, e) in Exam.values.indexed) ...[
                    ChoiceRow(
                      title: e.label,
                      subtitle: e.classLabel,
                      selected: _exam == e,
                      leading: IconTile(e == Exam.bepc ? I.subjects : (e == Exam.probatoire ? I.docCheck : I.sealFill),
                          bg: _exam == e ? C.violetSoft : C.fill, fg: _exam == e ? C.violet : C.ink2),
                      onTap: () => setState(() {
                        _exam = e;
                        if (e == Exam.bepc) _serie = null;
                      }),
                    ).appear(5 + i),
                    const SizedBox(height: 10),
                  ],
                  AnimatedSize(
                    duration: Motion.d(320),
                    curve: Curves.easeOutCubic,
                    child: _exam == null || _exam == Exam.bepc
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _Label('Ta série'),
                                Row(
                                  children: [
                                    for (final s in series) ...[
                                      Expanded(child: _SerieChip(label: s, selected: _serie == s, onTap: () => setState(() => _serie = s))),
                                      if (s != series.last) const SizedBox(width: 8),
                                    ],
                                  ],
                                ),
                                if (_serie != null) ...[
                                  const SizedBox(height: 10),
                                  Text('Série $_serie : ${seriesDescription[_serie]}', style: T.caption),
                                ],
                              ],
                            ),
                          ),
                  ),
                  AnimatedSize(
                    duration: Motion.d(320),
                    curve: Curves.easeOutCubic,
                    child: p == null || !p.hasLv2
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _Label('Langue vivante II'),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final l in lv2Options)
                                      _SerieChip(label: l, selected: _lv2 == l, onTap: () => setState(() => _lv2 = l), wide: true),
                                  ],
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 26),
                  AnimatedSwitcher(
                    duration: Motion.d(320),
                    child: p == null ? const SizedBox(key: ValueKey('none')) : _ProfileSummary(key: ValueKey(p.key), profile: p, lv2: _lv2),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottom),
              decoration: const BoxDecoration(color: C.surface, border: Border(top: BorderSide(color: C.line))),
              child: Btn(widget.editing ? 'Enregistrer' : 'Continuer', onTap: _valid ? _submit : null),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(text, style: T.title.copyWith(fontSize: 15)));
}

class _SerieChip extends StatelessWidget {
  const _SerieChip({required this.label, required this.selected, required this.onTap, this.wide = false});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.d(200),
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: wide ? 18 : 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? C.violetWash : C.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? C.violet : C.line, width: selected ? 1.6 : 1),
        ),
        child: Text(label,
            style: T.title.copyWith(fontSize: wide ? 14.5 : 16, color: selected ? C.violet : C.ink, fontWeight: FontWeight.w800)),
      ),
    );
  }
}

/// Resume du socle : nombre de matieres, total des coefficients, repartition.
class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({super.key, required this.profile, required this.lv2});
  final ProfileDef profile;
  final String lv2;

  @override
  Widget build(BuildContext context) {
    final entries = profile.coefs.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Overline('Ton socle'),
              const Spacer(),
              Text(profile.label, style: T.caption.copyWith(color: C.violet, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CountUp(entries.length.toDouble(), style: T.h1.copyWith(fontSize: 30), duration: 600),
              const SizedBox(width: 6),
              Padding(padding: const EdgeInsets.only(bottom: 5), child: Text('matières', style: T.bodySm)),
              const SizedBox(width: 18),
              CountUp(profile.total.toDouble(), style: T.h1.copyWith(fontSize: 30), duration: 600),
              const SizedBox(width: 6),
              Padding(padding: const EdgeInsets.only(bottom: 5), child: Text('coefficients', style: T.bodySm)),
            ],
          ),
          const SizedBox(height: 14),
          CoefStrip(entries: entries, total: profile.total),
          const SizedBox(height: 10),
          Text(
            'Poids des matières : ${subjectName(entries[0].key, lv2: lv2)} ${entries[0].value}, ${subjectName(entries[1].key, lv2: lv2)} ${entries[1].value}, ${subjectName(entries[2].key, lv2: lv2)} ${entries[2].value}…',
            style: T.caption,
          ),
          const SizedBox(height: 4),
          Text('Source : ${profile.exam == Exam.bepc ? 'arrêté n°239/23/MINESEC' : 'arrêté n°92/22/MINESEC'}',
              style: T.caption.copyWith(fontSize: 11.5, color: C.ink3)),
        ],
      ),
    );
  }
}
