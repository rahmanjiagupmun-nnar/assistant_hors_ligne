import 'dart:math' as math;

import 'curriculum.dart';

/// Contenus de demonstration : fiches, quiz, exercices.
/// Les questions phares reprennent celles de la maquette (EF7, EF14).

class Question {
  const Question(this.q, this.options, this.answer, {this.explain = '', this.subject = ''});
  final String q;
  final List<String> options;
  final int answer;
  final String explain;
  final String subject;

  Question withSubject(String s) => Question(q, options, answer, explain: explain, subject: s);
}

class CourseSheet {
  const CourseSheet({
    required this.essential,
    required this.keyPoints,
    required this.method,
    required this.pitfalls,
    this.exampleTitle,
    this.example = const [],
    this.detailed = true,
  });
  final String essential;
  final List<String> keyPoints;
  final List<String> method;
  final List<String> pitfalls;
  final String? exampleTitle;
  final List<String> example;

  /// false : fiche generique (methode de la matiere).
  final bool detailed;
}

class Exercise {
  const Exercise({required this.title, required this.source, required this.statement, required this.steps, this.points = 4, this.minutes = 15});
  final String title;
  final String source;
  final List<String> statement;
  final List<String> steps;
  final int points;
  final int minutes;
}

// ---------------------------------------------------------------------------
// Chapitres phares (fiche complete + quiz + exercice type)
// ---------------------------------------------------------------------------

class _Flagship {
  const _Flagship(this.sheet, this.quiz, this.exercise);
  final CourseSheet sheet;
  final List<Question> quiz;
  final Exercise exercise;
}

const _limites = _Flagship(
  CourseSheet(
    essential:
        'Une fonction f admet pour limite ℓ en a si f(x) se rapproche autant qu\'on veut de ℓ lorsque x se rapproche de a. f est continue en a si la limite de f en a est égale à f(a).',
    keyPoints: [
      'lim (sin x)/x = 1 quand x → 0',
      'Polynôme en ±∞ : limite de son terme de plus haut degré',
      'Fraction rationnelle en ±∞ : limite du quotient des termes de plus haut degré',
      'Valeurs intermédiaires : f continue sur [a ; b] prend toute valeur comprise entre f(a) et f(b)',
    ],
    method: [
      'Calculer la limite terme à terme (somme, produit, quotient).',
      'Si une forme indéterminée apparaît (∞ − ∞, 0 × ∞, ∞/∞, 0/0), factoriser par le terme dominant ou utiliser l\'expression conjuguée.',
      'Conclure en précisant où l\'on se place (x → a, x → +∞), puis interpréter : asymptote horizontale ou verticale.',
    ],
    pitfalls: [
      'Écrire ∞/∞ = 1 : c\'est une forme indéterminée.',
      'Oublier d\'étudier la limite à gauche et à droite d\'une valeur interdite.',
      'Confondre la limite en a et la valeur f(a).',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'f(x) = (2x² + 3x − 1) / (x² + 5)',
      'En +∞, on obtient la forme ∞/∞. On factorise par x² :',
      'f(x) = (2 + 3/x − 1/x²) / (1 + 5/x²)',
      'Donc lim f(x) = 2 quand x → +∞ : la droite y = 2 est asymptote horizontale.',
    ],
  ),
  [
    Question('lim (sin x)/x quand x → 0 vaut :', ['0', '1', '+∞', 'Elle n\'existe pas'], 1,
        explain: 'C\'est une limite de référence du cours.'),
    Question('lim (3x² − x + 2)/(x² + 1) quand x → +∞ vaut :', ['1', '2', '3', '+∞'], 2,
        explain: 'On garde les termes de plus haut degré : 3x²/x² = 3.'),
    Question('Laquelle est une forme indéterminée ?', ['+∞ + ∞', '0 × ∞', '1/∞', '+∞ × 2'], 1,
        explain: '0 × ∞ ne permet pas de conclure directement.'),
    Question('lim (x³ − 5x) quand x → −∞ vaut :', ['−∞', '+∞', '0', '−5'], 0,
        explain: 'Le terme dominant x³ tend vers −∞.'),
    Question('f est continue sur [0 ; 2], f(0) = −1 et f(2) = 3. L\'équation f(x) = 0 :',
        ['n\'a aucune solution', 'a au moins une solution dans [0 ; 2]', 'a exactement deux solutions', 'a pour seule solution x = 1'], 1,
        explain: 'Théorème des valeurs intermédiaires : 0 est compris entre −1 et 3.'),
  ],
  Exercise(
    title: 'Prolongement par continuité',
    source: 'Sujet type · Baccalauréat',
    points: 4,
    minutes: 15,
    statement: [
      'Soit f la fonction définie pour x ≠ 1 par f(x) = (x² − 1)/(x − 1).',
      '1. Calculer la limite de f en 1.',
      '2. f peut-elle être prolongée par continuité en 1 ? Justifier.',
    ],
    steps: [
      'x² − 1 = (x − 1)(x + 1), donc pour x ≠ 1 : f(x) = x + 1.',
      'lim f(x) = 1 + 1 = 2 quand x → 1.',
      'La limite est finie : on pose f(1) = 2. La fonction ainsi prolongée est continue en 1.',
    ],
  ),
);

const _suites = _Flagship(
  CourseSheet(
    essential:
        'Une suite (uₙ) associe un nombre à chaque entier n. Elle est arithmétique si l\'on ajoute toujours la même raison r, géométrique si l\'on multiplie toujours par la même raison q.',
    keyPoints: [
      'Arithmétique : uₙ = u₀ + n·r',
      'Géométrique : uₙ = u₀ × qⁿ',
      'Somme arithmétique : nombre de termes × (premier + dernier) / 2',
      'Somme géométrique : u₀ × (1 − qⁿ⁺¹) / (1 − q), avec q ≠ 1',
      'Si −1 < q < 1, qⁿ tend vers 0',
    ],
    method: [
      'Calculer u₁ − u₀ et u₂ − u₁ (ou les quotients) pour conjecturer la nature de la suite.',
      'Pour le démontrer, exprimer uₙ₊₁ − uₙ (ou uₙ₊₁ / uₙ) en fonction de n.',
      'Pour une propriété vraie pour tout n : raisonnement par récurrence (initialisation, hérédité, conclusion).',
    ],
    pitfalls: [
      'Conclure à partir des premiers termes seulement : ce n\'est pas une preuve.',
      'Mal compter les termes d\'une somme : de u₀ à uₙ, il y en a n + 1.',
      'Oublier l\'initialisation dans une récurrence.',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'u₀ = 3 et uₙ₊₁ = uₙ + 4.',
      'uₙ₊₁ − uₙ = 4 : suite arithmétique de raison 4.',
      'uₙ = 3 + 4n, donc u₁₀ = 43.',
      'u₀ + u₁ + … + u₁₀ = 11 × (3 + 43) / 2 = 253.',
    ],
  ),
  [
    Question('(uₙ) est arithmétique, u₀ = 5 et r = 3. u₄ vaut :', ['15', '17', '20', '12'], 1, explain: 'u₄ = 5 + 4 × 3 = 17.'),
    Question('(vₙ) est géométrique, v₀ = 2 et q = 3. v₃ vaut :', ['18', '54', '27', '11'], 1, explain: 'v₃ = 2 × 3³ = 54.'),
    Question('Si 0 < q < 1, la suite (qⁿ) :', ['tend vers +∞', 'tend vers 0', 'vaut toujours 1', 'est croissante'], 1),
    Question('Combien de termes compte la somme u₀ + u₁ + … + u₉ ?', ['9', '10', '11', '8'], 1, explain: 'De 0 à 9 inclus : 10 termes.'),
    Question('Dans une récurrence, l\'hérédité consiste à montrer que :',
        ['la propriété est vraie pour n = 0', 'si elle est vraie au rang n, elle l\'est au rang n + 1', 'elle est vraie pour tout n', 'elle est fausse au rang n + 1'], 1),
  ],
  Exercise(
    title: 'Suite définie par récurrence',
    source: 'Sujet type · Baccalauréat',
    points: 5,
    minutes: 20,
    statement: [
      'On pose u₀ = 1 et, pour tout n, uₙ₊₁ = 2uₙ + 3. On note vₙ = uₙ + 3.',
      '1. Montrer que (vₙ) est géométrique.',
      '2. En déduire vₙ puis uₙ en fonction de n.',
    ],
    steps: [
      'vₙ₊₁ = uₙ₊₁ + 3 = 2uₙ + 6 = 2(uₙ + 3) = 2vₙ : (vₙ) est géométrique de raison 2.',
      'v₀ = u₀ + 3 = 4, donc vₙ = 4 × 2ⁿ.',
      'uₙ = vₙ − 3 = 4 × 2ⁿ − 3.',
    ],
  ),
);

