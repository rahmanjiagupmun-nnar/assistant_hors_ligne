import '../core/widgets/ui.dart' show Confidence;
import 'content.dart';
import 'curriculum.dart';

/// Moteur simule de l'assistant (document 3.4.7) :
/// 1. verification du perimetre du profil (abstention « hors programme ») ;
/// 2. recherche d'un passage de reference dans le corpus local ;
/// 3. score de confiance compare a un seuil (abstention « confiance insuffisante »).
/// L'indicateur affiche est traduit en trois niveaux, jamais en probabilite brute.

enum Verdict { answer, outOfScope, lowConfidence }

class AssistantReply {
  const AssistantReply({
    required this.verdict,
    required this.lines,
    this.confidence = Confidence.none,
    this.score = 0,
    this.sources = const [],
    this.excerpt,
    this.chapterHint,
    this.reason,
  });

  final Verdict verdict;
  final List<String> lines;
  final Confidence confidence;
  final int score; // 0..100 (affiche seulement dans le detail)
  final List<String> sources;
  final String? excerpt;
  final String? chapterHint;
  final String? reason;
}

class _Entry {
  const _Entry(this.keys, this.subject, this.lines, {this.levels = const {'bepc', '1re', 'tle'}, this.series, this.chapter, this.confidence = Confidence.high});
  final List<String> keys;
  final String subject;
  final List<String> lines;
  final Set<String> levels;
  final Set<String>? series;
  final String? chapter;
  final Confidence confidence;
}

