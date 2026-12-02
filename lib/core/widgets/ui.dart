import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion.dart';
import '../theme/colors.dart';
import '../theme/icons.dart';
import '../theme/text.dart';
import 'pressable.dart';

// ---------------------------------------------------------------------------
// Boutons : une seule action principale (pleine) par ecran.
// ---------------------------------------------------------------------------

enum BtnKind { primary, secondary, ghost, danger }

class Btn extends StatelessWidget {
  const Btn(this.label, {super.key, this.onTap, this.icon, this.kind = BtnKind.primary, this.expand = true, this.compact = false, this.trailingIcon});

  const Btn.secondary(this.label, {super.key, this.onTap, this.icon, this.expand = true, this.compact = false, this.trailingIcon})
      : kind = BtnKind.secondary;

  const Btn.ghost(this.label, {super.key, this.onTap, this.icon, this.expand = false, this.compact = true, this.trailingIcon})
      : kind = BtnKind.ghost;

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final IconData? trailingIcon;
  final BtnKind kind;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    Color bg, fg;
    BorderSide side = BorderSide.none;
    switch (kind) {
      case BtnKind.primary:
        bg = enabled ? C.violet : C.fill;
        fg = enabled ? Colors.white : C.ink3;
      case BtnKind.secondary:
        bg = C.surface;
        fg = enabled ? C.ink : C.ink3;
        side = const BorderSide(color: C.lineStrong);
      case BtnKind.ghost:
        bg = Colors.transparent;
        fg = enabled ? C.violet : C.ink3;
      case BtnKind.danger:
        bg = C.redSoft;
        fg = C.red;
    }
    final h = compact ? 42.0 : 54.0;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: compact ? 17 : 19, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(label,
              overflow: TextOverflow.ellipsis,
              style: T.button.copyWith(color: fg, fontSize: compact ? 14 : 15.5)),
        ),
        if (trailingIcon != null) ...[const SizedBox(width: 8), Icon(trailingIcon, size: compact ? 16 : 18, color: fg)],
      ],
    );
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: h,
        padding: EdgeInsets.symmetric(horizontal: kind == BtnKind.ghost ? 6 : 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(compact ? 12 : 15),
          border: side == BorderSide.none ? null : Border.fromBorderSide(side),
        ),
        child: content,
      ),
    );
  }
}

/// Bouton rond (barre du haut).
class RoundIconBtn extends StatelessWidget {
  const RoundIconBtn(this.icon, {super.key, this.onTap, this.size = 40, this.tint = C.ink, this.bg = C.surface, this.border = true});

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color tint;
  final Color bg;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: border ? Border.all(color: C.line) : null,
        ),
        child: Icon(icon, size: size * 0.48, color: tint),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Structure : titres de section, listes groupees, lignes.
// ---------------------------------------------------------------------------

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.subtitle});

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: T.h2),
                if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: T.caption)],
              ],
            ),
          ),
          if (action != null)
            Pressable(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 2),
                child: Text(action!, style: T.bodySm.copyWith(color: C.violet, fontWeight: FontWeight.w700)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Petit libelle en capitales (niveau le plus bas de la hierarchie).
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color = C.ink3});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: T.overline.copyWith(color: color));
}

/// Liste groupee : fond blanc, bord fin, separateurs en retrait.
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.inset = 68, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final double inset;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(Padding(padding: EdgeInsets.only(left: inset), child: const Divider(height: 1, thickness: 1, color: C.line)));
      }
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: items),
    );
  }
}

/// Carte simple (meme langage que les listes groupees).
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color = C.surface, this.borderColor = C.line, this.onTap});

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, scale: 0.985, child: box);
  }
}

class RowTile extends StatelessWidget {
  const RowTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.chevron = true,
    this.titleStyle,
    this.dense = false,
    this.below,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final TextStyle? titleStyle;
  final bool dense;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 11 : 14),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: titleStyle ?? T.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: T.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                if (below != null) ...[const SizedBox(height: 9), below!],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (chevron && onTap != null) ...[
            const SizedBox(width: 8),
            const Icon(I.chevronRight, size: 16, color: C.ink3),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Haptics.tap();
          onTap!();
        },
        splashFactory: InkRipple.splashFactory,
        highlightColor: C.fill.withValues(alpha: 0.6),
        splashColor: C.violetSoft.withValues(alpha: 0.5),
        child: row,
      ),
    );
  }
}

/// Glyphe dans une tuile neutre (jamais de couleur vive).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 40, this.bg = C.fill, this.fg = C.ink2, this.radius = 12});

  final IconData icon;
  final double size;
  final Color bg;
  final Color fg;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }
}

// ---------------------------------------------------------------------------
// Pastilles et etats
// ---------------------------------------------------------------------------