const _factorisation = _Flagship(
  CourseSheet(
    essential:
        'Développer, c\'est transformer un produit en somme ; factoriser, c\'est transformer une somme en produit. Les identités remarquables servent dans les deux sens.',
    keyPoints: [
      '(a + b)² = a² + 2ab + b²',
      '(a − b)² = a² − 2ab + b²',
      '(a + b)(a − b) = a² − b²',
      'Facteur commun : ka + kb = k(a + b)',
    ],
    method: [
      'Chercher d\'abord un facteur commun.',
      'Sinon, reconnaître une identité remarquable : repérer les carrés.',
      'Vérifier en redéveloppant le résultat.',
    ],
    pitfalls: [
      '(a + b)² n\'est pas égal à a² + b² : ne pas oublier le double produit.',
      'Oublier de changer les signes après un moins devant une parenthèse.',
      'Laisser un facteur commun non factorisé.',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'A = 9x² − 16',
      '9x² = (3x)² et 16 = 4² : A est de la forme a² − b².',
      'A = (3x − 4)(3x + 4).',
    ],
  ),
  [
    Question('Factoriser A = 9x² − 16 :', ['(3x − 4)(3x + 4)', '(9x − 4)(x + 4)', '(3x − 4)²', '(3x − 8)(3x + 2)'], 0,
        explain: '9x² − 16 = (3x)² − 4² : identité a² − b².'),
    Question('Développer (x + 5)² :', ['x² + 25', 'x² + 10x + 25', 'x² + 5x + 25', '2x + 10'], 1, explain: 'Double produit : 2 × x × 5 = 10x.'),
    Question('Factoriser 6x + 18 :', ['6(x + 3)', '3(2x + 18)', '6x(1 + 3)', 'x(6 + 18)'], 0, explain: '6 est le plus grand facteur commun.'),
    Question('(2x − 3)(2x + 3) est égal à :', ['4x² − 9', '4x² + 9', '2x² − 9', '4x² − 12x + 9'], 0),
    Question('x² − 6x + 9 se factorise en :', ['(x + 3)²', '(x − 3)²', '(x − 9)(x + 1)', '(x − 3)(x + 3)'], 1),
  ],
  Exercise(
    title: 'Développer, factoriser, résoudre',
    source: 'Sujet type · BEPC',
    points: 4,
    minutes: 15,
    statement: [
      'On donne E = (2x + 1)² − 25.',
      '1. Développer et réduire E.',
      '2. Factoriser E.',
      '3. Résoudre l\'équation E = 0.',
    ],
    steps: [
      'E = 4x² + 4x + 1 − 25 = 4x² + 4x − 24.',
      'E = (2x + 1)² − 5² = (2x + 1 − 5)(2x + 1 + 5) = (2x − 4)(2x + 6).',
      'Produit nul : 2x − 4 = 0 ou 2x + 6 = 0, donc x = 2 ou x = −3.',
    ],
  ),
);

const _thales = _Flagship(
  CourseSheet(
    essential:
        'Si deux droites sécantes en A sont coupées par deux droites parallèles (MN) et (BC), alors les longueurs des triangles AMN et ABC sont proportionnelles.',
    keyPoints: [
      'Si (MN) ∥ (BC) : AM/AB = AN/AC = MN/BC',
      'Réciproque : si AM/AB = AN/AC, points dans le même ordre, alors (MN) ∥ (BC)',
      'Contraposée : si AM/AB ≠ AN/AC, les droites ne sont pas parallèles',
    ],
    method: [
      'Nommer les deux triangles emboîtés et vérifier l\'hypothèse de parallélisme.',
      'Écrire l\'égalité des trois rapports, puis garder celle qui contient la longueur cherchée.',
      'Utiliser le produit en croix et donner l\'unité.',
    ],
    pitfalls: [
      'Appliquer le théorème sans droites parallèles.',
      'Mélanger les côtés des deux triangles dans un même rapport.',
      'Pour la réciproque, oublier de vérifier l\'ordre des points.',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'AM = 3 cm, AB = 5 cm, BC = 10 cm et (MN) ∥ (BC).',
      'AM/AB = MN/BC, donc 3/5 = MN/10.',
      'MN = 3 × 10 / 5 = 6 cm.',
    ],
  ),
  [
    Question('(MN) ∥ (BC), AM = 2, AB = 6 et BC = 9. MN vaut :', ['3', '4,5', '6', '27'], 0, explain: '2/6 = MN/9, donc MN = 3.'),
    Question('Le théorème de Thalès exige :', ['un angle droit', 'deux droites parallèles', 'un triangle isocèle', 'un cercle'], 1),
    Question('AM/AB = 3/4 et AN/AC = 6/8, points dans le même ordre. Alors :', ['(MN) ∥ (BC)', '(MN) ⊥ (BC)', 'on ne peut rien dire', 'AM = AN'], 0,
        explain: '3/4 = 6/8 : la réciproque s\'applique.'),
    Question('AM/AB = 2/5 et AN/AC = 3/7. Les droites (MN) et (BC) sont :', ['parallèles', 'non parallèles', 'perpendiculaires', 'confondues'], 1,
        explain: '2/5 ≠ 3/7 : c\'est la contraposée.'),
    Question('AN = 4 et AN/AC = 1/2. AC vaut :', ['2', '6', '8', '12'], 2),
  ],
  Exercise(
    title: 'Calcul de longueur',
    source: 'Sujet type · BEPC',
    points: 3,
    minutes: 10,
    statement: [
      'Les points A, M, B sont alignés, ainsi que A, N, C, dans cet ordre. (MN) ∥ (BC).',
      'AM = 4 cm, AB = 10 cm, AC = 7,5 cm.',
      'Calculer AN.',
    ],
    steps: [
      'D\'après le théorème de Thalès : AM/AB = AN/AC.',
      '4/10 = AN/7,5.',
      'AN = 4 × 7,5 / 10 = 3 cm.',
    ],
  ),
);

