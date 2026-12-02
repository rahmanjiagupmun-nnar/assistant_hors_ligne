import 'package:flutter/widgets.dart';

import '../core/theme/icons.dart';

/// Cartographie des profils (document d'analyse, tableaux 3.1 a 3.3).
/// Sources : arrete n°239/23/MINESEC (premier cycle) et n°92/22/MINESEC
/// (second cycle). Donnees de demonstration pour les niveaux de maitrise.

enum Exam { bepc, probatoire, bac }

extension ExamX on Exam {
  String get label => switch (this) {
        Exam.bepc => 'BEPC',
        Exam.probatoire => 'Probatoire',
        Exam.bac => 'Baccalauréat',
      };

  String get classLabel => switch (this) {
        Exam.bepc => 'Classe de 3e · tronc commun',
        Exam.probatoire => 'Classe de Première',
        Exam.bac => 'Classe de Terminale',
      };
}

const series = ['C', 'D', 'TI', 'A4'];

const seriesDescription = {
  'C': 'Mathématiques et sciences physiques',
  'D': 'Mathématiques et sciences de la vie',
  'TI': 'Technologies de l\'information',
  'A4': 'Lettres, langues et philosophie',
};

const lv2Options = ['Allemand', 'Espagnol', 'Arabe', 'Chinois'];

enum Category { sciences, langues, humaines, arts, pratiques }

extension CategoryX on Category {
  String get label => switch (this) {
        Category.sciences => 'Sciences et technologies',
        Category.langues => 'Langues et littératures',
        Category.humaines => 'Sciences humaines',
        Category.arts => 'Arts et cultures nationales',
        Category.pratiques => 'Épreuves pratiques',
      };
}

class SubjectDef {
  const SubjectDef(this.id, this.name, this.short, this.icon, this.category, {this.practical = false});
  final String id;
  final String name;
  final String short;
  final IconData icon;
  final Category category;

  /// Epreuve pratique : pas de module de l'assistant.
  final bool practical;
}

const subjectDefs = <String, SubjectDef>{
  'maths': SubjectDef('maths', 'Mathématiques', 'Maths', I.maths, Category.sciences),
  'physique': SubjectDef('physique', 'Physique', 'Physique', I.physics, Category.sciences),
  'chimie': SubjectDef('chimie', 'Chimie', 'Chimie', I.chemistry, Category.sciences),
  'pct': SubjectDef('pct', 'Physique-Chimie-Technologie', 'PCT', I.physics, Category.sciences),
  'svt': SubjectDef('svt', 'SVTEEHB', 'SVT', I.biology, Category.sciences),
  'sciences': SubjectDef('sciences', 'Sciences', 'Sciences', I.biology, Category.sciences),
  'info': SubjectDef('info', 'Informatique', 'Info', I.computer, Category.sciences),
  'algo': SubjectDef('algo', 'Algorithmique et programmation', 'Algo', I.code, Category.sciences),
  'prog': SubjectDef('prog', 'Programmation', 'Prog.', I.code, Category.sciences),
  'si': SubjectDef('si', 'Systèmes d\'information', 'SI', I.database, Category.sciences),
  'maint': SubjectDef('maint', 'Maintenance et multimédia', 'Maintenance', I.wrench, Category.sciences),
  'reseau': SubjectDef('reseau', 'Réseau, Internet et sécurité', 'Réseaux', I.network, Category.sciences),
  'francais': SubjectDef('francais', 'Français', 'Français', I.language, Category.langues),
  'langfr': SubjectDef('langfr', 'Langue française', 'Français', I.language, Category.langues),
  'litt': SubjectDef('litt', 'Littérature', 'Littérature', I.literature, Category.langues),
  'anglais': SubjectDef('anglais', 'Anglais', 'Anglais', I.english, Category.langues),
  'lv2': SubjectDef('lv2', 'Langue vivante II', 'LV II', I.speech, Category.langues),
  'latin': SubjectDef('latin', 'Lettres classiques', 'Latin/grec', I.classics, Category.langues),
  'philo': SubjectDef('philo', 'Philosophie', 'Philo', I.philosophy, Category.humaines),
  'histoire': SubjectDef('histoire', 'Histoire', 'Histoire', I.history, Category.humaines),
  'geo': SubjectDef('geo', 'Géographie', 'Géo', I.geography, Category.humaines),
  'ecm': SubjectDef('ecm', 'ECM', 'ECM', I.civics, Category.humaines),
  'cultures': SubjectDef('cultures', 'Cultures nationales', 'Cultures', I.culture, Category.arts),
  'langnat': SubjectDef('langnat', 'Langues nationales', 'Langues nat.', I.mic, Category.arts),
  'arts': SubjectDef('arts', 'Éducation artistique', 'Arts', I.arts, Category.arts),
  'eps': SubjectDef('eps', 'EPS', 'EPS', I.sport, Category.pratiques, practical: true),
  'tm': SubjectDef('tm', 'Travail manuel', 'TM', I.craft, Category.pratiques, practical: true),
};

