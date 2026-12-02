# MboaPrépa IA

Application mobile Flutter de révision, conçue pour fonctionner hors ligne et
présenter des contenus de préparation au BEPC, au Probatoire et au Baccalauréat
(programmes MINESEC). L'application est en français. Le profil et la progression
sont enregistrés localement sur l'appareil.

## Prérequis

| Outil | Version requise ou configurée |
| --- | --- |
| Flutter | SDK stable ; version relevée dans l'environnement de travail : **3.50.1** |
| Dart | **>= 3.5.0 et < 4.0.0** (contrainte du projet ; version relevée : Dart 3.14.0) |
| Java JDK | **17** |
| Android Gradle Plugin | **9.3.1** (configuré dans `android/settings.gradle.kts`) |
| Gradle | **9.5.0** (téléchargé automatiquement par le wrapper Gradle) |
| Kotlin | **2.4.20** (configuré dans `android/settings.gradle.kts`) |
| Android SDK | Android SDK et outils de plateforme/compilation installés via Android Studio ; les niveaux SDK sont fournis par la version de Flutter utilisée |

Un téléphone Android avec le débogage USB activé ou un émulateur Android est
nécessaire pour lancer l'application. Le SDK Android doit être configuré dans
Flutter/Android Studio. Pour vérifier l'installation et repérer les éléments
manquants :

```bash
flutter doctor -v
flutter devices
```

Les versions des dépendances Dart/Flutter sont déclarées dans `pubspec.yaml` et
leurs versions résolues sont verrouillées dans `pubspec.lock`. Il faut conserver
ce fichier dans le dépôt et utiliser `flutter pub get` pour installer ces
dépendances.

## Installation et lancement

Depuis la racine du projet :

```bash
flutter pub get
flutter run
```

Après un clone, seuls les fichiers locaux générés ou les secrets ne sont pas
présents. `flutter pub get` recrée les dépendances Dart. Android Studio peut
créer `android/local.properties` pour indiquer le chemin du SDK Flutter. Le
débogage et la génération d'un APK debug ne nécessitent pas
`android/key.properties`.

Pour choisir un appareil ou un émulateur précis :

```bash
flutter devices
flutter run -d <device_id>
```

`flutter run` lance l'application en mode debug. Au premier lancement, Flutter
peut télécharger Gradle et les composants Android requis : une bonne connexion 
Internet est donc nécessaire pour préparer l'environnement. Les données de
l'application sont ensuite stockées localement.

## Vérifications et génération Android

Exécuter les tests et l'analyse statique :

```bash
flutter test
flutter analyze
```

Générer un APK Android de debug :

```bash
flutter build apk --debug
```

Générer un APK Android de release :

```bash
flutter build apk --release
```

La configuration de release attend un fichier local `android/key.properties`
et un keystore Android. Renseigner les propriétés attendues par
`android/app/build.gradle.kts` (`storeFile`, `storePassword`, `keyAlias` et
`keyPassword`) avant de créer une version signée. Ne pas publier ni committer le
keystore ou ses mots de passe. L'APK est généré dans
`build/app/outputs/flutter-apk/`.

## Structure du projet

- `lib/main.dart` : initialisation Flutter, localisation française et démarrage
  de l'application.
- `lib/features/` : écrans et parcours de l'application (accueil, révision,
  configuration, assistant, etc.).
- `lib/data/` : état local, contenus et programmes.
- `lib/core/` : thème, animations et composants partagés.
- `assets/` : polices, illustrations de marque et animations Lottie.
- `test/` : tests Flutter.
- `android/` : configuration de compilation Android et wrapper Gradle.

## Dépendances principales

Le projet utilise notamment :

- `flutter_animate`, `animations` et `lottie` pour les animations ;
- `shared_preferences` pour la persistance locale ;
- `path_provider` et `share_plus` pour l'accès aux fichiers et le partage ;
- `intl` et `flutter_localizations` pour la localisation française.

Les contraintes de versions exactes des dépendances se trouvent dans
`pubspec.yaml`.