const _newton = _Flagship(
  CourseSheet(
    essential:
        'Dans un référentiel galiléen, la somme des forces extérieures appliquées à un solide est égale au produit de sa masse par l\'accélération de son centre d\'inertie.',
    keyPoints: [
      '1re loi (inertie) : ΣF = 0 ⇔ repos ou mouvement rectiligne uniforme',
      '2e loi : ΣF = m·a',
      '3e loi : F(A sur B) = −F(B sur A)',
      'Poids : P = m·g, avec g ≈ 9,8 N/kg',
    ],
    method: [
      'Préciser le système et le référentiel (supposé galiléen).',
      'Faire le bilan des forces et un schéma.',
      'Appliquer ΣF = m·a, puis projeter sur des axes bien choisis.',
    ],
    pitfalls: [
      'Oublier une force (réaction du support, frottements).',
      'Projeter sans définir le sens des axes.',
      'Confondre masse (kg) et poids (N).',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'Un solide de 2 kg glisse sans frottement sous une force horizontale de 6 N.',
      'Sur l\'horizontale, seule F agit : F = m·a.',
      'a = 6 / 2 = 3 m/s².',
    ],
  ),
  [
    Question('Un solide de 4 kg soumis à une force résultante de 10 N a une accélération de :', ['0,4 m/s²', '2,5 m/s²', '14 m/s²', '40 m/s²'], 1,
        explain: 'a = F/m = 10/4 = 2,5 m/s².'),
    Question('Si la somme des forces est nulle, le centre d\'inertie :',
        ['accélère', 'est au repos ou en mouvement rectiligne uniforme', 'décrit un cercle', 's\'arrête toujours'], 1),
    Question('Le poids d\'une masse de 5 kg (g = 9,8 N/kg) vaut :', ['5 N', '9,8 N', '49 N', '0,5 N'], 2),
    Question('La 3e loi de Newton est aussi appelée :', ['principe d\'inertie', 'principe des actions réciproques', 'théorème de l\'énergie cinétique', 'loi d\'Ohm'], 1),
    Question('L\'unité de la force est :', ['le joule', 'le watt', 'le newton', 'le kilogramme'], 2),
  ],
  Exercise(
    title: 'Solide sur un plan incliné',
    source: 'Sujet type · Baccalauréat',
    points: 5,
    minutes: 20,
    statement: [
      'Un solide de masse m = 0,5 kg glisse sans frottement sur un plan incliné d\'un angle α = 30° par rapport à l\'horizontale. g = 10 N/kg.',
      '1. Faire le bilan des forces.',
      '2. Déterminer l\'accélération du solide.',
    ],
    steps: [
      'Forces : le poids P et la réaction R du plan, perpendiculaire au plan (pas de frottement).',
      'Projection sur l\'axe du plan, orienté vers le bas : m·g·sin α = m·a.',
      'a = g·sin α = 10 × 0,5 = 5 m/s².',
    ],
  ),
);

const _meiose = _Flagship(
  CourseSheet(
    essential:
        'La méiose est la double division cellulaire qui produit, à partir d\'une cellule diploïde (2n), quatre cellules haploïdes (n) : les gamètes. Elle crée de la diversité par le brassage des chromosomes.',
    keyPoints: [
      'Méiose I : séparation des chromosomes homologues (division réductionnelle)',
      'Méiose II : séparation des chromatides (division équationnelle)',
      'Brassage interchromosomique : répartition au hasard des homologues en anaphase I',
      'Brassage intrachromosomique : crossing-over en prophase I',
      'Chez l\'être humain : 2n = 46, gamètes à n = 23',
    ],
    method: [
      'Identifier la phase sur le schéma : nombre de chromosomes, présence d\'homologues.',
      'Pour un croisement : génotypes des parents, gamètes, puis échiquier de croisement.',
      'Interpréter les proportions : 1/4 pour chacun des quatre phénotypes en test-cross avec deux gènes indépendants.',
    ],
    pitfalls: [
      'Confondre mitose (conserve 2n) et méiose (passe à n).',
      'Oublier que le crossing-over a lieu en prophase I.',
      'Écrire un gamète avec deux allèles du même gène.',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'Test-cross d\'un double hétérozygote AaBb × aabb, gènes indépendants.',
      'Gamètes de AaBb : AB, Ab, aB, ab, chacun à 25 %.',
      'Descendance : quatre phénotypes, chacun à 1/4.',
    ],
  ),
  [
    Question('À partir d\'une cellule 2n, la méiose produit :', ['2 cellules 2n', '4 cellules n', '4 cellules 2n', '2 cellules n'], 1),
    Question('Le crossing-over a lieu en :', ['prophase I', 'métaphase II', 'anaphase II', 'télophase II'], 0),
    Question('Quelle division cellulaire permet la formation des gamètes ?', ['La mitose', 'La méiose', 'La bipartition', 'Le bourgeonnement'], 1),
    Question('Chez l\'être humain, un gamète contient :', ['46 chromosomes', '23 chromosomes', '92 chromosomes', '22 chromosomes'], 1),
    Question('Le test-cross AaBb × aabb (gènes indépendants) donne :', ['1 phénotype', '2 phénotypes à 1/2', '4 phénotypes à 1/4', '9/3/3/1'], 2),
  ],
  Exercise(
    title: 'Croisement et brassage',
    source: 'Sujet type · Baccalauréat',
    points: 5,
    minutes: 20,
    statement: [
      'On croise une drosophile double hétérozygote AaBb avec une drosophile aabb.',
      'On obtient quatre phénotypes en proportions égales.',
      'Les gènes sont-ils indépendants ? Justifier.',
    ],
    steps: [
      'Le parent aabb ne produit qu\'un type de gamète (ab) : c\'est un test-cross.',
      'Quatre phénotypes équiprobables : le double hétérozygote produit quatre gamètes à 25 %.',
      'C\'est le résultat du brassage interchromosomique : les gènes sont indépendants.',
    ],
  ),
);

const _conscience = _Flagship(
  CourseSheet(
    essential:
        'La conscience est la connaissance plus ou moins claire que le sujet a de lui-même et du monde. Elle fonde l\'identité personnelle et la responsabilité morale.',
    keyPoints: [
      'Descartes : « Je pense, donc je suis » (Discours de la méthode, 1637)',
      'Conscience psychologique : savoir ce que l\'on vit ; conscience morale : juger le bien et le mal',
      'Freud conteste la transparence de la conscience : l\'inconscient',
      'Husserl : « Toute conscience est conscience de quelque chose »',
    ],
    method: [
      'Analyser les termes du sujet et dégager le problème.',
      'Construire un plan progressif : thèse, antithèse, dépassement.',
      'Appuyer chaque partie sur un auteur et un exemple précis.',
    ],
    pitfalls: [
      'Réciter le cours sans répondre à la question posée.',
      'Citer un auteur sans expliquer la citation.',
      'Finir sans conclusion qui réponde clairement au problème.',
    ],
    exampleTitle: 'Exemple de plan',
    example: [
      'Sujet : « La conscience fait-elle de l\'homme un être libre ? »',
      'Problème : la conscience éclaire nos choix, mais nous ne savons pas tout de nous-mêmes.',
      'I. La conscience fonde la liberté (Descartes, Sartre).',
      'II. Ses limites (Freud, Spinoza).',
      'III. Une liberté à conquérir par la réflexion.',
    ],
  ),
  [
    Question('Qui a écrit « Je pense, donc je suis » ?', ['Emmanuel Kant', 'René Descartes', 'Jean-Paul Sartre', 'Platon'], 1),
    Question('Pour Freud, la part de la vie psychique qui échappe à la conscience est :', ['la raison', 'l\'inconscient', 'la volonté', 'la perception'], 1),
    Question('« Toute conscience est conscience de quelque chose » est une thèse de :', ['Husserl', 'Descartes', 'Marx', 'Hegel'], 0),
    Question('La conscience morale permet de :', ['percevoir les couleurs', 'juger le bien et le mal', 'mémoriser', 'calculer'], 1),
    Question('Selon Sartre, chez l\'être humain :', ['l\'essence précède l\'existence', 'l\'existence précède l\'essence', 'la liberté n\'existe pas', 'tout est déterminé'], 1),
  ],
  Exercise(
    title: 'Dissertation : construire l\'introduction',
    source: 'Sujet type · Baccalauréat',
    points: 20,
    minutes: 30,
    statement: [
      'Sujet : « Peut-on se connaître soi-même ? »',
      'Rédiger l\'introduction : amorce, problème, annonce du plan.',
    ],
    steps: [
      'Amorce : l\'injonction « Connais-toi toi-même » inscrite à Delphes et reprise par Socrate.',
      'Problème : la conscience semble me donner un accès direct à moi-même, mais une part de moi peut m\'échapper.',
      'Plan : I. La conscience comme connaissance de soi ; II. Les limites (inconscient, regard d\'autrui) ; III. Une connaissance de soi toujours à construire.',
    ],
  ),
);