enum Tone { neutral, violet, green, amber, blue, onDark }

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.icon, this.tone = Tone.neutral, this.dot = false});

  final String text;
  final IconData? icon;
  final Tone tone;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      Tone.neutral => (C.fill, C.ink2),
      Tone.violet => (C.violetSoft, C.violet),
      Tone.green => (C.greenSoft, C.greenInk),
      Tone.amber => (C.amberSoft, C.amber),
      Tone.blue => (C.blueSoft, C.blue),
      Tone.onDark => (const Color(0x1FFFFFFF), Colors.white),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 5)],
          Text(text, style: T.caption.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Coefficient : badge sobre, chiffre en evidence.
class CoefBadge extends StatelessWidget {
  const CoefBadge(this.coef, {super.key, this.strong = false});
  final int coef;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: strong ? C.violet : C.surface,
        borderRadius: BorderRadius.circular(8),
        border: strong ? null : Border.all(color: C.lineStrong),
      ),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: 'coef. ', style: T.caption.copyWith(fontSize: 11, color: strong ? Colors.white70 : C.ink3)),
          TextSpan(text: '$coef', style: T.num.copyWith(fontSize: 12.5, color: strong ? Colors.white : C.ink)),
        ]),
      ),
    );
  }
}

String levelLabel(num v) {
  if (v >= 75) return 'Maîtrisé';
  if (v >= 50) return 'En progrès';
  return 'À renforcer';
}

Tone levelTone(num v) {
  if (v >= 75) return Tone.green;
  if (v >= 50) return Tone.violet;
  return Tone.amber;
}

// ---------------------------------------------------------------------------
// Donnees chiffrees animees
// ---------------------------------------------------------------------------

/// Barre de maitrise qui se remplit a l'affichage.
class MasteryBar extends StatelessWidget {
  const MasteryBar(this.value, {super.key, this.height = 6, this.color, this.track = C.fill, this.delay = 0});

  final double value; // 0..100
  final double height;
  final Color? color;
  final Color track;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final c = color ?? C.level(value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 100) / 100),
      duration: Motion.d(900 + delay),
      curve: Interval(delay / (900 + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, v, _) {
        return Container(
          height: height,
          decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(height)),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v.clamp(0.0, 1.0),
            child: Container(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(height))),
          ),
        );
      },
    );
  }
}

/// Anneau de progression anime.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 7,
    this.color = C.green,
    this.track = C.fill,
    this.child,
  });

  final double value; // 0..100
  final double size;
  final double stroke;
  final Color color;
  final Color track;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 100) / 100),
      duration: Motion.d(1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v, stroke, color, track),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.shortestSide - stroke) / 2;
    final c = size.center(Offset.zero);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(c, r, base);
    if (v <= 0) return;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * v, false, p);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.v != v || old.color != color;
}

/// Nombre qui defile jusqu'a sa valeur.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, required this.style, this.decimals = 0, this.suffix = '', this.duration = 1000});

  final double value;
  final TextStyle style;
  final int decimals;
  final String suffix;
  final int duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: Motion.d(duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('${fmtNum(v, decimals)}$suffix', style: style),
    );
  }
}

/// Format francais : virgule decimale.
String fmtNum(num v, [int decimals = 0]) => v.toStringAsFixed(decimals).replaceAll('.', ',');

// ---------------------------------------------------------------------------
// Controle segmente (pouce qui glisse)
// ---------------------------------------------------------------------------

class Segmented extends StatelessWidget {
  const Segmented({super.key, required this.options, required this.index, required this.onChanged, this.height = 40});

  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: C.fill, borderRadius: BorderRadius.circular(12)),
      child: LayoutBuilder(builder: (context, cons) {
        final w = cons.maxWidth / options.length;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: Motion.d(280),
              curve: Curves.easeOutCubic,
              left: w * index,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  color: C.surface,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < options.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (i != index) {
                          Haptics.tap();
                          onChanged(i);
                        }
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: Motion.d(200),
                          style: T.bodySm.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: i == index ? C.ink : C.ink3,
                          ),
                          child: Text(options[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

/// Puces de filtre (horizontales).
class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.options, required this.index, required this.onChanged});

  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i == options.length - 1 ? 0 : 8),
              child: Pressable(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: Motion.d(220),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: i == index ? C.ink : C.surface,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: i == index ? C.ink : C.lineStrong),
                  ),
                  child: Text(
                    options[i],
                    style: T.bodySm.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: i == index ? Colors.white : C.ink2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Indicateur de confiance (EF4) : trois segments, jamais une probabilite brute.
// ---------------------------------------------------------------------------

enum Confidence { none, low, medium, high }

String confidenceLabel(Confidence c) => switch (c) {
      Confidence.high => 'Confiance élevée',
      Confidence.medium => 'Confiance moyenne',
      Confidence.low => 'Confiance insuffisante',
      Confidence.none => 'Confiance non évaluée',
    };

Color confidenceColor(Confidence c) => switch (c) {
      Confidence.high => C.green,
      Confidence.medium => C.violetMid,
      Confidence.low => C.blue,
      Confidence.none => C.ink3,
    };

class ConfidenceMeter extends StatelessWidget {
  const ConfidenceMeter(this.level, {super.key, this.width = 54});
  final Confidence level;
  final double width;

  @override
  Widget build(BuildContext context) {
    final n = switch (level) {
      Confidence.high => 3,
      Confidence.medium => 2,
      Confidence.low => 1,
      Confidence.none => 0,
    };
    final color = confidenceColor(level);
    return SizedBox(
      width: width,
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: i < n ? 1 : 0),
                duration: Motion.d(300 + i * 160),
                curve: Curves.easeOut,
                builder: (context, v, _) => Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: Color.lerp(C.line, color, v),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            if (i < 2) const SizedBox(width: 3),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feuilles, toasts, barres d'ecran
// ---------------------------------------------------------------------------

Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: C.surface,
    barrierColor: const Color(0x8017141F),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 38, height: 4, decoration: BoxDecoration(color: C.lineStrong, borderRadius: BorderRadius.circular(2))),
            Flexible(child: builder(context)),
          ],
        ),
      ),
    ),
  );
}

