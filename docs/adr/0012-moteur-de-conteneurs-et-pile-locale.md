# ADR-0012 : Moteur de conteneurs et pile locale de développement

- **Statut** : Proposée
- **Date** : 2026-12-16

## Contexte

Le développement se fait en local (ADR-0007) : une base PostgreSQL applicative, et la pile d'authentification Supabase lancée par la CLI Supabase. Il faut un moteur de conteneurs pour les deux. Contraintes :

- **Poste** : Windows 11, un seul développeur, IDE et navigateur ouverts en même temps. La RAM et le disque disponibles sont limités.
- **Sécurité et coût** : le développeur a choisi Podman pour limiter les risques (pas de démon root permanent) et éviter les coûts de licence. Le projet visera à terme un abonnement, donc une licence commerciale doit rester sans frais.
- **Compatibilité** : la CLI Supabase demande un moteur compatible avec l'API Docker.

L'issue #71 prévoit un essai Podman borné à une journée, avec repli sur Docker en cas d'échec, et la consignation de la décision dans cet ADR.

## Options étudiées

1. **Podman dans la machine par défaut** (`podman-machine-default`, VM WSL de 2 Go). La CLI Supabase tourne depuis Windows. **Échec** : la CLI écrit les données de la pile dans `C:\Users\<utilisateur>\.supabase`, et PostgreSQL ne peut pas changer les permissions de ce dossier (`initdb: could not change permissions … Operation not permitted`). La documentation Supabase ne propose aucune option pour déplacer ces données.
2. **Podman dans une VM dédiée** (`supabase`), avec la CLI Supabase installée dans cette VM. Les données sont sur le système de fichiers Linux de la VM. **Retenue** (voir la décision).
3. **Docker Desktop**. Gratuit pour un usage personnel, mais la licence exige un abonnement dès l'usage commercial. Le projet vise un abonnement : **écartée**.
4. **Docker Engine dans WSL**, avec la CLI Supabase lancée depuis WSL. Gratuit et open source, mais demande que la CLI tourne depuis WSL et que Docker soit installé dans une distribution supplémentaire. **Solution de repli**, non retenue pour l'instant.
5. **Pile Supabase auto-hébergée** (`docker-compose` du dépôt `supabase/supabase`) sous Podman. Un volume nommé résoudrait le problème de permissions, mais cette pile remplace la CLI prévue par l'ADR-0007 et demande une maintenance manuelle. **Écartée** : elle modifie une décision acceptée.

## Décision

- **Moteur** : Podman. Il est utilisé dans une **VM dédiée** `supabase`, créée avec `podman machine init supabase --cpus 2 --memory 3072 --disk-size 30`.
- **Pile d'authentification** : la CLI Supabase (en mode CLI, conformément à l'ADR-0007) est installée **dans la VM** (`~/.local/bin/supabase`, version 3.6.0), et la configuration du projet y est copiée dans `~/muscletracker`. Les données de la pile restent ainsi sur le disque Linux de la VM.
- **Lancement** : `supabase start --runtime podman`, avec la commande expérimentale `supabase stack`, activée par `SUPABASE_EXPERIMENTAL_STACK_ENABLED=1`, et les services non utiles au MVP exclus : `realtime, storage, functions, studio, analytics, pooler, mail, rest`. Seuls la base et l'authentification (GoTrue) tournent.
- **Base applicative** : le conteneur PostgreSQL 17.5 (`compose.yaml`) est exécuté dans la même VM, avec `podman-compose` installé dans la VM. Elle reste distincte de la base de la pile Supabase, comme l'exige l'issue #71.
- **Commandes** : `supabase stop` conserve les données ; `supabase stack destroy --yes` les supprime. La réinitialisation de la base applicative se fait avec `podman-compose down -v` dans la VM.

## Conséquences

- **Ce qui est plus simple** : le problème de permissions disparaît, les données restent sur un système de fichiers Linux, et la VM est isolée de la machine par défaut, qui n'est pas touchée.
- **Ce qui est plus fragile** :
  - La commande `supabase stack` est **expérimentale** et exclue de la promesse de compatibilité de la CLI. Elle pourra changer sans préavis.
  - La CLI est installée à la main dans la VM : elle ne suit pas les mises à jour du poste et doit être mise à jour séparément.
  - La VM ne partage pas le répertoire du projet : il faut recopier `supabase/` et `compose.yaml` dans `~/muscletracker` après chaque modification.
- **Ressources** : la VM est limitée à 2 processeurs et 3 Go de RAM. Une première mesure (base et authentification actives) montre environ 1,2 Go utilisés dans la VM. La limite de RAM réelle reste à confirmer : la VM voit 6,6 Go, ce qui suggère que le paramètre est plafonné par la configuration globale de WSL.
- **Disque** : la VM a d'abord été créée avec 100 Go de disque virtuel, valeur par défaut de Podman, puis recréée avec 30 Go le 2026-12-17. C'est un maximum, pas une consommation : le disque ne grandit qu'avec l'usage (environ 1,8 Go mesurés). Podman ne permet pas de réduire un disque existant.
- **Ce qu'il faudra revoir** :
  - Si la commande `supabase stack` est stabilisée, ou si la CLI expose un choix d'emplacement des données pour Podman.
  - Si la pile dépasse les ressources disponibles, ou si le repli Docker Engine dans WSL devient nécessaire.
  - Au premier déploiement de production (ADR-0008), qui pourra imposer un autre outillage.

## Pour aller plus loin

- Documentation Supabase, « Local development » : https://supabase.com/docs/guides/local-development (consultée le 2026-12-16). Elle cite Podman comme runtime pour `supabase start`, sans configuration détaillée pour Windows.
- Documentation Supabase, « Docker and native runtimes » : https://supabase.com/docs/guides/local-development/docker-and-native-runtimes (consultée le 2026-12-16). Le stockage des données d'un projet est fixé à sa création.
- Discussion Supabase n° 38451, cas identique sous Windows 11 avec Podman, résolu par un volume nommé dans l'auto-hébergement : https://github.com/orgs/supabase/discussions/38451 (consultée le 2026-12-16).
- Issue supabase/cli n° 2141 (fermée, cause non confirmée) : https://github.com/supabase/cli/issues/2141 (consultée le 2026-12-16).
- Licence Docker Desktop : https://docs.docker.com/subscription/desktop-license/ (consultée le 2026-12-16).
- ADR-0007 (authentification avec Supabase Auth), ADR-0006 (PostgreSQL), ADR-0008 (hébergement, présélection).
