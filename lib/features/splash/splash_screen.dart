import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text.dart';
import '../../core/widgets/logo.dart';
import '../../core/widgets/ruled_paper.dart';
import '../../data/state.dart';
import '../onboarding/onboarding_screen.dart';
import '../setup/level_test_screen.dart';
import '../setup/pack_screen.dart';
import '../setup/profile_setup_screen.dart';
import '../shell/shell.dart';

/// Ouverture : la reglure du cahier se trace, la tuile du logo apparait,
/// la toque tombe et se pose (Lottie), puis le nom s'ecrit de gauche a droite.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _paper = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final AnimationController _logo = AnimationController(vsync: this);
  late final AnimationController _word = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    if (Motion.reduced) {
      _paper.value = 1;
      _word.value = 1;
    } else {
      _paper.forward();
    }
    await Future<void>.delayed(const Duration(milliseconds: 2900));
    if (!mounted) return;
    _go();
  }

  void _go() {
    if (_leaving) return;
    _leaving = true;
    final s = AppScope.read(context);
    final Widget next;
    if (!s.onboarded) {
      next = const OnboardingScreen();
    } else if (!s.hasProfile) {
      next = const ProfileSetupScreen();
    } else if (!s.packReady) {
      next = const PackScreen();
    } else if (!s.levelDone) {
      next = const LevelTestScreen();
    } else {
      next = const Shell();
    }
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: Duration(milliseconds: Motion.reduced ? 150 : 700),
      pageBuilder: (context, a, b) => next,
      transitionsBuilder: (context, anim, sec, child) {
        final t = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: t,
          child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(t), child: child),
        );
      },
    ));
  }

  @override
  void dispose() {
    _paper.dispose();
    _logo.dispose();
    _word.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoSize = (size.width * 0.62).clamp(200.0, 280.0);
    return Scaffold(
      backgroundColor: C.surface,
      body: GestureDetector(
        onTap: _go,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _paper,
                builder: (context, _) => RuledPaper.light(unit: 30, progress: _paper.value),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: logoSize,
                    height: logoSize,
                    child: Motion.reduced
                        ? Center(child: LogoMark(size: logoSize * 0.85))
                        : Lottie.asset(
                            'assets/lottie/splash_logo.json',
                            controller: _logo,
                            frameRate: FrameRate.max,
                            onLoaded: (comp) {
                              _logo.duration = comp.duration;
                              Future<void>.delayed(const Duration(milliseconds: 260), () {
                                if (!mounted) return;
                                _logo.forward().whenComplete(() {
                                  if (mounted) _word.forward();
                                });
                              });
                            },
                          ),
                  ),
                  const SizedBox(height: 6),
                  // le nom s'ecrit de gauche a droite
                  AnimatedBuilder(
                    animation: _word,
                    builder: (context, child) {
                      final t = Curves.easeInOutCubic.transform(_word.value);
                      return Opacity(
                        opacity: (t * 3).clamp(0.0, 1.0),
                        child: ClipRect(
                          child: Align(alignment: Alignment.centerLeft, widthFactor: t.clamp(0.001, 1.0), child: child),
                        ),
                      );
                    },
                    child: Wordmark(width: (size.width * 0.74).clamp(240.0, 320.0)),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + 28,
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _word, curve: const Interval(0.6, 1)),
                child: Text(
                  'Programmes officiels du MINESEC · 100 % hors ligne',
                  textAlign: TextAlign.center,
                  style: T.caption.copyWith(color: C.ink3, letterSpacing: 0.1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