const _kb = <_Entry>[
  _Entry(['limite d\'une suite', 'suite converge', 'convergence'], 'maths', [
    'Une suite (uₙ) converge vers ℓ si ses termes se rapprochent autant qu\'on veut de ℓ quand n devient grand.',
    'Exemple : uₙ = 1/n tend vers 0. Une suite géométrique de raison q avec −1 < q < 1 tend aussi vers 0.',
    'Méthode : utiliser les limites de référence, les opérations sur les limites, ou le théorème des gendarmes.',
  ], levels: {'1re', 'tle'}, chapter: 'Suites numériques'),
  _Entry(['forme indéterminée', 'indeterminee', 'lever'], 'maths', [
    'Les formes indéterminées sont ∞ − ∞, 0 × ∞, ∞/∞ et 0/0 : on ne peut pas conclure directement.',
    'Pour les lever : factoriser par le terme dominant, simplifier une fraction, ou multiplier par l\'expression conjuguée en présence de racines.',
    'Exemple : (x² − 1)/(x − 1) = x + 1 pour x ≠ 1, donc la limite en 1 vaut 2.',
  ], levels: {'1re', 'tle'}, chapter: 'Limites et continuité'),
  _Entry(['limite', 'asymptote', 'continuité', 'continue'], 'maths', [
    'f admet pour limite ℓ en a si f(x) se rapproche de ℓ quand x se rapproche de a ; f est continue en a si cette limite vaut f(a).',
    'En ±∞, un polynôme se comporte comme son terme de plus haut degré ; une fraction rationnelle comme le quotient de ses termes dominants.',
    'Une limite finie en ±∞ donne une asymptote horizontale ; une limite infinie en a donne une asymptote verticale x = a.',
  ], levels: {'1re', 'tle'}, chapter: 'Limites et continuité'),
  _Entry(['suite arithmétique', 'suite géométrique', 'raison', 'récurrence', 'suite'], 'maths', [
    'Arithmétique : on ajoute la raison r, uₙ = u₀ + n·r. Géométrique : on multiplie par q, uₙ = u₀ × qⁿ.',
    'Pour reconnaître la suite, calcule uₙ₊₁ − uₙ (constante ?) ou uₙ₊₁ / uₙ (constant ?).',
    'Une récurrence se rédige en trois temps : initialisation, hérédité, conclusion.',
  ], levels: {'1re', 'tle'}, chapter: 'Suites numériques'),
  _Entry(['dérivée', 'dériver', 'dérivation', 'tangente'], 'maths', [
    'Dérivées usuelles : (xⁿ)\' = n·xⁿ⁻¹, (1/x)\' = −1/x², (√x)\' = 1/(2√x).',
    'Règles : (u + v)\' = u\' + v\', (uv)\' = u\'v + uv\', (u/v)\' = (u\'v − uv\')/v².',
    'Le signe de f\' donne le sens de variation de f ; la tangente en a a pour équation y = f\'(a)(x − a) + f(a).',
  ], levels: {'1re', 'tle'}, chapter: 'Dérivabilité et étude de fonctions'),
  _Entry(['logarithme', 'ln', 'exponentielle', 'eˣ'], 'maths', [
    'ln est définie sur ]0 ; +∞[, avec ln(ab) = ln a + ln b et (ln x)\' = 1/x.',
    'L\'exponentielle est sa réciproque : eˣ = y ⇔ x = ln y, et (eˣ)\' = eˣ.',
    'Pense toujours au domaine : l\'argument d\'un logarithme doit être strictement positif.',
  ], levels: {'tle'}, chapter: 'Logarithme et exponentielle'),
  _Entry(['complexe', 'module', 'argument', 'forme trigonométrique'], 'maths', [
    'Un nombre complexe s\'écrit z = a + ib avec i² = −1. Son module vaut |z| = √(a² + b²).',
    'Forme trigonométrique : z = r(cos θ + i sin θ), où r est le module et θ un argument.',
    'Exemple : |3 + 4i| = √(9 + 16) = 5.',
  ], levels: {'tle'}, series: {'C', 'D', 'TI'}, chapter: 'Nombres complexes'),
  _Entry(['intégrale', 'primitive', 'intégration'], 'maths', [
    'Une primitive F de f vérifie F\' = f. L\'intégrale de a à b de f vaut F(b) − F(a).',
    'Exemple : une primitive de 2x est x², donc l\'intégrale de 0 à 3 de 2x dx vaut 9.',
    'Pour une fonction positive, l\'intégrale représente une aire sous la courbe.',
  ], levels: {'tle'}, series: {'C', 'D', 'TI'}, chapter: 'Calcul intégral'),
  _Entry(['probabilité', 'probabilite', 'dénombrement', 'combinaison'], 'maths', [
    'Sur un univers équiprobable : P(A) = nombre de cas favorables / nombre de cas possibles.',
    'P(A ∪ B) = P(A) + P(B) − P(A ∩ B) ; P(Ā) = 1 − P(A).',
    'Le nombre de façons de choisir p objets parmi n, sans ordre, est C(n, p).',
  ], levels: {'1re', 'tle'}, chapter: 'Probabilités'),
  _Entry(['thalès', 'thales'], 'maths', [
    'Si (MN) ∥ (BC), avec M sur [AB] et N sur [AC], alors AM/AB = AN/AC = MN/BC.',
    'La réciproque permet de prouver un parallélisme ; la contraposée prouve que des droites ne sont pas parallèles.',
    'Exemple : AM = 3, AB = 5, BC = 10, donc MN = 3 × 10 / 5 = 6.',
  ], levels: {'bepc'}, chapter: 'Théorème de Thalès'),
  _Entry(['pythagore'], 'maths', [
    'Dans un triangle rectangle, le carré de l\'hypoténuse est égal à la somme des carrés des deux autres côtés : BC² = AB² + AC².',
    'Exemple : AB = 3 et AC = 4, donc BC = √(9 + 16) = 5.',
    'La réciproque permet de démontrer qu\'un triangle est rectangle.',
  ], levels: {'bepc'}),
  _Entry(['factoris', 'identité remarquable', 'développer', 'développement'], 'maths', [
    'Identités remarquables : (a + b)² = a² + 2ab + b², (a − b)² = a² − 2ab + b², (a + b)(a − b) = a² − b².',
    'Pour factoriser : cherche d\'abord un facteur commun, sinon une identité remarquable.',
    'Exemple : 9x² − 16 = (3x)² − 4² = (3x − 4)(3x + 4).',
  ], levels: {'bepc', '1re'}, chapter: 'Calcul littéral et factorisation'),
  _Entry(['équation', 'inéquation', 'résoudre'], 'maths', [
    'Pour une équation du premier degré : regroupe les termes en x d\'un côté et les nombres de l\'autre, puis divise par le coefficient de x.',
    'Exemple : 3x − 7 = x + 5 ⇔ 2x = 12 ⇔ x = 6.',
    'Pour une inéquation, change le sens de l\'inégalité si tu multiplies ou divises par un nombre négatif.',
  ], chapter: 'Équations et inéquations du premier degré'),
  _Entry(['newton', 'force', 'accélération', 'inertie'], 'physique', [
    'Deuxième loi de Newton : dans un référentiel galiléen, ΣF = m·a.',
    'Si la somme des forces est nulle, le solide est au repos ou en mouvement rectiligne uniforme (principe d\'inertie).',
    'Méthode : système, référentiel, bilan des forces, schéma, projection sur des axes.',
  ], levels: {'tle'}, chapter: 'Lois de Newton'),
  _Entry(['énergie cinétique', 'energie cinetique', 'travail d\'une force'], 'physique', [
    'L\'énergie cinétique d\'un solide en translation vaut Ec = ½·m·v² (en joules).',
    'Théorème de l\'énergie cinétique : la variation de Ec est égale à la somme des travaux des forces.',
    'Le travail d\'une force constante vaut W = F × AB × cos α.',
  ], levels: {'1re', 'tle'}),
  _Entry(['ohm', 'résistance', 'tension', 'intensité'], 'pct', [
    'Loi d\'Ohm : U = R × I, avec U en volts, R en ohms et I en ampères.',
    'En série, les résistances s\'ajoutent : R = R₁ + R₂.',
    'Exemple : R = 220 Ω et I = 0,05 A donnent U = 11 V.',
  ], levels: {'bepc'}, chapter: 'Électricité : loi d\'Ohm'),
  _Entry(['ph', 'acide', 'base', 'pka'], 'chimie', [
    'pH = −log[H₃O⁺]. À 25 °C : pH < 7 acide, pH = 7 neutre, pH > 7 basique.',
    'Pour un acide fort de concentration C : pH = −log C.',
    'Exemple : C = 10⁻² mol/L donne pH = 2.',
  ], levels: {'1re', 'tle'}, chapter: 'Acides et bases : pH'),
  _Entry(['méiose', 'meiose', 'mitose', 'gamète', 'crossing'], 'svt', [
    'La méiose transforme une cellule 2n en quatre cellules n : les gamètes.',
    'Méiose I sépare les chromosomes homologues ; méiose II sépare les chromatides.',
    'Le brassage interchromosomique (anaphase I) et le crossing-over (prophase I) créent la diversité génétique.',
  ], levels: {'tle'}, chapter: 'Génétique : méiose et brassage'),
  _Entry(['immunité', 'anticorps', 'vih', 'lymphocyte', 'vaccin'], 'svt', [
    'La réponse immunitaire spécifique fait intervenir les lymphocytes B (anticorps) et T (destruction des cellules infectées).',
    'Le VIH détruit les lymphocytes T4 qui coordonnent la défense : l\'organisme devient vulnérable.',
    'La vaccination prépare une mémoire immunitaire sans provoquer la maladie.',
  ], chapter: 'Immunologie'),
  _Entry(['conscience', 'descartes', 'cogito'], 'philo', [
    'La conscience est la connaissance que le sujet a de lui-même et du monde.',
    'Pour Descartes, « Je pense, donc je suis » : la conscience est la première certitude.',
    'Freud en montre les limites avec l\'inconscient : je ne suis pas transparent à moi-même.',
  ], levels: {'tle'}, chapter: 'La conscience'),
  _Entry(['liberté', 'liberte', 'sartre', 'libre arbitre'], 'philo', [
    'Pour Sartre, « l\'existence précède l\'essence » : l\'homme se définit par ses choix.',
    'Spinoza objecte que nous nous croyons libres parce que nous ignorons les causes qui nous déterminent.',
    'Dans une dissertation, confronte ces positions avant de proposer un dépassement.',
  ], levels: {'tle'}, chapter: 'La liberté'),
  _Entry(['dissertation'], 'philo', [
    'Introduction : amorce, définition des termes, problème, annonce du plan.',
    'Développement en deux ou trois parties progressives, chacune avec un auteur et un exemple.',
    'Conclusion : bilan du parcours et réponse claire au problème posé.',
  ]),
  _Entry(['résumé', 'resume', 'contraction'], 'langfr', [
    'Le résumé reformule le texte au nombre de mots imposé, dans l\'ordre de ses idées, sans ajout personnel.',
    'Repère la thèse, les arguments et les connecteurs logiques avant de rédiger.',
    'Compte tes mots et indique le total à la fin.',
  ]),
  _Entry(['commentaire composé', 'commentaire'], 'litt', [
    'Le commentaire composé s\'organise en axes de lecture, pas en suivant le texte ligne à ligne.',
    'Chaque axe s\'appuie sur des citations courtes analysées (procédés, effets).',
    'L\'introduction situe le texte, présente le projet de lecture et annonce les axes.',
  ], levels: {'1re', 'tle'}),
  _Entry(['négritude', 'senghor', 'césaire'], 'litt', [
    'La négritude est un mouvement littéraire et politique né dans les années 1930 autour de Senghor, Césaire et Damas.',
    'Elle revendique la valeur des cultures noires face à la colonisation.',
    'Œuvre clé : Cahier d\'un retour au pays natal (Aimé Césaire, 1939).',
  ], levels: {'1re', 'tle'}, chapter: 'La poésie de la négritude'),
  _Entry(['indépendance', 'réunification', 'tutelle'], 'histoire', [
    'Le Cameroun sous tutelle française accède à l\'indépendance le 1er janvier 1960.',
    'Le Southern Cameroons rejoint la République le 1er octobre 1961 : c\'est la réunification.',
    'L\'État unitaire est proclamé le 20 mai 1972.',
  ]),
  _Entry(['guerre froide'], 'histoire', [
    'La guerre froide (1947-1991) oppose le bloc américain et le bloc soviétique sans affrontement direct entre eux.',
    'Elle se manifeste par la course aux armements, des crises (Berlin, Cuba) et des conflits indirects.',
    'Elle s\'achève avec la chute du mur de Berlin (1989) et la dislocation de l\'URSS (1991).',
  ], levels: {'1re', 'tle'}),
  _Entry(['algorithme', 'boucle', 'variable', 'sql', 'programme'], 'info', [
    'Un algorithme est une suite finie d\'instructions qui résout un problème : entrées, traitement, sorties.',
    'La boucle « Pour » répète un nombre connu de fois ; « Tant que » répète tant qu\'une condition est vraie.',
    'En SQL, SELECT lit les données d\'une table : SELECT nom FROM eleve WHERE moyenne >= 10;',
  ]),
  _Entry(['present perfect', 'passive', 'tense', 'grammar'], 'anglais', [
    'Present perfect: have/has + past participle, for an action linked to the present (I have finished).',
    'Passive voice: be + past participle (The school was built in 1990).',
    'Tip: check the time markers (since, for, yesterday) to choose the tense.',
  ]),
];

