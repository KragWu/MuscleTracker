# Développement local

Ce document décrit la pile locale de MuscleTracker : la base applicative PostgreSQL et la pile d'authentification Supabase. Le choix du moteur de conteneurs est consigné dans l'[ADR-0012](adr/0012-moteur-de-conteneurs-et-pile-locale.md).

## Vue d'ensemble

```mermaid
flowchart LR
    subgraph Windows
        APP[Back-end / PWA]
    end
    subgraph VM["VM Podman « supabase » (WSL)"]
        PG[(PostgreSQL applicatif<br/>port 54340)]
        AUTH[Supabase Auth<br/>API : port 54321]
        DB[(PostgreSQL Supabase<br/>port 54322)]
        AUTH --> DB
    end
    APP -->|JDBC| PG
    APP -->|JWT| AUTH
```

- **Base applicative** : `compose.yaml`, PostgreSQL 17.5, volume nommé `muscletracker-db`.
- **Authentification** : `supabase start`, avec seulement la base et le service d'authentification. Les autres services sont exclus (voir ci-dessous).
- **Les deux tournent dans la VM `supabase`**, pas dans la machine Podman par défaut. Les données restent ainsi sur le disque Linux de la VM.

## Prérequis

- Windows 11 avec **Podman** installé (`podman --version`).
- Une VM Podman dédiée. Création (une seule fois) :

  ```powershell
  podman machine init supabase --cpus 2 --memory 3072 --disk-size 30 --now
  ```

  Pour arrêter ou redémarrer la VM : `podman machine stop supabase` puis `podman machine start supabase`.

- Dans la VM, la CLI Supabase et `podman-compose`. Installation (une seule fois) :

  ```bash
  podman machine ssh supabase 'mkdir -p ~/.local/bin && cd /tmp && \
    curl -sSL -o supabase.tgz https://github.com/supabase/cli/releases/download/v3.6.0/supabase_linux_amd64.tar.gz && \
    tar -xzf supabase.tgz supabase && install -m 755 supabase ~/.local/bin/supabase && \
    python3 -m ensurepip --user && python3 -m pip install --user podman-compose'
  ```

## Copier la configuration dans la VM

La VM ne partage pas le répertoire du projet. Après toute modification de `supabase/` ou de `compose.yaml`, il faut les recopier :

```bash
tar -cf - supabase | podman machine ssh supabase 'mkdir -p ~/muscletracker && tar -C ~/muscletracker -xf -'
cat compose.yaml | podman machine ssh supabase 'cat > ~/muscletracker/compose.yaml'
```

## Démarrer

Base applicative :

```bash
podman machine ssh supabase 'cd ~/muscletracker && ~/.local/bin/podman-compose up -d'
```

Pile d'authentification :

```bash
podman machine ssh supabase 'cd ~/muscletracker && SUPABASE_EXPERIMENTAL_STACK_ENABLED=1 ~/.local/bin/supabase start --runtime podman --exclude realtime,storage,functions,studio,analytics,pooler,mail,rest'
```

Vérification :

```bash
scripts/verifier-pile-locale.sh
```

Le script contrôle la VM, la base applicative (conteneur `healthy`, port `54340`) et l'authentification (santé en `200`, création puis connexion d'un compte de test). Il supprime le compte de test à la fin et renvoie un code non nul en cas d'échec. Le service d'authentification se lance à la première requête.

## Arrêter sans perdre les données

```bash
podman machine ssh supabase 'cd ~/muscletracker && SUPABASE_EXPERIMENTAL_STACK_ENABLED=1 ~/.local/bin/supabase stop'
podman machine ssh supabase 'cd ~/muscletracker && ~/.local/bin/podman-compose stop'
```

Les comptes créés et les données de la base sont conservés. Vérifié dans la VM `supabase`, après un arrêt de la pile, de la base applicative puis de la VM : un compte de test se connecte encore et une ligne de la base applicative est toujours présente.

## Réinitialiser (efface les données)

Pile d'authentification (comptes, données Supabase, téléversements Storage) :

```bash
podman machine ssh supabase 'cd ~/muscletracker && SUPABASE_EXPERIMENTAL_STACK_ENABLED=1 ~/.local/bin/supabase stack destroy --yes'
```

Base applicative :

```bash
podman machine ssh supabase 'cd ~/muscletracker && ~/.local/bin/podman-compose down -v'
```

Vérifié dans la VM `supabase` : après `stack destroy`, la connexion avec un compte existant renvoie `Invalid login credentials` ; après `podman-compose down -v`, le volume `muscletracker-db` est supprimé et la table de test n'existe plus au redémarrage.

## Ressources

- La VM `supabase` est limitée à 2 processeurs et 3 Go de RAM. Une mesure avec la base et l'authentification actives montre environ 1,2 Go utilisés.
- Le disque virtuel de la VM est de 30 Go. C'est un maximum : le disque ne consomme que ce qui est écrit (environ 1,8 Go mesurés avec la pile et la base actives). Podman ne permet pas de réduire un disque existant : il faut recréer la VM, ce qui supprime sa pile et ses données.
- La pile est lancée sans `realtime`, `storage`, `functions`, `studio`, `analytics`, `pooler`, `mail` et `rest`, qui ne sont pas nécessaires au MVP.

## Limites connues

- **Commande expérimentale** : `supabase stack` est instable et hors de la promesse de compatibilité de la CLI.
- **CLI installée à la main** dans la VM : elle ne suit pas les mises à jour du poste.
- **État de santé affiché par Podman** : le conteneur de base de la pile peut apparaître en `starting` alors que la CLI indique `healthy`. Non investigué.
- **Limite de RAM** : le paramètre de la VM n'est pas appliqué tel quel ; la limite réelle dépend de la configuration globale de WSL, à confirmer.
