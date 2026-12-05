#!/usr/bin/env bash
# PostgreSQL on macOS (port of ../install-postgresql.sh) via Homebrew.
# Homebrew creates the cluster with you as superuser; this script starts it as a
# login service, puts psql on PATH and creates a database named after you.
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"
require_brew

PG="postgresql@18"

install_formulae "$PG"
PG_BIN="$(brew --prefix "$PG")/bin"

# psql & co. on PATH (the formula is keg-only). Leave another linked PostgreSQL alone.
if [[ "$(readlink "$(brew --prefix)/bin/psql" 2>/dev/null)" == *"/$PG/"* ]]; then
    info "$PG is already linked."
elif [[ -e "$(brew --prefix)/bin/psql" ]]; then
    warn "Another PostgreSQL is linked into $(brew --prefix)/bin, leaving it. $PG lives in $PG_BIN."
else
    brew link --force "$PG"
fi

if brew services list | awk -v pg="$PG" '$1 == pg { print $2 }' | grep -q started; then
    info "$PG service is already running."
else
    info "Starting $PG (also at login)..."
    brew services start "$PG"
fi

for _ in {1..20}; do
    "$PG_BIN/pg_isready" -q && break
    sleep 0.5
done
"$PG_BIN/pg_isready" -q || die "$PG did not start. Check: brew services info $PG"

if "$PG_BIN/psql" -d postgres -lqt | cut -d '|' -f 1 | grep -qw "$USER"; then
    info "Database '$USER' already exists."
else
    "$PG_BIN/createdb" "$USER"
    success "Created database '$USER'."
fi
success "PostgreSQL ready: $("$PG_BIN/psql" --version)"
