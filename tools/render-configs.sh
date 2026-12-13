#!/bin/sh
# ---------------------------------------------------------------------------
# Render the committed config templates into paste-ready copies.
# Secrets are read from .secrets.local (git-ignored) and never written back
# into the repository: output goes to packet-tracer/generated/ (git-ignored).
# ---------------------------------------------------------------------------
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
secrets="$root/.secrets.local"

if [ ! -f "$secrets" ]; then
    echo "missing $secrets — ask the owner for the secrets file" >&2
    exit 1
fi

# shellcheck disable=SC1090
. "$secrets"

: "${ENABLE:?ENABLE missing from .secrets.local}"
: "${ADMIN:?ADMIN missing from .secrets.local}"
: "${RO:?RO missing from .secrets.local}"
: "${KEY:?KEY missing from .secrets.local}"
CHAP=${CHAP:-}

out="$root/packet-tracer/generated"
mkdir -p "$out"
chmod 700 "$out"

n=0
for f in "$root"/configurations/*.txt; do
    [ -e "$f" ] || continue
    sed \
        -e "s|<ENABLE>|$ENABLE|g" \
        -e "s|<ADMIN>|$ADMIN|g" \
        -e "s|<RO>|$RO|g" \
        -e "s|<KEY>|$KEY|g" \
        -e "s|<CHAP>|$CHAP|g" \
        "$f" > "$out/$(basename "$f")"
    n=$((n + 1))
done

echo "rendered $n file(s) into packet-tracer/generated/ (git-ignored)"
echo "check with: grep -c '<' packet-tracer/generated/*.txt"