const _ph = _Flagship(
  CourseSheet(
    essential:
        'Le pH mesure l\'acidité d\'une solution aqueuse : pH = −log[H₃O⁺]. À 25 °C, une solution est acide si pH < 7, neutre si pH = 7, basique si pH > 7.',
    keyPoints: [
      'pH = −log[H₃O⁺]',
      'Produit ionique de l\'eau à 25 °C : [H₃O⁺][OH⁻] = 10⁻¹⁴',
      'Acide fort de concentration C : pH = −log C',
      'Couple acide/base : pKa = −log Ka',
    ],
    method: [
      'Identifier l\'espèce : acide ou base, forte ou faible.',
      'Écrire l\'équation de sa réaction avec l\'eau.',
      'Calculer [H₃O⁺] puis le pH, et vérifier la cohérence (acide → pH < 7).',
    ],
    pitfalls: [
      'Oublier le signe moins dans pH = −log[H₃O⁺].',
      'Appliquer la formule de l\'acide fort à un acide faible.',
      'Confondre concentration molaire et concentration massique.',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'Acide chlorhydrique (acide fort), C = 10⁻² mol/L.',
      '[H₃O⁺] = C = 10⁻² mol/L.',
      'pH = −log(10⁻²) = 2.',
    ],
  ),
  [
    Question('À 25 °C, une solution aqueuse est acide si son pH est :', ['égal à 7', 'inférieur à 7', 'supérieur à 7', 'égal à 14'], 1),
    Question('Acide fort à C = 10⁻³ mol/L. Son pH vaut :', ['3', '−3', '11', '7'], 0),
    Question('À 25 °C, [H₃O⁺][OH⁻] vaut :', ['10⁻⁷', '10⁻¹⁴', '1', '14'], 1),
    Question('Une solution de pH 12 est :', ['acide', 'neutre', 'basique', 'impossible'], 2),
    Question('Le pKa d\'un couple est défini par :', ['pKa = log Ka', 'pKa = −log Ka', 'pKa = Ka / 14', 'pKa = 14 − pH'], 1),
  ],
  Exercise(
    title: 'pH d\'une solution diluée',
    source: 'Sujet type · Baccalauréat',
    points: 4,
    minutes: 15,
    statement: [
      'On dilue 10 fois une solution d\'acide nitrique (acide fort) de concentration C₀ = 10⁻² mol/L.',
      '1. Quelle est la nouvelle concentration ?',
      '2. Calculer le pH avant et après dilution.',
    ],
    steps: [
      'Dilution au dixième : C = C₀ / 10 = 10⁻³ mol/L.',
      'Avant : pH = −log(10⁻²) = 2.',
      'Après : pH = −log(10⁻³) = 3. Diluer 10 fois un acide fort augmente le pH d\'une unité.',
    ],
  ),
);

const _ohm = _Flagship(
  CourseSheet(
    essential:
        'La tension U aux bornes d\'un conducteur ohmique est proportionnelle à l\'intensité I du courant qui le traverse : U = R × I. R est la résistance, en ohms (Ω).',
    keyPoints: [
      'U = R × I (U en volts, R en ohms, I en ampères)',
      'En série : R = R₁ + R₂',
      'Puissance électrique : P = U × I',
      'Voltmètre en dérivation, ampèremètre en série',
    ],
    method: [
      'Relever les grandeurs connues et convertir (mA → A).',
      'Isoler la grandeur cherchée : I = U / R ou R = U / I.',
      'Écrire le résultat avec son unité.',
    ],
    pitfalls: [
      'Oublier de convertir les milliampères.',
      'Brancher l\'ampèremètre en dérivation.',
      'Confondre le volt et l\'ampère.',
    ],
    exampleTitle: 'Exemple corrigé',
    example: ['R = 220 Ω et I = 50 mA.', 'I = 0,05 A.', 'U = 220 × 0,05 = 11 V.'],
  ),
  [
    Question('L\'unité légale de la résistance électrique est :', ['le volt (V)', 'l\'ohm (Ω)', 'l\'ampère (A)', 'le watt (W)'], 1),
    Question('R = 100 Ω et I = 0,2 A. U vaut :', ['20 V', '500 V', '0,002 V', '100,2 V'], 0),
    Question('U = 12 V et R = 6 Ω. I vaut :', ['72 A', '2 A', '0,5 A', '18 A'], 1),
    Question('Un ampèremètre se branche :', ['en série', 'en dérivation', 'au choix', 'aux bornes du générateur seulement'], 0),
    Question('Deux résistances de 10 Ω et 20 Ω en série équivalent à :', ['10 Ω', '15 Ω', '30 Ω', '200 Ω'], 2),
  ],
  Exercise(
    title: 'Loi d\'Ohm et puissance',
    source: 'Sujet type · BEPC',
    points: 3,
    minutes: 10,
    statement: [
      'Une lampe de résistance R = 24 Ω est alimentée sous une tension U = 12 V.',
      '1. Calculer l\'intensité du courant.',
      '2. Calculer la puissance consommée.',
    ],
    steps: ['I = U / R = 12 / 24 = 0,5 A.', 'P = U × I = 12 × 0,5 = 6 W.'],
  ),
);

