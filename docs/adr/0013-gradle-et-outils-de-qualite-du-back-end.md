# ADR-0013 : Gradle (Kotlin DSL) et outils de qualité du back-end

- **Statut** : Acceptée
- **Date** : 2026-12-23

## Contexte

L'issue #68 génère le squelette du back-end (ADR-0004, ADR-0005, ADR-0010). Il faut choisir l'outil de build, l'analyse statique et le formatage Kotlin, et fixer les versions de départ. Le développeur est seul, travaille en TDD et veut qu'un poste avec Java et rien d'autre suffise à compiler et tester.

## Options étudiées

**Outil de build**
1. **Gradle (Kotlin DSL)** : scripts de build en Kotlin, le langage du projet, avec complétion et vérification à la compilation. Support de première classe de Kotlin et de Spring Boot, builds incrémentaux et cache. Inconvénient : courbe d'apprentissage et démarrage plus lent que Maven.
2. **Maven** : modèle déclaratif simple et très répandu, que le développeur connaît déjà. Inconvénient : XML verbeux, personnalisation moins souple, compilation Kotlin moins naturelle (plugin à configurer).

**Formatage et analyse statique**
1. **ktlint** : formatage et style, corrige automatiquement (`ktlintFormat`), très peu de configuration.
2. **detekt** : qualité structurelle (complexité, longueur, code smells), signale sans corriger, configurable.
3. **Les deux** : ktlint pour la forme, detekt pour la structure.

## Décision

- **Gradle avec Kotlin DSL**, lancé par le **wrapper** (`./gradlew`) : le seul prérequis est un JDK, Gradle est téléchargé à la première exécution. Le projet cible **Java 25** (LTS) via une toolchain, **Kotlin 2.4**, **Spring Boot 4.2** et **Gradle 9.9**, les dernières versions stables compatibles au 2026-12-23. En local, ces outils sont installés avec vfox.
- **ktlint et detekt ensemble**, car ils sont complémentaires. Le développeur a d'abord retenu ktlint seul, puis a ajouté detekt avant le début de l'implémentation.
- **ktlint** est lancé par des tâches `JavaExec` qui exécutent son jar autonome (`ktlint-cli`), et non par le plugin Gradle `ktlint-gradle`. Ce plugin échoue avec Kotlin 2.4 (« Extensions storage is not registered »), y compris en version 14.2.0 et 15.0.1, même sous Java 21. Les tâches s'appellent `ktlintCheck` et `ktlintFormat`, comme avec le plugin, et `check` dépend de `ktlintCheck`.
- **detekt 2.0 (alpha)** : la version stable 1.23 est construite pour Kotlin 2.0 et ne convient pas à Kotlin 2.4. On accepte une version alpha, sans configuration lourde au départ (règles par défaut dans `config/detekt/detekt.yml`).
- **Tests** : JUnit Jupiter dans la version 6 fournie par Spring Boot 4 (l'issue mentionnait JUnit 5), MockK, AssertJ, ArchUnit et JaCoCo (rapport, sans seuil). Les dépendances de persistance et de sécurité sont ajoutées par les issues qui en ont besoin.
- **Compilation stricte** : les avertissements du compilateur Kotlin sont des erreurs.

## Conséquences

- Un poste avec Java 25 compile, teste et lint avec `./gradlew build`.
- Les scripts de build sont en Kotlin et se refactorent avec le reste du code.
- Le plugin ktlint est remplacé par deux tâches maintenues dans `build.gradle.kts` : à réexaminer quand `ktlint-gradle` supportera Kotlin 2.4.
- detekt 2.0 étant en alpha, ses règles et son nom de plugin peuvent changer : à réexaminer à la sortie de la version stable.
- Le build Gradle est plus lent à froid que Maven ; le cache et le démon compensent ensuite.
- Spring Initializr était indisponible (erreur 500) au moment de la génération : le projet a été écrit à la main avec les versions de la plateforme Spring Boot 4.2.1.

## Pour aller plus loin

- ADR-0004 (Kotlin et Spring Boot), ADR-0005 (architecture), ADR-0010 (stratégie de test).
- Documentation Gradle et Spring Boot, consultées le 2026-12-23.
