#!/usr/bin/env bash
# Vérifie la pile locale de développement (ADR-0012, docs/developpement-local.md) :
# VM Podman, base applicative PostgreSQL et authentification Supabase.
#
# Usage : scripts/verifier-pile-locale.sh
# Prérequis : curl, et la VM Podman décrite dans le guide (accessible par `podman machine ssh`).
# Code de sortie : 0 si toutes les vérifications passent, 1 sinon.
#
# Le script crée un compte de test à usage unique, vérifie la connexion, puis le supprime.
# Aucune clé n'est affichée.

set -uo pipefail

VM_NAME="${VM_NAME:-supabase}"
PROJECT_DIR="${PROJECT_DIR:-~/muscletracker}"
SUPABASE_CLI="${SUPABASE_CLI:-~/.local/bin/supabase}"
DB_HOST="127.0.0.1"
DB_PORT="${DB_PORT:-54340}"
AUTH_URL="${AUTH_URL:-http://127.0.0.1:54321}"
DB_CONTAINER="muscletracker-postgres"

failures=0
test_user_id=""
secret_key=""

ok() { printf '  [OK]    %s\n' "$1"; }
ko() { printf '  [ECHEC] %s\n' "$1"; failures=$((failures + 1)); }

# Les clés sont lues dans la sortie texte de la CLI ; elles ne sont jamais affichées.
read_keys() {
  local status
  status="$(podman machine ssh "$VM_NAME" "cd $PROJECT_DIR && SUPABASE_EXPERIMENTAL_STACK_ENABLED=1 $SUPABASE_CLI status 2>/dev/null")"
  publishable_key="$(printf '%s' "$status" | grep -oE 'sb_publishable_[A-Za-z0-9_-]+' | head -n1)"
  secret_key="$(printf '%s' "$status" | grep -oE 'sb_secret_[A-Za-z0-9_-]+' | head -n1)"
}

cleanup() {
  if [ -n "$test_user_id" ] && [ -n "$secret_key" ]; then
    local code
    code="$(curl -s -m 30 -o /dev/null -w '%{http_code}' -X DELETE "$AUTH_URL/auth/v1/admin/users/$test_user_id" \
      -H "apikey: $secret_key" -H "Authorization: Bearer $secret_key")"
    if [ "$code" = "200" ]; then
      printf '  Compte de test supprimé.\n'
    else
      printf '  Avertissement : suppression du compte de test impossible (HTTP %s).\n' "$code"
    fi
  fi
}
trap cleanup EXIT

echo "1. Machine virtuelle Podman"
if podman machine ssh "$VM_NAME" true >/dev/null 2>&1; then
  ok "la VM « $VM_NAME » répond"
else
  ko "la VM « $VM_NAME » ne répond pas (lancer : podman machine start $VM_NAME)"
fi

echo "2. Base applicative PostgreSQL"
health="$(podman machine ssh "$VM_NAME" "podman inspect --format '{{.State.Health.Status}}' $DB_CONTAINER" 2>/dev/null | tr -d '\r\n')"
if [ "$health" = "healthy" ]; then
  ok "conteneur $DB_CONTAINER : healthy"
else
  ko "conteneur $DB_CONTAINER : état « ${health:-inconnu} » (attendu : healthy)"
fi
if (exec 3<>"/dev/tcp/$DB_HOST/$DB_PORT") 2>/dev/null; then
  ok "port $DB_PORT joignable depuis Windows"
else
  ko "port $DB_PORT non joignable depuis Windows"
fi

echo "3. Authentification Supabase"
auth_code="$(curl -s -m 60 -o /dev/null -w '%{http_code}' "$AUTH_URL/auth/v1/health")"
if [ "$auth_code" = "200" ]; then
  ok "$AUTH_URL/auth/v1/health répond 200"
else
  ko "$AUTH_URL/auth/v1/health répond $auth_code (attendu : 200)"
fi

read_keys
if [ -z "${publishable_key:-}" ] || [ -z "$secret_key" ]; then
  ko "clés introuvables dans la sortie de « supabase status » (la pile est-elle démarrée ?)"
else
  ok "clés d'API lues (non affichées)"

  test_email="verif-$(date +%s)@example.com"
  test_password="Verif-$(date +%s)-Pwd1"

  signup_body="$(curl -s -m 60 -X POST "$AUTH_URL/auth/v1/signup" \
    -H "apikey: $publishable_key" -H "Content-Type: application/json" \
    -d "{\"email\":\"$test_email\",\"password\":\"$test_password\"}")"
  test_user_id="$(printf '%s' "$signup_body" | grep -oE '"id":"[0-9a-f-]{36}"' | head -n1 | cut -d'"' -f4)"
  if printf '%s' "$signup_body" | grep -q '"access_token"'; then
    ok "création d'un compte de test : jeton renvoyé"
  else
    ko "création d'un compte de test : pas de jeton (réponse : ${signup_body:0:200})"
  fi

  login_body="$(curl -s -m 60 -X POST "$AUTH_URL/auth/v1/token?grant_type=password" \
    -H "apikey: $publishable_key" -H "Content-Type: application/json" \
    -d "{\"email\":\"$test_email\",\"password\":\"$test_password\"}")"
  if printf '%s' "$login_body" | grep -q '"access_token"'; then
    ok "connexion du compte de test : jeton renvoyé"
  else
    ko "connexion du compte de test refusée (réponse : ${login_body:0:200})"
  fi
fi

echo
if [ "$failures" -eq 0 ]; then
  echo "Pile locale opérationnelle."
  exit 0
fi
echo "$failures vérification(s) en échec."
exit 1