const _offTopic = [
  'can 2', 'la can', 'coupe d\'afrique', 'football', 'foot ', 'match', 'ballon d\'or', 'messi', 'ronaldo', 'eto\'o', 'lions indomptables',
  'chanson', 'chanteur', 'chanteuse', 'musique', 'film', 'série ', 'netflix', 'élection', 'président actuel', 'politique', 'bitcoin',
  'crypto', 'recette', 'cuisine', 'météo', 'jeu vidéo', 'tiktok', 'instagram', 'facebook', 'whatsapp', 'blague', 'copine', 'copain',
  'pari', 'paris sportif', '1xbet', 'mariage', 'horoscope', 'prix du',
];

const _hard = ['démontre que tout', 'cas général', 'hors barème', 'olympiade', 'conjecture', 'riemann', 'fermat', 'avancé', 'démonstration complète de'];

String _norm(String s) => s.toLowerCase().replaceAll('’', '\'');

/// Cles courtes (ln, ph, sql...) : mot entier ; cles longues : sous-chaine.
bool _has(String q, String key) {
  final k = _norm(key);
  if (k.length > 4) return q.contains(k);
  final re = RegExp('(^|[^a-z0-9à-ÿ])${RegExp.escape(k)}(\$|[^a-z0-9à-ÿ])');
  return re.hasMatch(q);
}