const _ln = _Flagship(
  CourseSheet(
    essential:
        'La fonction logarithme népérien ln est définie sur ]0 ; +∞[, de dérivée 1/x, avec ln 1 = 0. La fonction exponentielle est sa réciproque : eˣ = y ⇔ x = ln y.',
    keyPoints: [
      'ln(ab) = ln a + ln b ; ln(aⁿ) = n ln a',
      '(ln x)\' = 1/x ; (eˣ)\' = eˣ',
      'ln x → +∞ quand x → +∞ ; ln x → −∞ quand x → 0⁺',
      'Croissances comparées : (ln x)/x → 0 et eˣ/x → +∞ quand x → +∞',
    ],
    method: [
      'Vérifier le domaine : ln n\'existe que pour un argument strictement positif.',
      'Transformer l\'équation avec les propriétés algébriques.',
      'Résoudre, puis vérifier que les solutions appartiennent au domaine.',
    ],
    pitfalls: [
      'Écrire ln(a + b) = ln a + ln b.',
      'Oublier la condition x > 0.',
      'Confondre ln(eˣ) = x (pour tout x) et e^(ln x) = x (seulement pour x > 0).',
    ],
    exampleTitle: 'Exemple corrigé',
    example: [
      'Résoudre ln(2x − 1) = 0.',
      'Condition : 2x − 1 > 0, soit x > 1/2.',
      'ln(2x − 1) = ln 1 ⇔ 2x − 1 = 1 ⇔ x = 1, qui convient.',
    ],
  ),
  [
    Question('La dérivée de ln x sur ]0 ; +∞[ est :', ['1/x', 'eˣ', 'x', 'ln x'], 0),
    Question('ln(e³) vaut :', ['e³', '3', '1/3', '0'], 1),
    Question('ln(ab) est égal à :', ['ln a × ln b', 'ln a + ln b', 'ln(a + b)', 'a ln b'], 1),
    Question('lim (ln x)/x quand x → +∞ vaut :', ['+∞', '1', '0', 'e'], 2),
    Question('L\'équation eˣ = 5 a pour solution :', ['x = 5/e', 'x = ln 5', 'x = e⁵', 'x = 5'], 1),
  ],
  Exercise(
    title: 'Équation avec logarithme',
    source: 'Sujet type · Baccalauréat',
    points: 3,
    minutes: 10,
    statement: ['Résoudre dans ℝ l\'équation ln(x + 3) + ln(x − 1) = ln 5.'],
    steps: [
      'Domaine : x + 3 > 0 et x − 1 > 0, donc x > 1.',
      'ln((x + 3)(x − 1)) = ln 5 ⇔ x² + 2x − 3 = 5 ⇔ x² + 2x − 8 = 0.',
      'Solutions : x = 2 ou x = −4. Seule x = 2 appartient au domaine.',
    ],
  ),
);

_Flagship? _flagship(String subject, String chapter) {
  switch ('$subject|$chapter') {
    case 'maths|Limites et continuité':
    case 'maths|Limites et dérivation':
      return _limites;
    case 'maths|Suites numériques':
    case 'maths|Suites arithmétiques et géométriques':
      return _suites;
    case 'maths|Calcul littéral et factorisation':
      return _factorisation;
    case 'maths|Théorème de Thalès':
      return _thales;
    case 'maths|Logarithme et exponentielle':
      return _ln;
    case 'physique|Lois de Newton':
      return _newton;
    case 'svt|Génétique : méiose et brassage':
      return _meiose;
    case 'philo|La conscience':
      return _conscience;
    case 'chimie|Acides et bases : pH':
      return _ph;
    case 'pct|Électricité : loi d\'Ohm':
      return _ohm;
  }
  return null;
}

bool hasDetailedSheet(String subject, String chapter) => _flagship(subject, chapter) != null;

// ---------------------------------------------------------------------------
// Fiches generiques : methode de la matiere
// ---------------------------------------------------------------------------

String _family(String s) {
  switch (s) {
    case 'maths':
      return 'maths';
    case 'physique':
    case 'chimie':
    case 'pct':
      return 'physique';
    case 'svt':
    case 'sciences':
      return 'svt';
    case 'philo':
      return 'philo';
    case 'anglais':
      return 'anglais';
    case 'lv2':
      return 'lv2';
    case 'francais':
    case 'langfr':
    case 'litt':
    case 'latin':
      return 'lettres';
    case 'histoire':
    case 'geo':
    case 'ecm':
      return 'humaines';
    case 'info':
    case 'algo':
    case 'prog':
    case 'si':
    case 'maint':
    case 'reseau':
      return 'info';
  }
  return 'autres';
}

const _methods = <String, (List<String>, List<String>)>{
  'maths': (
    [
      'Lire tout l\'énoncé et repérer ce qui est donné et ce qui est demandé.',
      'Citer la propriété du cours utilisée à chaque étape.',
      'Vérifier le résultat : ordre de grandeur, cas particulier.',
    ],
    [
      'Donner un résultat sans justification : la démarche rapporte l\'essentiel des points.',
      'Erreurs de signe en développant.',
      'Oublier les conditions d\'application d\'un théorème.',
    ]
  ),
  'physique': (
    [
      'Faire un schéma et définir le système étudié.',
      'Écrire la relation littérale avant toute application numérique.',
      'Donner le résultat avec son unité et un nombre raisonnable de chiffres.',
    ],
    ['Oublier les conversions d\'unités.', 'Passer à l\'application numérique sans formule littérale.', 'Résultat sans unité.']
  ),
  'svt': (
    [
      'Lire les documents et relever les informations utiles.',
      'Faire des schémas titrés et annotés.',
      'Relier chaque observation à une conclusion.',
    ],
    ['Paraphraser le document sans l\'interpréter.', 'Schéma sans titre ni légende.', 'Confondre observation et interprétation.']
  ),
  'philo': (
    [
      'Analyser les termes du sujet et formuler le problème.',
      'Construire un plan progressif : thèse, antithèse, dépassement.',
      'Illustrer chaque idée par un auteur et un exemple.',
    ],
    ['Réciter le cours au lieu de traiter le sujet.', 'Citation non expliquée.', 'Conclusion qui ne répond pas à la question.']
  ),
  'anglais': (
    [
      'Read the questions before the text.',
      'Underline the key words in the passage.',
      'Answer in full sentences, in your own words.',
    ],
    ['Copying whole sentences from the text.', 'Tense mistakes (present / past).', 'Forgetting the -s of the third person.']
  ),
  'lv2': (
    [
      'Lire le texte une première fois pour le sens général.',
      'Repérer les mots transparents et les mots de liaison.',
      'Répondre avec des phrases simples et correctes.',
    ],
    ['Traduire mot à mot.', 'Oublier les accords et les articles.', 'Recopier le texte au lieu de répondre.']
  ),
  'lettres': (
    [
      'Lire le texte deux fois, la seconde crayon en main.',
      'Repérer la structure : thème, thèse, arguments, exemples.',
      'Rédiger avec des phrases courtes et des connecteurs logiques.',
    ],
    ['Recopier des phrases du texte.', 'Fautes d\'accord : se relire en fin d\'épreuve.', 'Hors-sujet par lecture trop rapide de la consigne.']
  ),
  'humaines': (
    [
      'Situer dans le temps et dans l\'espace : dates, lieux, acteurs.',
      'Organiser la réponse : introduction, développement, conclusion.',
      'Appuyer chaque idée sur un fait précis.',
    ],
    ['Récit sans problématique.', 'Dates approximatives.', 'Croquis sans légende ni orientation.']
  ),
  'info': (
    [
      'Analyser le problème : entrées, traitement, sorties.',
      'Écrire l\'algorithme avant le programme.',
      'Tester avec des valeurs simples, puis avec les cas limites.',
    ],
    ['Boucle infinie : condition d\'arrêt mal écrite.', 'Variable non initialisée.', 'Code non commenté.']
  ),
  'autres': (
    ['Revoir le vocabulaire du chapitre.', 'S\'entraîner sur des sujets des années précédentes.', 'Soigner la présentation.'],
    ['Réponses trop vagues.', 'Oublier des exemples précis.', 'Négliger la relecture.']
  ),
};