/// Message bref en haut de l'ecran.
void showToast(BuildContext context, String message, {IconData icon = I.checkCircle, Color iconColor = C.greenBright}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _Toast(message: message, icon: icon, iconColor: iconColor, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.message, required this.icon, required this.iconColor, required this.onDone});
  final String message;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await _c.forward();
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    if (!mounted) return;
    await _c.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 10;
    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_c.value);
          return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, -16 * (1 - t)), child: child));
        },
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: C.ink,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8))],
            ),
            child: Row(
              children: [
                Icon(widget.icon, color: widget.iconColor, size: 19),
                const SizedBox(width: 10),
                Expanded(child: Text(widget.message, style: T.bodySm.copyWith(color: Colors.white, fontWeight: FontWeight.w600))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Barre du haut des ecrans secondaires : retour, titre, actions.
class TopBar extends StatelessWidget {
  const TopBar({super.key, this.title, this.subtitle, this.actions = const [], this.onBack, this.showBack = true});

  final String? title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
      child: Row(
        children: [
          if (showBack)
            RoundIconBtn(I.back, onTap: onBack ?? () => Navigator.of(context).maybePop(), border: false, bg: Colors.transparent),
          if (showBack) const SizedBox(width: 4) else const SizedBox(width: 8),
          Expanded(
            child: title == null
                ? const SizedBox()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title!, style: T.title.copyWith(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (subtitle != null) Text(subtitle!, style: T.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Indique en permanence que tout fonctionne sans connexion (EF6).
class OfflinePill extends StatelessWidget {
  const OfflinePill({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final fg = onDark ? Colors.white : C.greenInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onDark ? const Color(0x1FFFFFFF) : C.greenSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(I.offline, size: 13, color: fg),
          const SizedBox(width: 5),
          Text('Hors ligne', style: T.caption.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

/// Avatar : initiales sur teinte unique (pas d'avatars multicolores).
class Initials extends StatelessWidget {
  const Initials(this.name, {super.key, this.size = 40});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = name.trim();
    final s = t.isEmpty ? '?' : t.substring(0, math.min(2, t.length)).toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: C.violetSoft, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(s, style: T.title.copyWith(color: C.violet, fontSize: size * 0.36, fontWeight: FontWeight.w800)),
    );
  }
}

/// Selection : contour + coche (jamais confondu avec une action principale).
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({super.key, required this.title, this.subtitle, required this.selected, required this.onTap, this.leading, this.trailing});

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: AnimatedContainer(
        duration: Motion.d(220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? C.violetWash : C.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? C.violet : C.line, width: selected ? 1.6 : 1),
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.title),
                  if (subtitle != null) ...[const SizedBox(height: 2), Text(subtitle!, style: T.caption)],
                ],
              ),
            ),
            if (trailing != null) ...[trailing!, const SizedBox(width: 10)],
            _Check(selected),
          ],
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.on);
  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.d(200),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: on ? C.violet : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: on ? C.violet : C.lineStrong, width: 1.6),
      ),
      child: AnimatedScale(
        scale: on ? 1 : 0,
        duration: Motion.d(220),
        curve: Curves.easeOutBack,
        child: const Icon(I.check, size: 13, color: Colors.white),
      ),
    );
  }
}

/// Bloc d'information (cours : definition, methode, piege).
class NoteBlock extends StatelessWidget {
  const NoteBlock({super.key, required this.child, this.tone = Tone.violet, this.title, this.icon});

  final Widget child;
  final Tone tone;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, edge) = switch (tone) {
      Tone.green => (C.greenSoft, C.greenInk, C.green),
      Tone.amber => (C.amberSoft, C.amber, C.amberLine),
      Tone.blue => (C.blueSoft, C.blue, C.blueLine),
      _ => (C.violetWash, C.violet, C.violetLight),
    };
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: edge, borderRadius: BorderRadius.circular(2))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 13, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      Row(children: [
                        if (icon != null) ...[Icon(icon, size: 15, color: fg), const SizedBox(width: 6)],
                        Text(title!, style: T.caption.copyWith(color: fg, fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 6),
                    ],
                    child,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Defilement standard (rebond iOS).
const scrollPhysics = BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
