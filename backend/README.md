# backend

API de MuscleTracker : **Kotlin**, **Spring Boot MVC** (threads virtuels), **PostgreSQL** avec **Spring Data JDBC**, en **architecture hexagonale** et **monolithe modulaire**.

Le squelette ne contient pour l'instant que l'application, son point de santé et les tests d'architecture. La persistance et la sécurité sont ajoutées par les issues qui en ont besoin ; chaque module métier (`catalog`, `users`, `strength`) est créé quand sa première issue démarre.

## Prérequis

Un **JDK 25** seulement. Il n'est pas nécessaire d'installer Gradle ni Maven : le wrapper (`./gradlew`) télécharge la version de Gradle fixée par le projet à la première exécution, ce qui garantit la même version sur tous les postes et en intégration continue.

[vfox](https://vfox.dev) est un confort de développement, pas un prérequis du projet : il sert à installer le JDK (`vfox install java@25`). Un Gradle installé avec vfox n'est utile que pour recréer le wrapper (`gradle wrapper`) ou pour dépanner (voir ci-dessous).

## Commandes

À lancer depuis `backend/` (sous Windows, `gradlew.bat` remplace `./gradlew`).

| Commande | Effet |
|---|---|
| `./gradlew build` | Compile, lint, teste et assemble : la commande de référence |
| `./gradlew test` | Lance les tests et produit le rapport JaCoCo (`build/reports/jacoco`) |
| `./gradlew check` | Tests, ktlint et detekt, sans assemblage |
| `./gradlew ktlintCheck` | Vérifie le style avec ktlint |
| `./gradlew ktlintFormat` | Corrige le style automatiquement |
| `./gradlew detekt` | Analyse statique avec detekt |
| `./gradlew bootRun` | Démarre l'application sur le port 8080 |

Point de santé : `GET http://localhost:8080/actuator/health` renvoie `200` et `{"status":"UP"}`.

## Dépannage

Le premier lancement de `./gradlew` télécharge Gradle. Sur un poste où un antivirus ou un proxy intercepte le HTTPS, cela peut échouer :

- `PKIX path building failed` : le JDK ne fait pas confiance au certificat présenté. Sous Windows, relancer avec `JAVA_OPTS="-Djavax.net.ssl.trustStoreType=Windows-ROOT"` pour utiliser le magasin de certificats du système.
- `Downloading ... failed: timeout (10000ms)` : le téléchargement est trop lent pour le délai du wrapper (`networkTimeout` dans `gradle/wrapper/gradle-wrapper.properties`). Relancer, ou utiliser un Gradle 9.9.4 déjà installé (par exemple avec vfox) à la place du wrapper pour cette première fois.

## Organisation

- Package racine : `fr.kragwu.muscletracker`.
- Chaque module métier aura trois sous-packages : `domain`, `application`, `adapter`.
- Les frontières sont vérifiées par ArchUnit (`src/test/.../architecture`) : le domaine ne dépend ni de Spring ni des adaptateurs, et la couche application ne dépend pas des adaptateurs. Un test sur des classes fautives (`architecture/fixtures`) prouve que la règle échoue quand elle est violée.
- Configuration detekt : `config/detekt/detekt.yml`.

## Décisions associées

[ADR-0004](../docs/adr/0004-kotlin-et-spring-boot-mvc.md), [ADR-0005](../docs/adr/0005-architecture-hexagonale-en-monolithe-modulaire.md), [ADR-0006](../docs/adr/0006-postgresql-et-spring-data-jdbc.md), [ADR-0010](../docs/adr/0010-strategie-de-test.md), [ADR-0011](../docs/adr/0011-modules-et-vocabulaire-metier.md), [ADR-0013](../docs/adr/0013-gradle-et-outils-de-qualite-du-back-end.md).