AssistantReply answer(String question, {required ProfileDef profile, required String subject, required String chapter, String? lv2}) {
  final q = _norm(question);
  final subjName = subjectName(subject, lv2: lv2);

  // 1. Hors du perimetre de l'examen
  if (_offTopic.any((k) => _has(q, k))) {
    return AssistantReply(
      verdict: Verdict.outOfScope,
      lines: ['Cette question ne relève d\'aucune matière de ton programme (${profile.label}). Je ne réponds qu\'aux questions de révision.'],
      reason: 'Hors programme',
      chapterHint: chapter,
    );
  }

  // 2. Recherche dans le corpus local
  _Entry? best;
  var bestHits = 0;
  for (final e in _kb) {
    final hits = e.keys.where((k) => _has(q, k)).length;
    if (hits > bestHits) {
      best = e;
      bestHits = hits;
    }
  }

  if (best != null) {
    final inProfile = profile.coefs.containsKey(best.subject) ||
        (best.subject == 'pct' && profile.coefs.containsKey('physique')) ||
        (best.subject == 'physique' && profile.coefs.containsKey('pct')) ||
        (best.subject == 'langfr' && (profile.coefs.containsKey('francais') || profile.coefs.containsKey('langfr'))) ||
        (best.subject == 'info' && ['algo', 'prog', 'si'].any(profile.coefs.containsKey));
    final levelOk = best.levels.contains(profile.level) && (best.series == null || best.series!.contains(profile.serie));
    if (!inProfile || !levelOk) {
      final topic = best.chapter ?? subjectDefs[best.subject]!.name;
      return AssistantReply(
        verdict: Verdict.outOfScope,
        lines: ['« $topic » n\'est pas au programme de ${profile.label}. Pour éviter de t\'induire en erreur, je préfère ne pas répondre.'],
        reason: 'Hors du profil',
        chapterHint: chapter,
      );
    }
    // 3. Score de confiance
    if (_hard.any(q.contains)) {
      return _low(profile, subject, chapter, subjName, 41);
    }
    final strong = bestHits >= 2 || best.subject == subject;
    final conf = strong ? Confidence.high : Confidence.medium;
    final score = strong ? 82 + stableHash(q) % 12 : 64 + stableHash(q) % 9;
    final src = <String>[
      'Programme ${profile.short} · ${subjectDefs[best.subject]!.name}${best.chapter != null ? ' · ${best.chapter}' : ''}',
      if (stableHash(q) % 2 == 0) 'Annale ${profile.examName} ${2019 + stableHash(q) % 6}' else 'Fiche de cours locale',
    ];
    return AssistantReply(verdict: Verdict.answer, lines: best.lines, confidence: conf, score: score, sources: src, chapterHint: best.chapter);
  }

  // Pas de passage de reference : on ne repond pas « au hasard »
  return _low(profile, subject, chapter, subjName, 28 + stableHash(q) % 20);
}

