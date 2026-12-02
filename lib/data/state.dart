import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/motion.dart';
import 'curriculum.dart';

/// Etat local de l'app (EF10) : profil sans nom ni e-mail, progression par
/// chapitre, historique, reglages. Tout reste sur le telephone.

class Activity {
  Activity(this.kind, this.title, this.detail, this.at);
  final String kind; // quiz, test, exercise, ask, abstain, pack, export
  final String title;
  final String detail;
  final DateTime at;

  Map<String, dynamic> toJson() => {'k': kind, 't': title, 'd': detail, 'a': at.millisecondsSinceEpoch};
  static Activity fromJson(Map<String, dynamic> j) =>
      Activity(j['k'] as String, j['t'] as String, j['d'] as String, DateTime.fromMillisecondsSinceEpoch(j['a'] as int));
}

class SubjectState {
  SubjectState(this.id, this.def, this.coef, this.name, this.chapters, this.levels);
  final String id;
  final SubjectDef def;
  final int coef;
  final String name;
  final List<String> chapters;
  final List<int> levels;

  double get level => levels.isEmpty ? 0 : levels.reduce((a, b) => a + b) / levels.length;
  int get mastered => levels.where((l) => l >= 75).length;
}

class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;
  static const _key = 'mboaprepa_state_v1';

  bool onboarded = false;
  String pseudo = '';
  String? profileKey;
  String? lv2;
  bool packReady = false;
  bool levelDone = false;
  DateTime createdAt = DateTime.now();

  final Map<String, int> _levels = {};
  final Map<String, int> quizScores = {};
  final Set<String> solved = {};
  List<Activity> activity = [];

  int asked = 0, answered = 0, abstScope = 0, abstConf = 0;
  int extraMinutes = 0;
  bool reduceMotion = false;
  bool backupReminder = true;

  // --- persistance ---------------------------------------------------------

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      onboarded = j['onboarded'] as bool? ?? false;
      pseudo = j['pseudo'] as String? ?? '';
      profileKey = j['profile'] as String?;
      lv2 = j['lv2'] as String?;
      packReady = j['pack'] as bool? ?? false;
      levelDone = j['levelDone'] as bool? ?? false;
      createdAt = DateTime.fromMillisecondsSinceEpoch(j['created'] as int? ?? DateTime.now().millisecondsSinceEpoch);
      (j['levels'] as Map<String, dynamic>? ?? {}).forEach((k, v) => _levels[k] = v as int);
      (j['quiz'] as Map<String, dynamic>? ?? {}).forEach((k, v) => quizScores[k] = v as int);
      solved.addAll(((j['solved'] as List?) ?? []).cast<String>());
      activity = ((j['activity'] as List?) ?? []).map((e) => Activity.fromJson(e as Map<String, dynamic>)).toList();
      asked = j['asked'] as int? ?? 0;
      answered = j['answered'] as int? ?? 0;
      abstScope = j['abstScope'] as int? ?? 0;
      abstConf = j['abstConf'] as int? ?? 0;
      extraMinutes = j['minutes'] as int? ?? 0;
      reduceMotion = j['reduceMotion'] as bool? ?? false;
      backupReminder = j['backup'] as bool? ?? true;
      Motion.reduced = reduceMotion;
    } catch (_) {
      // etat illisible : on repart de zero
    }
  }

  Map<String, dynamic> toJson() => {
        'onboarded': onboarded,
        'pseudo': pseudo,
        'profile': profileKey,
        'lv2': lv2,
        'pack': packReady,
        'levelDone': levelDone,
        'created': createdAt.millisecondsSinceEpoch,
        'levels': _levels,
        'quiz': quizScores,
        'solved': solved.toList(),
        'activity': activity.take(40).map((a) => a.toJson()).toList(),
        'asked': asked,
        'answered': answered,
        'abstScope': abstScope,
        'abstConf': abstConf,
        'minutes': extraMinutes,
        'reduceMotion': reduceMotion,
        'backup': backupReminder,
      };

  void _save() {
    _prefs.setString(_key, jsonEncode(toJson()));
    notifyListeners();
  }

  Future<void> reset() async {
    await _prefs.remove(_key);
    onboarded = false;
    pseudo = '';
    profileKey = null;
    lv2 = null;
    packReady = false;
    levelDone = false;
    _levels.clear();
    quizScores.clear();
    solved.clear();
    activity = [];
    asked = answered = abstScope = abstConf = extraMinutes = 0;
    notifyListeners();
  }

  // --- profil ---------------------------------------------------------------

  bool get hasProfile => profileKey != null;
  ProfileDef get profile => profiles[profileKey ?? 'TC']!;

  void finishOnboarding() {
    onboarded = true;
    _save();
  }

  void setProfile({required String pseudo, required String key, String? lv2}) {
    final changed = profileKey != null && profileKey != key;
    this.pseudo = pseudo.trim().isEmpty ? 'Élève' : pseudo.trim();
    profileKey = key;
    this.lv2 = profiles[key]!.hasLv2 ? (lv2 ?? 'Allemand') : null;
    if (changed) {
      packReady = false;
      levelDone = false;
    }
    if (activity.isEmpty) createdAt = DateTime.now();
    _save();
  }

  void setPackReady() {
    packReady = true;
    log('pack', 'Pack ${profile.short} installé', 'Intégrité vérifiée · 1,12 Go');
    _save();
  }

  void setReduceMotion(bool v) {
    reduceMotion = v;
    Motion.reduced = v;
    _save();
  }

  void setBackupReminder(bool v) {
    backupReminder = v;
    _save();
  }

  // --- progression -----------------------------------------------------------

  String _ck(String subject, int idx) => '$profileKey|$subject|$idx';

  int _baseline(String subject, int idx) {
    final def = subjectDefs[subject]!;
    final h = stableHash('${profileKey}_${subject}_$idx');
    if (def.practical) return 70 + h % 16;
    // tendance par matiere + variation par chapitre (donnees de demonstration)
    final subjBias = stableHash('$profileKey$subject') % 30;
    return (34 + subjBias + h % 26 - idx * 2).clamp(22, 88);
  }

  int chapterLevel(String subject, int idx) => _levels[_ck(subject, idx)] ?? _baseline(subject, idx);

  int? quizScore(String subject, int idx) => quizScores[_ck(subject, idx)];

  bool isSolved(String subject, int idx) => solved.contains(_ck(subject, idx));

  List<SubjectState> get subjects {
    final p = profile;
    final list = <SubjectState>[];
    p.coefs.forEach((id, coef) {
      final ch = chaptersFor(id, p, lv2: lv2);
      list.add(SubjectState(id, subjectDefs[id]!, coef, subjectName(id, lv2: lv2), ch,
          [for (var i = 0; i < ch.length; i++) chapterLevel(id, i)]));
    });
    list.sort((a, b) => b.coef != a.coef ? b.coef.compareTo(a.coef) : a.name.compareTo(b.name));
    return list;
  }

  SubjectState subject(String id) => subjects.firstWhere((s) => s.id == id);

  /// Indice de preparation pondere par les coefficients (0..100).
  double get index {
    var sum = 0.0, w = 0;
    for (final s in subjects) {
      sum += s.level * s.coef;
      w += s.coef;
    }
    return w == 0 ? 0 : sum / w;
  }

  /// Moyenne estimee sur 20.
  double get estimatedMark => index / 5;

  int get totalChapters => subjects.fold(0, (a, s) => a + s.chapters.length);
  int get masteredChapters => subjects.fold(0, (a, s) => a + s.mastered);

  /// Priorite du jour : le chapitre qui rapporte le plus de points
  /// (coefficient × marge de progression).
  (SubjectState, int) get priority {
    SubjectState? bs;
    var bi = 0;
    var best = -1.0;
    for (final s in subjects.where((s) => !s.def.practical)) {
      for (var i = 0; i < s.chapters.length; i++) {
        final lv = s.levels[i];
        if (lv >= 75) continue;
        final gain = s.coef * (100 - lv) / (1 + i * 0.08);
        if (gain > best) {
          best = gain;
          bs = s;
          bi = i;
        }
      }
    }
    bs ??= subjects.first;
    return (bs, bi);
  }

  /// Resultat du test de niveau : ajuste toutes les notions d'une matiere.
  void applyLevelTest(Map<String, (int, int)> perSubject) {
    perSubject.forEach((subject, r) {
      final (good, total) = r;
      final ratio = total == 0 ? 0.5 : good / total;
      final shift = ((ratio - 0.5) * 24).round();
      final n = chaptersFor(subject, profile, lv2: lv2).length;
      for (var i = 0; i < n; i++) {
        _levels[_ck(subject, i)] = (chapterLevel(subject, i) + shift).clamp(15, 95);
      }
    });
    levelDone = true;
    final good = perSubject.values.fold(0, (a, r) => a + r.$1);
    final total = perSubject.values.fold(0, (a, r) => a + r.$2);
    log('test', 'Test de niveau terminé', '$good bonnes réponses sur $total');
    extraMinutes += 8;
    _save();
  }

  /// Quiz d'un chapitre (EF14) : renvoie (ancien, nouveau) niveau.
  (int, int) applyQuiz(String subject, int idx, int score, int total) {
    final old = chapterLevel(subject, idx);
    final target = (score / total * 100).round();
    final nv = (old * 0.35 + target * 0.65).round().clamp(5, 100);
    _levels[_ck(subject, idx)] = nv;
    quizScores[_ck(subject, idx)] = score;
    final s = subjectDefs[subject]!;
    log('quiz', 'Quiz · ${chaptersFor(subject, profile, lv2: lv2)[idx]}', '$score/$total · ${s.name}');
    extraMinutes += 4;
    _save();
    return (old, nv);
  }

  void markSolved(String subject, int idx, String title) {
    final k = _ck(subject, idx);
    if (solved.contains(k)) return;
    solved.add(k);
    _levels[k] = (chapterLevel(subject, idx) + 4).clamp(0, 100);
    log('exercise', 'Exercice résolu', title);
    extraMinutes += 12;
    _save();
  }

  void recordAsk(String verdict, String question) {
    asked++;
    if (verdict == 'answer') answered++;
    if (verdict == 'scope') abstScope++;
    if (verdict == 'low') abstConf++;
    final title = switch (verdict) {
      'scope' => 'Abstention · hors programme',
      'low' => 'Abstention · confiance insuffisante',
      _ => 'Question à l\'assistant',
    };
    log(verdict == 'answer' ? 'ask' : 'abstain', title, question);
    extraMinutes += 2;
    _save();
  }

  void log(String kind, String title, String detail) {
    activity.insert(0, Activity(kind, title, detail, DateTime.now()));
    if (activity.length > 40) activity = activity.take(40).toList();
  }

  void logAndSave(String kind, String title, String detail) {
    log(kind, title, detail);
    _save();
  }

  /// Minutes de revision des 7 derniers jours (demonstration + activite reelle).
  List<int> get weekMinutes {
    final base = [34, 52, 18, 61, 45, 27, 0];
    final h = stableHash(profileKey ?? '');
    final out = [for (var i = 0; i < 7; i++) (base[i] + (h >> i) % 15)];
    out[6] = (out[6] + extraMinutes).clamp(0, 180);
    return out;
  }

  int get streak => 5 + (activity.isNotEmpty ? 1 : 0);
}

/// Acces a l'etat depuis l'arbre de widgets.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