const subjectLongNames = {
  'svt': 'Sciences de la vie et de la Terre, éducation à l\'environnement, hygiène et biotechnologie',
  'ecm': 'Éducation à la citoyenneté et à la morale',
  'eps': 'Éducation physique et sportive',
  'pct': 'Physique, chimie et technologie',
};

/// Profil = examen (+ serie). Cle : BEPC, 1C, 1D, 1TI, 1A4, TC, TD, TTI, TA4.
class ProfileDef {
  const ProfileDef(this.key, this.exam, this.serie, this.coefs);
  final String key;
  final Exam exam;
  final String? serie;
  final Map<String, int> coefs;

  int get total => coefs.values.fold(0, (a, b) => a + b);

  String get level => switch (exam) {
        Exam.bepc => 'bepc',
        Exam.probatoire => '1re',
        Exam.bac => 'tle',
      };

  /// « Terminale C », « Première A4 », « BEPC (3e) ».
  String get label => switch (exam) {
        Exam.bepc => 'BEPC · 3e',
        Exam.probatoire => 'Première $serie',
        Exam.bac => 'Terminale $serie',
      };

  String get short => switch (exam) {
        Exam.bepc => 'BEPC',
        Exam.probatoire => '1re $serie',
        Exam.bac => 'Tle $serie',
      };

  String get examName => switch (exam) {
        Exam.bepc => 'BEPC',
        Exam.probatoire => 'Probatoire $serie',
        Exam.bac => 'Bac $serie',
      };

  bool get hasLv2 => coefs.containsKey('lv2');
}

const profiles = <String, ProfileDef>{
  // Tableau 3.2 : BEPC, tronc commun (total 32)
  'BEPC': ProfileDef('BEPC', Exam.bepc, null, {
    'maths': 4, 'francais': 4, 'anglais': 3, 'pct': 2, 'svt': 2, 'info': 2, 'lv2': 2,
    'histoire': 2, 'geo': 2, 'ecm': 2, 'eps': 2, 'latin': 1, 'arts': 1, 'cultures': 1, 'langnat': 1, 'tm': 1,
  }),
  // Tableau 3.3 : second cycle
  '1C': ProfileDef('1C', Exam.probatoire, 'C', {
    'maths': 6, 'physique': 4, 'anglais': 3, 'chimie': 2, 'svt': 2, 'info': 2, 'litt': 2, 'histoire': 2,
    'eps': 2, 'langfr': 1, 'philo': 1, 'ecm': 1, 'tm': 1,
  }),
  '1D': ProfileDef('1D', Exam.probatoire, 'D', {
    'svt': 6, 'maths': 4, 'anglais': 3, 'physique': 2, 'chimie': 2, 'info': 2, 'litt': 2, 'philo': 2,
    'histoire': 2, 'eps': 2, 'langfr': 1, 'ecm': 1, 'tm': 1,
  }),
  '1TI': ProfileDef('1TI', Exam.probatoire, 'TI', {
    'maths': 4, 'algo': 3, 'si': 3, 'francais': 3, 'anglais': 3, 'physique': 2, 'svt': 2, 'maint': 2,
    'histoire': 2, 'ecm': 2, 'eps': 2, 'chimie': 1, 'philo': 1, 'tm': 1, 'cultures': 1,
  }),
  '1A4': ProfileDef('1A4', Exam.probatoire, 'A4', {
    'anglais': 4, 'litt': 3, 'lv2': 3, 'maths': 2, 'info': 2, 'langfr': 2, 'philo': 2, 'histoire': 2,
    'geo': 2, 'ecm': 2, 'eps': 2, 'sciences': 1, 'tm': 1, 'cultures': 1, 'langnat': 1, 'arts': 1,
  }),
  'TC': ProfileDef('TC', Exam.bac, 'C', {
    'maths': 7, 'physique': 4, 'info': 4, 'anglais': 3, 'chimie': 2, 'svt': 2, 'litt': 2, 'philo': 2,
    'geo': 2, 'eps': 2, 'langfr': 1, 'ecm': 1, 'tm': 1,
  }),
  'TD': ProfileDef('TD', Exam.bac, 'D', {
    'svt': 6, 'maths': 4, 'physique': 3, 'anglais': 3, 'chimie': 2, 'info': 2, 'litt': 2, 'philo': 2,
    'geo': 2, 'eps': 2, 'langfr': 1, 'ecm': 1, 'tm': 1,
  }),
  'TTI': ProfileDef('TTI', Exam.bac, 'TI', {
    'maths': 4, 'prog': 3, 'si': 3, 'francais': 3, 'anglais': 3, 'physique': 2, 'chimie': 2, 'svt': 2,
    'reseau': 2, 'philo': 2, 'geo': 2, 'ecm': 2, 'eps': 2, 'tm': 1,
  }),
  'TA4': ProfileDef('TA4', Exam.bac, 'A4', {
    'philo': 4, 'anglais': 4, 'litt': 3, 'lv2': 3, 'maths': 2, 'info': 2, 'langfr': 2, 'histoire': 2,
    'geo': 2, 'ecm': 2, 'eps': 2, 'sciences': 1, 'tm': 1, 'cultures': 1, 'langnat': 1, 'arts': 1,
  }),
};

