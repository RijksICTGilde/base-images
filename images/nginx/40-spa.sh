#!/bin/sh
# NGINX_SPA=true turns on the single-page-app fallback (see snippets/spa.conf)
# at container start, without rebuilding the image. nginx cannot read the
# environment, so this writes `set $spa_mode on;` to /tmp/nginx-spa/, which
# nginx.conf includes. /tmp is writable even with readOnlyRootFilesystem.
# Run by the upstream /docker-entrypoint.sh; starting nginx without it leaves
# the fallback off.

set -eu

ME=$(basename "$0")
entrypoint_log() {
  [ -n "${NGINX_ENTRYPOINT_QUIET_LOGS:-}" ] || echo "$@"
}
DIR=/tmp/nginx-spa

mkdir -p "$DIR"
rm -f "$DIR/spa.conf"

# Anything is on unless it looks like off: case, spaces and stray quotes
# (NGINX_SPA='"true"' from a quoted YAML value) do not matter.
value=$(printf '%s' "${NGINX_SPA:-}" | tr -d "\"' \t" | tr '[:upper:]' '[:lower:]')

case "$value" in
  ""|0|false|f|no|n|off|disable|disabled|nee|uit)
    ;;
  *)
    echo 'set $spa_mode on;' > "$DIR/spa.conf"
    entrypoint_log "$ME: info: NGINX_SPA=${NGINX_SPA}, serving /index.html for client-side routes"
    ;;
esac
