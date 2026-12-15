# Sécurité du dépôt : prévention des fuites de secrets

Le dépôt `KragWu/MuscleTracker` est public. Une clé d'API ou un mot de passe commité, même supprimé ensuite, reste dans l'historique et doit être considéré comme compromis. Ce document décrit les protections en place et leur limite. Il répond à l'issue #77.

## Couches de protection

| Couche | Où | Ce qu'elle fait | Limite |
|---|---|---|---|
| Hook `pre-commit` avec gitleaks | Poste du développeur | Bloque un commit contenant un secret détecté | Local : il faut l'installer ; `git commit --no-verify` le contourne |
| Protection à la poussée (GitHub) | Serveur GitHub | Bloque un push contenant un secret reconnu | À vérifier, voir ci-dessous |
| Analyse des secrets (GitHub) | Serveur GitHub | Crée une alerte sur les secrets déjà poussés | Réactive seulement, après publication |
| Fichier `.gitignore` | Poste du développeur | Empêche l'ajout de `.env`, `local-data/`, etc. | Ne couvre que les fichiers listés |

Aucune couche ne suffit seule. Le hook évite la plupart des erreurs, la protection serveur est la dernière barrière, et le `.gitignore` limite les fichiers à risque.

## Mise en place du hook (par développeur)

Prérequis : Python et `pre-commit` installés (`pip install pre-commit`, ou via votre gestionnaire de paquets).

```bash
pre-commit install
```

La commande s'exécute une fois par clone. Ensuite, chaque `git commit` lance gitleaks sur les fichiers ajoutés.

Pour analyser tout le dépôt à la demande :

```bash
pre-commit run --all-files
```

La configuration est dans `.pre-commit-config.yaml`, avec une version de gitleaks figée (`rev`). Elle se met à jour par une modification versionnée, relue en revue de code.

## Que faire si le hook bloque un commit

1. **Ne pas contourner le hook** avec `--no-verify`.
2. Retirer le secret du fichier, et remplacer la valeur par une variable d'environnement (voir `.env.example`).
3. Si le faux positif est avéré (une chaîne qui ressemble à un secret mais n'en est pas), ajouter une exception ciblée dans un fichier `.gitleaks.toml`, en la justifiant dans la revue de code. Ne jamais désactiver la règle entière.
4. **Si le secret a déjà été poussé**, il faut considérer la clé comme compromise : la révoquer chez le fournisseur, en générer une nouvelle, puis signaler l'incident selon `SECURITY.md`. Supprimer le fichier dans un commit suivant ne suffit pas, l'historique le conserve.

## Vérification des protections GitHub

Constat du moment (à mettre à jour) :

- Signalement privé des vulnérabilités : activé.
- Analyse des secrets : activée.
- Protection à la poussée : activée dans les réglages, mais un test avec une fausse clé au format AWS n'a **pas été bloqué** depuis le compte administrateur du dépôt, sur trois tentatives. La cause n'est pas établie.

Tant que ce point n'est pas éclairci, le hook local est la seule protection avant publication.
