# Feuille de route

> **Statut : mise à jour le 2026-12-04.** Le suivi précis des tâches est dans les **issues GitHub** et le projet « Muscle Tracker Project » ; cette page ne donne que la vue d'ensemble. Les dates ne sont pas fixées : la progression se mesure en jalons.

## Jalons du MVP

| Jalon | Contenu | Détail |
|---|---|---|
| `v0.1.0 - Fondations` | Squelettes back-end et PWA, contrat OpenAPI, pile locale, intégration continue, contrôles locaux | [Lot 1](backlog/lot-01-fondations.md) |
| `v0.2.0 - Bibliothèque d'exercices` | Catalogue prédéfini, consultation, filtres, traductions | [Lot 2](backlog/lot-02-bibliotheque-d-exercices.md) |
| `v0.3.0 - Identité utilisateur` | Connexion, utilisateur interne, profil, protection de l'API et du catalogue | [Lot 3](backlog/lot-03-gestion-utilisateur.md) |
| `v0.4.0 - Préparer une séance` | Créer une séance, choisir les exercices avec leurs **cibles** (séries, répétitions, charge), dupliquer | [Lot 4](backlog/lot-04-preparer-une-seance.md) |
| `v0.5.0 - Suivi de séance` | Saisir les séries réalisées, afficher les **dernières valeurs connues** | [Lot 5](backlog/lot-05-suivre-une-seance.md) |
| `v0.6.0 - Historique` | Consulter les séances passées | [Lot 6](backlog/lot-06-historique.md) |
| `v1.0.0 - MVP` | Export et suppression de compte, politique de confidentialité définitive, déploiement | [Lot 7](backlog/lot-07-droits-et-mise-en-production.md) |

## Après le MVP (sans ordre figé)

| Chantier | Idée | Note |
|---|---|---|
| Programmes d'entraînement | Suite de séances dans le temps avec objectifs et annulation de séance | [Programme multidisciplinaire](analyses/2026-11-programme-multidisciplinaire.md) |
| Séances d'endurance | Import de fichiers de montres (FIT, puis GPX et TCX) pour course, vélo, natation | [Import des données de montres](analyses/2026-11-import-donnees-montres.md) |
| Programme multidisciplinaire | Mélanger musculation et endurance dans un programme | idem |
| Analyses et progression | Graphiques de tendance ; fenêtre d'analyse paramétrable | [Modèle économique](analyses/2026-11-modele-economique.md) |
| Fonctionnement hors ligne | Saisie de séance sans réseau, puis synchronisation | ADR à rédiger |
| Supersets et minuteur | Blocs d'exercices enchaînés, minuteur de travail et de repos avec bips : PWA au mieux (écran allumé), bips écran verrouillé avec Flutter | [Supersets et minuteur](analyses/2026-11-supersets-et-minuteur.md) |
| Client Flutter | Enregistrement GPS en direct, bips de minuteur écran verrouillé, meilleur hors ligne | [ADR-0002](adr/0002-pwa-puis-client-flutter.md) |
| Interface en anglais | Seconde langue de l'interface ; le sélecteur de langue, masqué tant que seul le français existe, apparaîtra alors | [Revue v0.3.0](backlog/revue-2026-12-04-v0.3.0.md) |
| Interface d'administration | Saisie des exercices sans passer par les fichiers | Après le catalogue de départ |
| Attributs d'exercice supplémentaires | Type de mouvement (poussée, tirage), exercice unilatéral, niveau de difficulté : écartés du catalogue de départ, ajout peu coûteux plus tard | [Revue v0.2.0](backlog/revue-2026-11-26-v0.2.0.md) |
| Modèle économique | Offre gratuite et payante, **à décider avec de vrais usages** | [Modèle économique](analyses/2026-11-modele-economique.md) |

## Vocabulaire

Voir le [glossaire](glossaire.md). En particulier, « programme » désigne une suite de séances dans le temps, et non le plan d'une séance.
