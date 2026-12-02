import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/logo.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/ruled_paper.dart';
import '../../core/widgets/ui.dart';
import '../../data/state.dart';
import '../setup/profile_setup_screen.dart';

class _Page {
  const _Page(this.lottie, this.kicker, this.title, this.body);
  final String lottie;
  final String kicker;
  final String title;
  final String body;
}

const _pages = [
  _Page(
    'assets/lottie/onb_offline.json',
    'Hors ligne',
    'Tes révisions,\nsans connexion.',
    'Une fois le pack de ton profil installé, tout fonctionne sur ton téléphone : cours, annales, quiz et assistant. Pas de forfait, pas de date d\'expiration.',
  ),
  _Page(
    'assets/lottie/onb_coef.json',
    'Programme officiel',
    'Ton programme,\ntes coefficients.',
    'MboaPrépa suit les arrêtés du MINESEC. Tes priorités sont classées selon le poids réel de chaque matière à l\'examen.',
  ),
  _Page(
    'assets/lottie/onb_confidence.json',
    'Assistant fiable',
    'Un assistant qui sait\ndire « je ne sais pas ».',
    'Chaque réponse affiche un indicateur de confiance. Hors programme ou trop incertain, l\'assistant s\'abstient et te renvoie au cours.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _i = 0;

  void _next() {
    if (_i < _pages.length - 1) {
      _pc.nextPage(duration: Motion.d(460), curve: Curves.easeOutCubic);
    } else {
      _finish();
    }
  }

  void _finish() {
    AppScope.read(context).finishOnboarding();
    replaceWith(context, const ProfileSetupScreen());
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _pages.length - 1;
    return Scaffold(
      backgroundColor: C.surface,
      body: SafeArea(
        child: Column(
          children: [
            // en-tete : logo + passer
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
              child: Row(
                children: [
                  const LogoMark(size: 34),
                  const SizedBox(width: 10),
                  Text('MboaPrépa', style: T.title.copyWith(color: C.indigo, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 4),
                  const IaBadge(height: 17),
                  const Spacer(),
                  AnimatedOpacity(
                    opacity: last ? 0 : 1,
                    duration: Motion.d(200),
                    child: Pressable(
                      onTap: last ? null : _finish,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: Text('Passer', style: T.bodySm.copyWith(fontWeight: FontWeight.w700, color: C.ink2)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: _pages.length,
                onPageChanged: (i) {
                  Haptics.tap();
                  setState(() => _i = i);
                },
                itemBuilder: (context, i) => _PageView(page: _pages[i], active: i == _i),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  _Dots(count: _pages.length, index: _i),
                  const SizedBox(height: 22),
                  Btn(last ? 'Commencer' : 'Continuer', onTap: _next, trailingIcon: last ? null : I.arrowRight),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageView extends StatelessWidget {
  const _PageView({required this.page, required this.active});
  final _Page page;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: h * 0.025),
          // illustration sur une feuille de cahier
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Container(
                color: C.violetWash,
                child: Stack(
                  children: [
                    const Positioned.fill(child: RuledPaper.light(unit: 26)),
                    Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.92,
                        child: AspectRatio(
                          aspectRatio: 320 / 240,
                          child: Lottie.asset(page.lottie, animate: active || Motion.reduced, frameRate: FrameRate.max),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: h * 0.035),
          Overline(page.kicker, color: C.green),
          const SizedBox(height: 10),
          Text(page.title, style: T.display),
          const SizedBox(height: 12),
          Text(page.body, style: T.body.copyWith(color: C.ink2)),
          SizedBox(height: h * 0.03),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: Motion.d(300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(color: i == index ? C.violet : C.lineStrong, borderRadius: BorderRadius.circular(4)),
          ),
      ],
    );
  }
}