CourseSheet courseFor(String subject, String chapter, ProfileDef p) {
  final f = _flagship(subject, chapter);
  if (f != null) return f.sheet;
  final m = _methods[_family(subject)]!;
  return CourseSheet(
    detailed: false,
    essential:
        '« $chapter » fait partie du programme officiel de ${p.label} en ${subjectDefs[subject]!.name}. La fiche détaillée de ce chapitre est livrée avec le pack complet ; voici la méthode d\'examen propre à la matière.',
    keyPoints: [
      'Définir avec précision les notions clés de « $chapter »',
      'Les appliquer à un exercice de type examen',
      'Justifier chaque étape de ta réponse',
    ],
    method: m.$1,
    pitfalls: m.$2,
  );
}

// ---------------------------------------------------------------------------
// Banques de questions par matiere (quiz des chapitres sans fiche detaillee)
// ---------------------------------------------------------------------------

const _pools = <String, List<Question>>{
  'maths_bepc': [
    Question('Résoudre 2x + 3 = 11 :', ['x = 4', 'x = 7', 'x = 5,5', 'x = 8'], 0, explain: '2x = 8, donc x = 4.'),
    Question('Dans un triangle rectangle, le cosinus d\'un angle aigu vaut :', ['opposé / hypoténuse', 'adjacent / hypoténuse', 'opposé / adjacent', 'hypoténuse / adjacent'], 1),
    Question('La moyenne de 8, 12 et 10 est :', ['10', '30', '12', '9'], 0),
    Question('Le volume d\'un cône de base B et de hauteur h est :', ['B × h', 'B × h / 3', 'B × h / 2', '3 × B × h'], 1),
    Question('Le système x + y = 5 et x − y = 1 a pour solution :', ['(3 ; 2)', '(2 ; 3)', '(4 ; 1)', '(5 ; 0)'], 0),
  ],
  'maths': [
    Question('La dérivée de x³ est :', ['3x²', 'x²', '3x', 'x³/3'], 0),
    Question('Le module de 3 + 4i est :', ['7', '5', '25', '1'], 1),
    Question('Une primitive de 2x est :', ['2', 'x²', '2x²', 'x²/2'], 1),
    Question('P(A ∪ B) = P(A) + P(B) − … ', ['P(A ∩ B)', 'P(A) × P(B)', '1', 'P(Ā)'], 0),
    Question('e⁰ vaut :', ['0', '1', 'e', 'Il n\'est pas défini'], 1),
  ],
  'physique': [
    Question('L\'unité de l\'énergie est :', ['le watt', 'le joule', 'le newton', 'le volt'], 1),
    Question('L\'énergie cinétique d\'un solide en translation vaut :', ['½ m·v²', 'm·g·h', 'm·v', 'm·a'], 0),
    Question('La période d\'un pendule simple dépend de :', ['sa masse', 'sa longueur', 'sa couleur', 'l\'heure'], 1),
    Question('La vitesse de la lumière dans le vide vaut environ :', ['3 × 10⁸ m/s', '340 m/s', '3 × 10⁵ m/s', '1 000 km/h'], 0),
    Question('Une lentille convergente a une vergence :', ['négative', 'positive', 'nulle', 'infinie'], 1),
  ],
  'pct': [
    Question('Le poids s\'exprime en :', ['kilogrammes', 'newtons', 'joules', 'watts'], 1),
    Question('Un prisme décompose la lumière blanche en :', ['une seule couleur', 'un spectre de couleurs', 'lumière noire', 'chaleur'], 1),
    Question('Une combustion nécessite :', ['un combustible et un comburant', 'seulement de l\'eau', 'de l\'azote', 'un aimant'], 0),
    Question('La puissance électrique vaut :', ['U × I', 'U / I', 'R × I', 'U + I'], 0),
    Question('L\'unité de l\'intensité du courant est :', ['le volt', 'l\'ampère', 'l\'ohm', 'le watt'], 1),
  ],
  'chimie': [
    Question('Formule générale d\'un alcane :', ['CₙH₂ₙ₊₂', 'CₙH₂ₙ', 'CₙH₂ₙ₋₂', 'CₙHₙ'], 0),
    Question('Le groupe caractéristique d\'un alcool est :', ['−OH', '−COOH', '−NH₂', '−CHO'], 0),
    Question('Un oxydant est une espèce qui :', ['cède des électrons', 'capte des électrons', 'cède des protons', 'capte des protons'], 1),
    Question('L\'estérification est une réaction :', ['rapide et totale', 'lente et limitée', 'explosive', 'impossible'], 1),
    Question('Une amine contient l\'élément :', ['azote', 'soufre', 'chlore', 'sodium'], 0),
  ],
  'svt': [
    Question('Le support de l\'information génétique est :', ['l\'ADN', 'le glucose', 'l\'hémoglobine', 'la cellulose'], 0),
    Question('Les anticorps sont produits par :', ['les plasmocytes (lymphocytes B)', 'les globules rouges', 'les plaquettes', 'les neurones'], 0),
    Question('L\'unité fonctionnelle du système nerveux est :', ['le neurone', 'le néphron', 'l\'alvéole', 'la fibre musculaire'], 0),
    Question('La photosynthèse produit :', ['du dioxyde de carbone', 'du dioxygène et de la matière organique', 'de l\'azote', 'de l\'eau seulement'], 1),
    Question('Le VIH s\'attaque principalement :', ['aux lymphocytes T4', 'aux globules rouges', 'aux os', 'aux neurones moteurs'], 0),
  ],
  'philo': [
    Question('Étymologiquement, la philosophie est :', ['l\'amour de la sagesse', 'l\'étude des nombres', 'l\'art de parler', 'la science de la nature'], 0),
    Question('« L\'homme est condamné à être libre » est de :', ['Sartre', 'Rousseau', 'Kant', 'Marx'], 0),
    Question('Une dissertation commence par :', ['une introduction qui pose le problème', 'la conclusion', 'une citation seule', 'le plan détaillé'], 0),
    Question('Le syllogisme relève de :', ['la logique', 'l\'esthétique', 'la politique', 'la religion'], 0),
    Question('L\'auteur de « La philosophie bantoue » (1945) est :', ['Placide Tempels', 'Marcien Towa', 'Fabien Eboussi Boulaga', 'Cheikh Anta Diop'], 0),
  ],
  'lettres': [
    Question('Dans un résumé de texte, on doit :', ['garder l\'ordre des idées du texte', 'donner son avis', 'citer des phrases entières', 'changer le sens'], 0),
    Question('« Ses yeux sont des étoiles » est :', ['une comparaison', 'une métaphore', 'une hyperbole', 'une litote'], 1),
    Question('Quelle figure de style rapproche deux éléments avec « comme » ?', ['La métaphore', 'La comparaison', 'L\'hyperbole', 'L\'anaphore'], 1),
    Question('Passé simple de « venir », 3e personne du pluriel :', ['ils venèrent', 'ils vinrent', 'ils venirent', 'ils viennent'], 1),
    Question('Un connecteur d\'opposition :', ['donc', 'cependant', 'ensuite', 'car'], 1),
  ],
  'litt': [
    Question('L\'auteur d\'« Une vie de boy » est :', ['Ferdinand Oyono', 'Mongo Beti', 'Camara Laye', 'Aimé Césaire'], 0),
    Question('La négritude est notamment portée par :', ['Senghor et Césaire', 'Hugo et Zola', 'Molière et Racine', 'Balzac et Flaubert'], 0),
    Question('Le commentaire composé s\'organise en :', ['axes de lecture', 'résumé', 'questions-réponses', 'liste de citations'], 0),
    Question('« Ville cruelle » a été publié sous le pseudonyme Eza Boto par :', ['Mongo Beti', 'Ferdinand Oyono', 'Calixthe Beyala', 'Guillaume Oyônô Mbia'], 0),
    Question('« Trois prétendants… un mari » est une pièce de :', ['Guillaume Oyônô Mbia', 'Wole Soyinka', 'Bernard Dadié', 'Aimé Césaire'], 0),
  ],
  'anglais': [
    Question('Choose the correct form: She ___ to school every day.', ['go', 'goes', 'going', 'gone'], 1),
    Question('The past tense of “write” is:', ['writed', 'wrote', 'written', 'writes'], 1),
    Question('“If I ___ rich, I would travel.”', ['am', 'were', 'be', 'being'], 1),
    Question('A synonym of “begin” is:', ['start', 'finish', 'stop', 'leave'], 0),
    Question('Passive form of “They built this school in 1990.”',
        ['This school was built in 1990.', 'This school is built in 1990.', 'This school built in 1990.', 'This school has build in 1990.'], 0),
  ],
  'humaines': [
    Question('Le Cameroun oriental accède à l\'indépendance le :', ['1er janvier 1958', '1er janvier 1960', '1er octobre 1961', '20 mai 1972'], 1),
    Question('La réunification du Cameroun a lieu le :', ['1er janvier 1960', '1er octobre 1961', '20 mai 1972', '11 février 1984'], 1),
    Question('La guerre froide oppose principalement :', ['les États-Unis et l\'URSS', 'la France et l\'Allemagne', 'la Chine et le Japon', 'l\'Inde et le Pakistan'], 0),
    Question('L\'ONU est créée en :', ['1919', '1945', '1960', '1989'], 1),
    Question('La capitale politique du Cameroun est :', ['Douala', 'Yaoundé', 'Garoua', 'Bafoussam'], 1),
  ],
  'ecm': [
    Question('Les deux langues officielles du Cameroun sont :', ['le français et l\'anglais', 'le français et l\'allemand', 'l\'anglais et l\'espagnol', 'le français et l\'arabe'], 0),
    Question('Le Parlement camerounais comprend :', ['l\'Assemblée nationale et le Sénat', 'seulement le Sénat', 'le gouvernement', 'les communes'], 0),
    Question('La loi fondamentale d\'un État s\'appelle :', ['la Constitution', 'le décret', 'l\'arrêté', 'le code civil'], 0),
    Question('Le Cameroun compte :', ['8 régions', '10 régions', '12 régions', '14 régions'], 1),
    Question('Le vote est :', ['un droit et un devoir civique', 'une obligation payante', 'réservé aux élus', 'facultatif pour la loi'], 0),
  ],
  'info': [
    Question('Un algorithme est :', ['une suite finie d\'instructions', 'un composant matériel', 'un virus', 'un réseau'], 0),
    Question('En SQL, pour lire des données, on utilise :', ['SELECT', 'DELETE', 'DROP', 'UPDATE'], 0),
    Question('La mémoire vive se note :', ['RAM', 'ROM', 'CPU', 'USB'], 0),
    Question('Une adresse IPv4 comporte :', ['4 octets', '2 octets', '6 octets', '8 octets'], 0),
    Question('Dans un tableur, une formule commence par :', ['=', '#', '@', '\$'], 0),
  ],
  'Allemand': [
    Question('« Guten Morgen » signifie :', ['Bonsoir', 'Bonjour (le matin)', 'Au revoir', 'Merci'], 1),
    Question('L\'article de « Haus » est :', ['der', 'die', 'das', 'den'], 2),
    Question('« Ich bin » signifie :', ['je suis', 'j\'ai', 'je vais', 'je veux'], 0),
    Question('Le pluriel de « das Kind » est :', ['die Kinds', 'die Kinder', 'die Kinden', 'das Kinder'], 1),
    Question('« Danke » signifie :', ['s\'il te plaît', 'merci', 'pardon', 'oui'], 1),
  ],
  'Espagnol': [
    Question('« Buenos días » signifie :', ['Bonne nuit', 'Bonjour', 'Au revoir', 'Merci'], 1),
    Question('« Yo tengo » signifie :', ['je suis', 'j\'ai', 'je vais', 'je veux'], 1),
    Question('« Madrid ___ en España. »', ['es', 'está', 'son', 'están'], 1),
    Question('« Gracias » signifie :', ['merci', 'pardon', 'bonjour', 'oui'], 0),
    Question('Le féminin de « el niño » est :', ['la niña', 'la niño', 'el niña', 'las niños'], 0),
  ],
  'Arabe': [
    Question('« مرحبا » (marhaban) signifie :', ['bonjour, bienvenue', 'merci', 'au revoir', 'oui'], 0),
    Question('L\'arabe s\'écrit :', ['de gauche à droite', 'de droite à gauche', 'de haut en bas', 'au choix'], 1),
    Question('« شكرا » (shukran) signifie :', ['merci', 'pardon', 'non', 'bonsoir'], 0),
    Question('L\'alphabet arabe compte :', ['26 lettres', '28 lettres', '32 lettres', '22 lettres'], 1),
    Question('« كتاب » (kitāb) signifie :', ['livre', 'maison', 'école', 'stylo'], 0),
  ],
  'Chinois': [
    Question('« 你好 » (nǐ hǎo) signifie :', ['bonjour', 'merci', 'au revoir', 'oui'], 0),
    Question('Le mandarin compte :', ['2 tons', '4 tons principaux', '6 tons', '8 tons'], 1),
    Question('« 谢谢 » (xièxie) signifie :', ['merci', 'pardon', 'bonjour', 'non'], 0),
    Question('Le pinyin sert à :', ['noter la prononciation en alphabet latin', 'écrire les caractères', 'compter', 'traduire'], 0),
    Question('« 学校 » (xuéxiào) signifie :', ['école', 'maison', 'livre', 'ami'], 0),
  ],
  'autres': [
    Question('Le ndop est un tissu traditionnel :', ['des Grassfields (Ouest)', 'du littoral', 'du Grand Nord', 'de l\'Est'], 0),
    Question('Le Ngondo est la fête traditionnelle des :', ['Sawa', 'Bamoun', 'Peuls', 'Béti'], 0),
    Question('Le Nguon est célébré par les :', ['Bamoun', 'Douala', 'Bassa', 'Ewondo'], 0),
    Question('Les trois couleurs primaires (peinture) :', ['rouge, jaune, bleu', 'vert, orange, violet', 'noir, blanc, gris', 'rouge, vert, blanc'], 0),
    Question('Le Cameroun compte environ :', ['250 langues', '10 langues', '2 langues', '1 000 langues'], 0),
  ],
  'latin': [
    Question('« Rosa » appartient à la :', ['1re déclinaison', '2e déclinaison', '3e déclinaison', '4e déclinaison'], 0),
    Question('« Puer » signifie :', ['enfant', 'père', 'maison', 'ville'], 0),
    Question('Le cas du sujet est le :', ['nominatif', 'accusatif', 'génitif', 'datif'], 0),
  ],
};