String profileKeyFor(Exam exam, String? serie) {
  switch (exam) {
    case Exam.bepc:
      return 'BEPC';
    case Exam.probatoire:
      return '1${serie ?? 'C'}';
    case Exam.bac:
      return 'T${serie ?? 'C'}';
  }
}

/// Chapitres du programme par matiere et par niveau (extraits de demonstration).
List<String> chaptersFor(String subjectId, ProfileDef p, {String? lv2}) {
  final lvl = p.level;
  final s = p.serie;
  switch (subjectId) {
    case 'maths':
      if (lvl == 'bepc') {
        return const [
          'Calcul littéral et factorisation',
          'Équations et inéquations du premier degré',
          'Systèmes de deux équations',
          'Théorème de Thalès',
          'Trigonométrie dans le triangle rectangle',
          'Statistiques',
          'Vecteurs et repérage',
          'Solides de l\'espace',
        ];
      }
      if (lvl == '1re') {
        if (s == 'A4') return const ['Équations et inéquations', 'Fonctions de référence', 'Suites numériques', 'Statistiques'];
        if (s == 'C') {
          return const ['Généralités sur les fonctions', 'Limites et dérivation', 'Trigonométrie', 'Barycentre', 'Produit scalaire', 'Suites numériques', 'Dénombrement'];
        }
        return const ['Généralités sur les fonctions', 'Dérivation', 'Trigonométrie', 'Suites numériques', 'Statistiques', 'Dénombrement'];
      }
      if (s == 'A4') return const ['Fonctions polynômes et rationnelles', 'Suites arithmétiques et géométriques', 'Dénombrement', 'Probabilités', 'Statistiques'];
      if (s == 'C') {
        return const [
          'Limites et continuité',
          'Dérivabilité et étude de fonctions',
          'Logarithme et exponentielle',
          'Suites numériques',
          'Nombres complexes',
          'Calcul intégral',
          'Équations différentielles',
          'Arithmétique',
          'Probabilités',
        ];
      }
      return const [
        'Limites et continuité',
        'Dérivabilité et étude de fonctions',
        'Logarithme et exponentielle',
        'Suites numériques',
        'Nombres complexes',
        'Calcul intégral',
        'Probabilités',
        'Statistiques à deux variables',
      ];
    case 'physique':
      if (lvl == '1re') return const ['Travail et puissance', 'Énergie cinétique', 'Champ électrostatique', 'Lentilles minces', 'Circuits électriques'];
      return const ['Cinématique du point', 'Lois de Newton', 'Mouvements dans les champs', 'Oscillations mécaniques', 'Oscillateurs électriques', 'Ondes et lumière', 'Physique nucléaire'];
    case 'pct':
      return const ['Forces et équilibre', 'Électricité : loi d\'Ohm', 'Réactions chimiques', 'Lumière et lentilles', 'Énergie et puissance'];
    case 'chimie':
      if (lvl == '1re') return const ['Hydrocarbures', 'Oxydoréduction', 'Électrolyse', 'Composés oxygénés'];
      return const ['Alcools', 'Acides carboxyliques et dérivés', 'Amines', 'Cinétique chimique', 'Acides et bases : pH', 'Dosages acido-basiques'];
    case 'svt':
      if (lvl == 'bepc') return const ['Reproduction humaine', 'Nutrition et santé', 'Immunologie', 'Protection de l\'environnement'];
      if (lvl == '1re') return const ['Biologie cellulaire', 'Nutrition des plantes', 'Écologie', 'Roches et minéraux'];
      return const ['Génétique : méiose et brassage', 'Hérédité humaine', 'Immunologie', 'Système nerveux', 'Reproduction', 'Géologie et tectonique'];
    case 'sciences':
      return const ['Santé et hygiène', 'Génétique et société', 'Environnement'];
    case 'info':
      if (lvl == 'bepc') return const ['Architecture de l\'ordinateur', 'Initiation à l\'algorithmique', 'Tableur et traitement de texte', 'Internet et sécurité'];
      if (s == 'A4') return const ['Outils bureautiques', 'Culture numérique', 'Internet et réseaux sociaux'];
      return const ['Algorithmique', 'Programmation', 'Bases de données', 'Réseaux informatiques', 'Tableur'];
    case 'algo':
      return const ['Structures de contrôle', 'Tableaux et chaînes', 'Fonctions et procédures', 'Fichiers'];
    case 'prog':
      return const ['Programmation modulaire', 'Récursivité', 'Tris et recherches', 'Programmation orientée objet'];
    case 'si':
      return const ['Méthode Merise : MCD', 'Modèle relationnel', 'Langage SQL', 'Gestion de projet'];
    case 'maint':
      return const ['Composants matériels', 'Diagnostic et dépannage', 'Multimédia'];
    case 'reseau':
      return const ['Modèles OSI et TCP/IP', 'Adressage IP', 'Sécurité informatique'];
    case 'francais':
      if (lvl == 'bepc') return const ['Compréhension de texte', 'Grammaire', 'Conjugaison', 'Expression écrite'];
      return const ['Résumé de texte', 'Contraction et synthèse', 'Grammaire et syntaxe', 'Vocabulaire'];
    case 'langfr':
      return const ['Résumé de texte', 'Grammaire et syntaxe', 'Vocabulaire'];
    case 'litt':
      return const ['Commentaire composé', 'Dissertation littéraire', 'Le roman africain', 'La poésie de la négritude', 'Le théâtre'];
    case 'anglais':
      if (lvl == 'bepc') return const ['Reading comprehension', 'Grammar', 'Vocabulary', 'Guided writing'];
      return const ['Reading comprehension', 'Grammar and structures', 'Essay writing', 'Vocabulary in context'];
    case 'lv2':
      return const ['Compréhension écrite', 'Grammaire', 'Expression écrite', 'Civilisation'];
    case 'latin':
      return const ['Déclinaisons', 'Vocabulaire de base', 'Version'];
    case 'philo':
      if (lvl == '1re') return const ['Qu\'est-ce que la philosophie ?', 'La logique', 'La pensée africaine'];
      if (s == 'A4') {
        return const ['La conscience', 'L\'inconscient', 'La liberté', 'Autrui', 'Le langage', 'Le travail', 'L\'art', 'La science', 'L\'État et la justice', 'La religion'];
      }
      return const ['La conscience', 'L\'inconscient', 'La liberté', 'Autrui', 'Le travail', 'La science', 'L\'État et la justice'];
    case 'histoire':
      if (lvl == 'bepc') return const ['Le Cameroun sous tutelle', 'Les guerres mondiales', 'La décolonisation en Afrique'];
      return const ['Le monde après 1945', 'La guerre froide', 'Les indépendances africaines', 'Le Cameroun depuis 1960'];
    case 'geo':
      if (lvl == 'bepc') return const ['Milieux naturels du Cameroun', 'Population et urbanisation', 'Activités économiques'];
      return const ['La mondialisation', 'Les grandes puissances', 'L\'économie du Cameroun', 'Développement durable'];
    case 'ecm':
      return const ['Institutions de la République', 'Droits et devoirs du citoyen', 'Démocratie et bonne gouvernance'];
    case 'cultures':
      return const ['Diversité culturelle du Cameroun', 'Patrimoine'];
    case 'langnat':
      return const ['Phonétique', 'Expression orale'];
    case 'arts':
      return const ['Arts plastiques', 'Histoire des arts'];
    case 'eps':
      return const ['Endurance', 'Sports collectifs'];
    case 'tm':
      return const ['Activités pratiques', 'Projet de réalisation'];
  }
  return const ['Chapitre 1'];
}

/// Nom affiche (la LV II prend le nom de la langue choisie).
String subjectName(String id, {String? lv2}) {
  if (id == 'lv2' && lv2 != null) return '$lv2 (LV II)';
  return subjectDefs[id]!.name;
}

/// Petit hachage stable (niveaux de demonstration reproductibles).
int stableHash(String s) {
  var h = 2166136261;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 16777619) & 0x7fffffff;
  }
  return h;
}
