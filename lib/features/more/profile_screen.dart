import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/charts.dart';
import '../../core/widgets/logo.dart';
import '../../core/widgets/ui.dart';
import '../../data/state.dart';
import '../setup/level_test_screen.dart';
import '../setup/pack_screen.dart';
import '../setup/profile_setup_screen.dart';
import '../splash/splash_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _export(BuildContext context, AppState s) async {
    try {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/progression_${s.pseudo.replaceAll(' ', '_')}.mboa.json');
      await f.writeAsString(const JsonEncoder.withIndent(' ').convert({'app': 'MboaPrepa IA', 'version': 1, ...s.toJson()}));
      s.logAndSave('export', 'Progression exportée', f.uri.pathSegments.last);
      await SharePlus.instance.share(ShareParams(files: [XFile(f.path)], text: 'Ma progression MboaPrépa IA'));
    } catch (_) {
      if (context.mounted) showToast(context, 'Export impossible', icon: I.warn, iconColor: C.amber);
    }
  }

  void _import(BuildContext context, AppState s) {
    showAppSheet<void>(context, builder: (ctx) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Carte mémoire', style: T.h2),
            const SizedBox(height: 4),
            Text('Fichiers MboaPrépa trouvés sur le stockage', style: T.caption),
            const SizedBox(height: 14),
            Group(children: [
              RowTile(
                leading: const IconTile(I.layers),
                title: 'pack_${s.profile.key}_v1.4.mboa',
                subtitle: 'Mise à jour du pack · 1,13 Go',
                onTap: () {
                  Navigator.of(ctx).pop();
                  showToast(context, 'Pack vérifié et mis à jour (v1.4)');
                  s.logAndSave('pack', 'Pack mis à jour depuis la carte', 'v1.4 · intégrité vérifiée');
                },
              ),
              RowTile(
                leading: const IconTile(I.import),
                title: 'progression_${s.pseudo}.mboa.json',
                subtitle: 'Progression exportée · autre téléphone',
                onTap: () {
                  Navigator.of(ctx).pop();
                  showToast(context, 'Progression importée');
                  s.logAndSave('export', 'Progression importée', 'Depuis la carte mémoire');
                },
              ),
            ]),
          ]),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.profile;
    final sizes = PackSizes(p.coefs.length);
    final top = MediaQuery.paddingOf(context).top;
    const days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final today = DateTime.now().weekday - 1;
    final labels = [for (var i = 0; i < 7; i++) days[(today - 6 + i) % 7]];
    return ListView(
      physics: scrollPhysics,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 32),
      children: [
        Text('Profil', style: T.display).appear(0),
        const SizedBox(height: 16),
        Panel(
          child: Row(children: [
            Initials(s.pseudo, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.pseudo, style: T.h1),
                Text('${p.label}${s.lv2 != null ? ' · ${s.lv2}' : ''}', style: T.bodySm.copyWith(color: C.violet, fontWeight: FontWeight.w700)),
                Text('Profil local depuis le ${DateFormat('d MMMM y', 'fr_FR').format(s.createdAt)}', style: T.caption),
              ]),
            ),
          ]),
        ).appear(1),
        const SizedBox(height: 24),
        const SectionHeader('Ma progression').appear(2),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Overline('Minutes de révision · 7 jours'),
              const Spacer(),
              Text('${s.weekMinutes.fold(0, (a, b) => a + b)} min', style: T.num.copyWith(fontSize: 14)),
            ]),
            const SizedBox(height: 8),
            WeekBars(values: s.weekMinutes, labels: labels, height: 90),
          ]),
        ).appear(3),
        const SizedBox(height: 12),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Overline('Assistant · fiabilité'),
            const SizedBox(height: 12),
            Row(children: [
              _Stat('${s.asked}', 'questions'),
              _Stat('${s.answered}', 'réponses'),
              _Stat('${s.abstScope}', 'hors programme', color: C.amber),
              _Stat('${s.abstConf}', 'confiance faible', color: C.blue),
            ]),
            const SizedBox(height: 10),
            Text('Les abstentions évitent de te donner une réponse fausse avec assurance.', style: T.caption),
          ]),
        ).appear(4),
        const SizedBox(height: 24),
        const SectionHeader('Mon profil').appear(5),
        Group(children: [
          RowTile(leading: const IconTile(I.swap), title: 'Changer d\'examen ou de série', subtitle: 'Les modules du nouveau profil seront installés',
              onTap: () => push(context, const ProfileSetupScreen(editing: true))),
          RowTile(leading: const IconTile(I.target), title: 'Refaire le test de niveau', subtitle: 'Recalcule tes priorités',
              onTap: () => push(context, const LevelTestScreen(), anim: PageAnim.axisY, fullscreen: true)),
        ]).appear(6),
        const SizedBox(height: 24),
        const SectionHeader('Pack hors ligne').appear(7),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(fmtMo(sizes.total), style: T.h2),
              const SizedBox(width: 8),
              Text('utilisés', style: T.bodySm),
              const Spacer(),
              const Pill('Vérifié', icon: I.shieldOk, tone: Tone.green),
            ]),
            const SizedBox(height: 12),
            CoefStrip(entries: [MapEntry('a', sizes.base), MapEntry('b', sizes.modules), MapEntry('c', sizes.corpus)], total: sizes.total, height: 10),
            const SizedBox(height: 12),
            for (final (i, r) in [('Modèle de base (4 bits)', sizes.base), ('Modules ${p.short}', sizes.modules), ('Corpus et annales', sizes.corpus)].indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: coefRankColor(i), borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(r.$1, style: T.bodySm.copyWith(color: C.ink))),
                  Text(fmtMo(r.$2), style: T.num.copyWith(fontSize: 13)),
                ]),
              ),
          ]),
        ).appear(8),
        const SizedBox(height: 12),
        Group(children: [
          RowTile(leading: const IconTile(I.memoryCard), title: 'Importer depuis la carte mémoire', subtitle: 'Pack ou progression, sans connexion',
              onTap: () => _import(context, s)),
          RowTile(leading: const IconTile(I.export), title: 'Exporter ma progression', subtitle: 'Fichier à garder ou à transférer sur un autre téléphone',
              onTap: () => _export(context, s)),
          RowTile(
            leading: const IconTile(I.bell),
            title: 'Rappel de sauvegarde',
            subtitle: 'Tous les 30 jours, jamais bloquant',
            chevron: false,
            trailing: Switch.adaptive(value: s.backupReminder, activeTrackColor: C.violet, onChanged: s.setBackupReminder),
          ),
        ]).appear(9),
        const SizedBox(height: 24),
        const SectionHeader('Préférences').appear(10),
        Group(children: [
          RowTile(
            leading: const IconTile(I.tortoise),
            title: 'Réduire les animations',
            subtitle: 'Pour les téléphones d\'entrée de gamme',
            chevron: false,
            trailing: Switch.adaptive(value: s.reduceMotion, activeTrackColor: C.violet, onChanged: s.setReduceMotion),
          ),
          RowTile(
            leading: const IconTile(I.retry, fg: C.red),
            title: 'Réinitialiser la démonstration',
            titleStyle: T.title.copyWith(color: C.red),
            subtitle: 'Efface le profil et la progression de ce téléphone',
            onTap: () async {
              await s.reset();
              if (context.mounted) resetTo(context, const SplashScreen());
            },
          ),
        ]).appear(11),
        const SizedBox(height: 28),
        Center(child: Opacity(opacity: 0.9, child: Wordmark(width: 170))),
        const SizedBox(height: 8),
        Center(child: Text('Version pilote 1.0 · programmes MINESEC · données de démonstration', style: T.caption.copyWith(fontSize: 11))),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.v, this.k, {this.color = C.ink});
  final String v;
  final String k;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(v, style: T.h1.copyWith(color: color)),
          Text(k, style: T.caption.copyWith(fontSize: 11)),
        ]),
      );
}
