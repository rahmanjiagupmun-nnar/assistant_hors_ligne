import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/ui.dart';
import '../../data/state.dart';
import 'level_test_screen.dart';
import 'setup_widgets.dart';

/// Tailles du pack d'un profil (hypothese du document : < 1,5 Go).
class PackSizes {
  PackSizes(int subjects)
      : base = 920,
        modules = 10 + subjects * 10,
        corpus = 55;
  final int base;
  final int modules;
  final int corpus;
  int get total => base + modules + corpus;
}

String fmtMo(num mo) => mo >= 1000 ? '${fmtNum(mo / 1000, 2)} Go' : '${mo.round()} Mo';

enum _Source { download, card }

enum _Phase { choose, transfer, verify, done }

/// Obtention du pack du profil (figure 3.4) : telechargement avec reprise
/// ou import depuis la carte memoire (EF11), puis verification d'integrite.
class PackScreen extends StatefulWidget {
  const PackScreen({super.key, this.fromProfile = false});
  final bool fromProfile;

  @override
  State<PackScreen> createState() => _PackScreenState();
}

class _PackScreenState extends State<PackScreen> {
  _Source _source = _Source.download;
  _Phase _phase = _Phase.choose;
  double _progress = 0;
  bool _cut = false;
  int _verified = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    Haptics.light();
    setState(() {
      _phase = _Phase.transfer;
      _progress = 0;
    });
    final fast = _source == _Source.card;
    var paused = false;
    _timer = Timer.periodic(const Duration(milliseconds: 40), (t) {
      if (!mounted || paused) return;
      setState(() {
        _progress += fast ? 0.016 : 0.0105;
        // demonstration de la reprise apres coupure (telechargement uniquement)
        if (!fast && !_cut && _progress >= 0.46) {
          _cut = true;
          paused = true;
          Future<void>.delayed(const Duration(milliseconds: 1600), () {
            if (!mounted) return;
            setState(() {});
            paused = false;
          });
        }
        if (_progress >= 1) {
          _progress = 1;
          t.cancel();
          _verify();
        }
      });
    });
  }

  Future<void> _verify() async {
    setState(() => _phase = _Phase.verify);
    for (var i = 1; i <= 3; i++) {
      await Future<void>.delayed(Duration(milliseconds: Motion.reduced ? 150 : 650));
      if (!mounted) return;
      Haptics.tap();
      setState(() => _verified = i);
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Haptics.success();
    AppScope.read(context).setPackReady();
    setState(() => _phase = _Phase.done);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sizes = PackSizes(s.profile.coefs.length);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SetupHeader(step: 2),
            Expanded(
              child: ListView(
                physics: scrollPhysics,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  Text('Installe le pack\n${s.profile.label}', style: T.display).appear(0),
                  const SizedBox(height: 8),
                  Text('Le modèle et les modules de tes matières, à installer une seule fois. Ensuite, plus besoin de connexion.',
                          style: T.body.copyWith(color: C.ink2))
                      .appear(1),
                  const SizedBox(height: 24),
                  AnimatedSwitcher(
                    duration: Motion.d(380),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(a), child: child),
                    ),
                    child: switch (_phase) {
                      _Phase.choose => _choose(sizes),
                      _Phase.transfer => _transfer(sizes),
                      _Phase.verify || _Phase.done => _verifyView(sizes),
                    },
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottom),
              decoration: const BoxDecoration(color: C.surface, border: Border(top: BorderSide(color: C.line))),
              child: switch (_phase) {
                _Phase.choose => Btn(_source == _Source.download ? 'Télécharger le pack' : 'Choisir le fichier', onTap: _start),
                _Phase.done => Btn('Passer le test de niveau',
                    onTap: () => replaceWith(context, const LevelTestScreen()), trailingIcon: I.arrowRight),
                _ => const Btn('Installation en cours…'),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _choose(PackSizes sizes) {
    return Column(
      key: const ValueKey('choose'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceRow(
          title: 'Télécharger',
          subtitle: 'Connexion détectée · ${fmtMo(sizes.total)} · reprise automatique en cas de coupure',
          selected: _source == _Source.download,
          leading: IconTile(I.download, bg: _source == _Source.download ? C.violetSoft : C.fill, fg: _source == _Source.download ? C.violet : C.ink2),
          onTap: () => setState(() => _source = _Source.download),
        ).appear(2),
        const SizedBox(height: 10),
        ChoiceRow(
          title: 'Importer depuis la carte mémoire',
          subtitle: 'Fichier .mboa reçu d\'un camarade ou de l\'établissement, sans connexion',
          selected: _source == _Source.card,
          leading: IconTile(I.memoryCard, bg: _source == _Source.card ? C.violetSoft : C.fill, fg: _source == _Source.card ? C.violet : C.ink2),
          onTap: () => setState(() => _source = _Source.card),
        ).appear(3),
        const SizedBox(height: 24),
        const Overline('Contenu du pack').appear(4),
        const SizedBox(height: 10),
        Group(children: [
          _sizeRow(I.cube, 'Modèle de base quantifié', 'Partagé par tous les profils · 4 bits', sizes.base),
          _sizeRow(I.layers, 'Modules de tes matières', 'Un module léger par matière et par niveau', sizes.modules),
          _sizeRow(I.annales, 'Corpus et annales', 'Programmes, fiches, sujets corrigés', sizes.corpus),
        ]).appear(5),
      ],
    );
  }

  Widget _sizeRow(IconData icon, String title, String sub, int mo) {
    return RowTile(
      leading: IconTile(icon, size: 38),
      title: title,
      subtitle: sub,
      trailing: Text(fmtMo(mo), style: T.num.copyWith(fontSize: 14)),
    );
  }

  Widget _transfer(PackSizes sizes) {
    final done = sizes.total * _progress;
    final waiting = _cut && _progress < 0.5 && _progress >= 0.46;
    return Panel(
      key: const ValueKey('transfer'),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Overline(_source == _Source.download ? 'Téléchargement' : 'Import depuis la carte mémoire'),
              const Spacer(),
              Text('${(_progress * 100).round()} %', style: T.num.copyWith(color: C.violet)),
            ],
          ),
          const SizedBox(height: 14),
          Text('${fmtMo(done)} sur ${fmtMo(sizes.total)}', style: T.h1),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 10,
              backgroundColor: C.fill,
              valueColor: AlwaysStoppedAnimation(waiting ? C.amber : C.violet),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: Motion.d(250),
            child: waiting
                ? Row(
                    key: const ValueKey('cut'),
                    children: [
                      const Icon(I.offline, size: 16, color: C.amber),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Connexion interrompue · reprise automatique là où elle s\'est arrêtée', style: T.caption.copyWith(color: C.amber))),
                    ],
                  )
                : Row(
                    key: const ValueKey('ok'),
                    children: [
                      const Icon(I.shieldOk, size: 16, color: C.ink3),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                            _source == _Source.download
                                ? (_cut ? 'Reprise effectuée · aucune donnée perdue' : 'Tu peux couper la connexion : le téléchargement reprendra')
                                : 'pack_${AppScope.read(context).profile.key}_v1.3.mboa · carte SD',
                            style: T.caption),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _verifyView(PackSizes sizes) {
    final items = [
      ('Modèle de base', fmtMo(sizes.base)),
      ('Modules du profil', fmtMo(sizes.modules)),
      ('Corpus et annales', fmtMo(sizes.corpus)),
    ];
    return Column(
      key: const ValueKey('verify'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Panel(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ProgressRing(
                value: _phase == _Phase.done ? 100 : _verified / 3 * 100,
                size: 56,
                stroke: 6,
                color: C.green,
                child: AnimatedSwitcher(
                  duration: Motion.d(250),
                  child: _phase == _Phase.done
                      ? const Icon(I.check, color: C.green, size: 24, key: ValueKey('ok'))
                      : Text('$_verified/3', key: ValueKey(_verified), style: T.num.copyWith(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_phase == _Phase.done ? 'Pack prêt' : 'Vérification de l\'intégrité', style: T.h2),
                    const SizedBox(height: 3),
                    Text(_phase == _Phase.done ? 'Tout fonctionne désormais sans connexion.' : 'Empreinte de chaque fichier contrôlée',
                        style: T.bodySm),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Group(children: [
          for (var i = 0; i < items.length; i++)
            RowTile(
              dense: true,
              leading: AnimatedSwitcher(
                duration: Motion.d(250),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: _verified > i
                    ? const Icon(I.checkCircle, color: C.green, size: 22, key: ValueKey('y'))
                    : const SizedBox(width: 22, height: 22, key: ValueKey('n'), child: CircularProgressIndicator(strokeWidth: 2, color: C.violetLight)),
              ),
              title: items[i].$1,
              trailing: Text(items[i].$2, style: T.caption),
            ),
        ]),
      ],
    );
  }
}