AssistantReply _low(ProfileDef p, String subject, String chapter, String subjName, int score) {
  final sheet = courseFor(subject, chapter, p);
  final excerpt = sheet.detailed ? sheet.keyPoints.first : sheet.essential.split('. ').first;
  return AssistantReply(
    verdict: Verdict.lowConfidence,
    lines: ['Ma confiance est sous le seuil fixé : je préfère ne pas improviser une réponse. Voici le passage du programme le plus proche de ta question.'],
    confidence: Confidence.low,
    score: score,
    excerpt: excerpt,
    sources: ['Programme ${p.short} · $subjName · $chapter'],
    chapterHint: chapter,
    reason: 'Confiance insuffisante',
  );
}

/// Suggestions de questions selon le contexte.
List<String> suggestionsFor(ProfileDef p, String subject, String chapter) {
  final out = <String>[];
  final c = chapter.toLowerCase();
  if (subject == 'maths') {
    if (c.contains('limite')) {
      out.addAll(['Comment lever une forme indéterminée ?', 'Qu\'est-ce qu\'une asymptote ?']);
    } else if (c.contains('suite')) {
      out.addAll(['Explique la limite d\'une suite', 'Comment rédiger une récurrence ?']);
    } else if (p.level == 'bepc') {
      out.addAll(['Comment factoriser 9x² − 16 ?', 'Explique le théorème de Thalès']);
    } else {
      out.addAll(['Rappelle-moi les dérivées usuelles', 'Comment calculer une probabilité ?']);
    }
  } else if (subject == 'philo') {
    out.addAll(['Comment construire une dissertation ?', 'Que dit Descartes sur la conscience ?']);
  } else if (subject == 'svt') {
    out.addAll(['Explique la méiose', 'Comment agit le VIH ?']);
  } else if (subject == 'physique' || subject == 'pct') {
    out.addAll([p.level == 'bepc' ? 'Explique la loi d\'Ohm' : 'Explique la deuxième loi de Newton', 'Formule de l\'énergie cinétique ?']);
  } else if (subject == 'chimie') {
    out.addAll(['Comment calculer un pH ?', 'Qu\'est-ce qu\'un acide fort ?']);
  } else if (subject == 'anglais') {
    out.addAll(['How do I use the present perfect?', 'Explain the passive voice']);
  } else {
    out.addAll(['Quelle méthode pour cette matière ?', 'Résume l\'essentiel de « $chapter »']);
  }
  out.add('Qui a gagné la CAN 2019 ?');
  return out;
}