List<Question> _poolFor(String subject, ProfileDef p, String? lv2) {
  switch (subject) {
    case 'maths':
      return p.level == 'bepc' ? _pools['maths_bepc']! : _pools['maths']!;
    case 'physique':
      return _pools['physique']!;
    case 'pct':
      return _pools['pct']!;
    case 'chimie':
      return _pools['chimie']!;
    case 'svt':
    case 'sciences':
      return _pools['svt']!;
    case 'philo':
      return _pools['philo']!;
    case 'litt':
      return _pools['litt']!;
    case 'francais':
    case 'langfr':
      return _pools['lettres']!;
    case 'latin':
      return _pools['latin']!;
    case 'anglais':
      return _pools['anglais']!;
    case 'lv2':
      return _pools[lv2 ?? 'Allemand']!;
    case 'histoire':
    case 'geo':
      return _pools['humaines']!;
    case 'ecm':
      return _pools['ecm']!;
    case 'info':
    case 'algo':
    case 'prog':
    case 'si':
    case 'maint':
    case 'reseau':
      return _pools['info']!;
  }
  return _pools['autres']!;
}

/// Quiz d'un chapitre (EF14) : 5 questions au plus.
List<Question> quizFor(String subject, String chapter, ProfileDef p, {String? lv2}) {
  final f = _flagship(subject, chapter);
  final list = f?.quiz ?? _poolFor(subject, p, lv2);
  return [for (final q in list.take(5)) q.withSubject(subject)];
}

