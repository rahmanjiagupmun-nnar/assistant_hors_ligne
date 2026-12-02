import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Etat global des animations (reglage « Reduire les animations »).
abstract final class Motion {
  static bool reduced = false;

  static Duration d(int ms) => reduced ? Duration.zero : Duration(milliseconds: ms);

  /// Courbe principale : depart franc, arrivee douce.
  static const curve = Curves.easeOutCubic;
}

/// Retours haptiques, discrets et reserves aux moments qui comptent.
abstract final class Haptics {
  static void tap() => HapticFeedback.selectionClick();
  static void light() => HapticFeedback.lightImpact();
  static void success() => HapticFeedback.mediumImpact();
  static void error() => HapticFeedback.heavyImpact();
}

enum PageAnim { axisX, axisY, fade, scale }

/// Transition de page (paquet `animations`).
Route<T> pageRoute<T>(Widget page, {PageAnim anim = PageAnim.axisX, bool fullscreen = false}) {
  return PageRouteBuilder<T>(
    fullscreenDialog: fullscreen,
    transitionDuration: Duration(milliseconds: Motion.reduced ? 150 : 440),
    reverseTransitionDuration: Duration(milliseconds: Motion.reduced ? 120 : 360),
    pageBuilder: (context, a, b) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      if (Motion.reduced) return FadeTransition(opacity: animation, child: child);
      switch (anim) {
        case PageAnim.axisX:
          return SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondary,
            transitionType: SharedAxisTransitionType.horizontal,
            fillColor: Colors.transparent,
            child: child,
          );
        case PageAnim.axisY:
          return SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondary,
            transitionType: SharedAxisTransitionType.vertical,
            fillColor: Colors.transparent,
            child: child,
          );
        case PageAnim.fade:
          return FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondary,
            fillColor: Colors.transparent,
            child: child,
          );
        case PageAnim.scale:
          return SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondary,
            transitionType: SharedAxisTransitionType.scaled,
            fillColor: Colors.transparent,
            child: child,
          );
      }
    },
  );
}

Future<T?> push<T>(BuildContext context, Widget page, {PageAnim anim = PageAnim.axisX, bool fullscreen = false}) {
  return Navigator.of(context).push<T>(pageRoute<T>(page, anim: anim, fullscreen: fullscreen));
}

Future<T?> replaceWith<T>(BuildContext context, Widget page, {PageAnim anim = PageAnim.axisX}) {
  return Navigator.of(context).pushReplacement<T, void>(pageRoute<T>(page, anim: anim));
}

Future<T?> resetTo<T>(BuildContext context, Widget page, {PageAnim anim = PageAnim.fade}) {
  return Navigator.of(context).pushAndRemoveUntil<T>(pageRoute<T>(page, anim: anim), (_) => false);
}

/// Apparition en cascade des blocs d'un ecran : fondu et legere montee.
extension AppearX on Widget {
  Widget appear(int index, {double dy = 12}) {
    if (Motion.reduced) return this;
    return animate(delay: Duration(milliseconds: 50 + 55 * index))
        .fadeIn(duration: 380.ms, curve: Curves.easeOut)
        .moveY(begin: dy, end: 0, duration: 460.ms, curve: Motion.curve);
  }
}
