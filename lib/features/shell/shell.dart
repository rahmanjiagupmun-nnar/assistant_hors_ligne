import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/icons.dart';
import '../../core/theme/text.dart';
import '../assistant/assistant_screen.dart';
import '../home/home_screen.dart';
import '../more/annales_screen.dart';
import '../more/profile_screen.dart';
import '../study/subjects_screen.dart';

/// Navigation principale : 5 onglets, l'actif en violet avec glyphe plein.
class Shell extends StatefulWidget {
  const Shell({super.key, this.initial = 0});
  final int initial;

  static void goTab(BuildContext context, int i) => context.findAncestorStateOfType<_ShellState>()?.go(i);

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _i = widget.initial;
  final _seen = <int>{};

  void go(int i) {
    if (i == _i) return;
    Haptics.tap();
    setState(() => _i = i);
  }

  static const _items = [
    (I.home, I.homeFill, 'Accueil'),
    (I.subjects, I.subjectsFill, 'Matières'),
    (I.assistant, I.assistantFill, 'Assistant'),
    (I.annales, I.annalesFill, 'Annales'),
    (I.profile, I.profileFill, 'Profil'),
  ];

  Widget _page(int i) => switch (i) {
        0 => const HomeScreen(),
        1 => const SubjectsScreen(),
        2 => const AssistantScreen(),
        3 => const AnnalesScreen(),
        _ => const ProfileScreen(),
      };

  @override
  Widget build(BuildContext context) {
    _seen.add(_i);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: C.bg,
      body: Stack(children: [
        for (var i = 0; i < _items.length; i++)
          if (_seen.contains(i))
            Positioned.fill(
              child: IgnorePointer(
                ignoring: i != _i,
                child: AnimatedOpacity(
                  opacity: i == _i ? 1 : 0,
                  duration: Motion.d(220),
                  child: TickerMode(enabled: i == _i, child: _page(i)),
                ),
              ),
            ),
      ]),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(bottom: bottom, top: 6),
        decoration: const BoxDecoration(color: C.surface, border: Border(top: BorderSide(color: C.line))),
        child: Row(children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => go(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    AnimatedScale(
                      scale: i == _i ? 1.08 : 1,
                      duration: Motion.d(260),
                      curve: Curves.easeOutBack,
                      child: Icon(i == _i ? _items[i].$2 : _items[i].$1, size: 23, color: i == _i ? C.violet : C.ink3),
                    ),
                    const SizedBox(height: 4),
                    Text(_items[i].$3,
                        style: T.caption.copyWith(
                            fontSize: 11, color: i == _i ? C.violet : C.ink3, fontWeight: i == _i ? FontWeight.w800 : FontWeight.w600)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