/// Test de niveau initial (EF7) : 2 questions pour chacune des 3 matieres
/// les plus lourdes du profil.
List<Question> levelTestFor(ProfileDef p, {String? lv2}) {
  final subs = p.coefs.entries.where((e) => !subjectDefs[e.key]!.practical).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final out = <Question>[];
  for (final e in subs.take(3)) {
    final chapters = chaptersFor(e.key, p, lv2: lv2);
    final f = _flagship(e.key, chapters.first);
    final pool = f?.quiz ?? _poolFor(e.key, p, lv2);
    final h = stableHash('${p.key}${e.key}');
    final i0 = h % pool.length;
    final i1 = (i0 + 2) % pool.length;
    out.add(pool[i0].withSubject(e.key));
    out.add(pool[i1].withSubject(e.key));
  }
  return out;
}

/// Exercices du chapitre : sujet type (si disponible).
List<Exercise> exercisesFor(String subject, String chapter) {
  final f = _flagship(subject, chapter);
  return f == null ? const [] : [f.exercise];
}

// ---------------------------------------------------------------------------
// Gabarits (EF9) : variantes dont la reponse se verifie automatiquement
// ---------------------------------------------------------------------------

class Variant {
  const Variant(this.prompt, this.options, this.answer, this.solution, this.kind);
  final String prompt;
  final List<String> options;
  final int answer;
  final String solution;
  final String kind;
}

String _signed(int v) => v < 0 ? '− ${-v}' : '+ $v';

Variant? variantFor(String subject, String chapter, ProfileDef p, int seed) {
  if (subject != 'maths') return null;
  final r = math.Random(seed);
  final c = chapter.toLowerCase();
  if (c.contains('factoris') || c.contains('littéral')) {
    final a = 2 + r.nextInt(6), b = 1 + r.nextInt(9);
    final good = '(${a}x − $b)(${a}x + $b)';
    final opts = {good, '(${a}x − $b)²', '(${a * a}x − $b)(x + $b)', '(${a}x + $b)²'}.toList()..shuffle(r);
    return Variant('Factoriser ${a * a}x² − ${b * b}', opts, opts.indexOf(good),
        '${a * a}x² = (${a}x)² et ${b * b} = $b² : identité a² − b².', 'Gabarit · identité remarquable');
  }
  if (c.contains('limite')) {
    final a = 1 + r.nextInt(8), d = 1 + r.nextInt(4), b = r.nextInt(9) - 4, e = 1 + r.nextInt(9);
    String frac(int n, int m) {
      final g = _gcd(n, m);
      final nn = n ~/ g, mm = m ~/ g;
      return mm == 1 ? '$nn' : '$nn/$mm';
    }

    final good = frac(a, d);
    final cands = <String>{good, '$a', '0', '+∞', frac(d, a)};
    final opts = cands.take(4).toList()..shuffle(r);
    if (!opts.contains(good)) opts[0] = good;
    return Variant('lim (${a}x² ${_signed(b)}x + 1)/(${d}x² + $e) quand x → +∞', opts, opts.indexOf(good),
        'Quotient des termes de plus haut degré : ${a}x²/${d}x² = $good.', 'Gabarit · limite en l\'infini');
  }
  if (c.contains('suite')) {
    final u0 = 1 + r.nextInt(9), q = 2 + r.nextInt(6), n = 5 + r.nextInt(10);
    final good = '${u0 + n * q}';
    final opts = {good, '${u0 + (n - 1) * q}', '${u0 * q + n}', '${u0 + (n + 1) * q}'}.toList()..shuffle(r);
    return Variant('(uₙ) arithmétique : u₀ = $u0 et r = $q. Calculer u${_sub(n)}.', opts, opts.indexOf(good),
        'uₙ = u₀ + n·r = $u0 + $n × $q = $good.', 'Gabarit · suite arithmétique');
  }
  // equation du premier degre (par defaut)
  final x = r.nextInt(11) - 3, a = 2 + r.nextInt(6), cc = 1 + r.nextInt(a - 1), b = r.nextInt(15) - 7;
  final d = a * x + b - cc * x;
  final good = 'x = $x';
  final opts = {good, 'x = ${x + 1}', 'x = ${-x}', 'x = ${x + 2}'}.toList()..shuffle(r);
  return Variant('Résoudre ${a}x ${_signed(b)} = ${cc}x ${_signed(d)}', opts, opts.indexOf(good),
      '${a - cc}x = ${d - b}, donc $good.', 'Gabarit · équation du premier degré');
}

int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

String _sub(int n) {
  const s = ['₀', '₁', '₂', '₃', '₄', '₅', '₆', '₇', '₈', '₉'];
  return n.toString().split('').map((c) => s[int.parse(c)]).join();
}

// ---------------------------------------------------------------------------
// Annales (index des sujets par session, relies aux chapitres)
// ---------------------------------------------------------------------------

class AnnalePart {
  const AnnalePart(this.title, this.points, this.chapter);
  final String title;
  final int points;
  final String chapter;
}

class Annale {
  const Annale(this.id, this.subject, this.year, this.title, this.hours, this.parts);
  final String id;
  final String subject;
  final int year;
  final String title;
  final int hours;
  final List<AnnalePart> parts;
}

List<Annale> annalesFor(ProfileDef p, {String? lv2}) {
  final subs = p.coefs.entries.where((e) => !subjectDefs[e.key]!.practical).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final out = <Annale>[];
  for (final e in subs.take(6)) {
    final ch = chaptersFor(e.key, p, lv2: lv2);
    for (var y = 2024; y >= 2019; y--) {
      if ((stableHash('${p.key}${e.key}$y') % 5) == 0 && y != 2024) continue;
      final n = math.min(ch.length, 2 + stableHash('$y${e.key}') % 2);
      final start = stableHash('${e.key}$y') % ch.length;
      final parts = <AnnalePart>[];
      var total = 0;
      for (var i = 0; i < n; i++) {
        final pts = i == n - 1 ? 20 - total : (n == 2 ? 8 : 5 + stableHash('$i$y') % 3);
        total += pts;
        parts.add(AnnalePart(i == n - 1 && n > 2 ? 'Problème' : 'Exercice ${i + 1}', pts, ch[(start + i) % ch.length]));
      }
      out.add(Annale('${e.key}-$y', e.key, y, '${p.examName} $y', e.value >= 4 ? 4 : 3, parts));
    }
  }
  out.sort((a, b) => b.year != a.year ? b.year.compareTo(a.year) : p.coefs[b.subject]!.compareTo(p.coefs[a.subject]!));
  return out;
}
