#!/bin/sh
set -e

# Render mounts Secret Files at /etc/secrets/<filename>. We expect:
#   /etc/secrets/onchainos-session.tar.gz   — the contents of ~/.onchainos
#                                              from a logged-in demo account
#
# If present, extract into the runtime user's home so the web server can
# authenticate to the OKX Market API without an interactive login.
#
# If absent (e.g. local docker run without the secret), the server still
# starts but every API call will fail with NOT_LOGGED_IN. That is fine for
# smoke tests of the static surface.

SESSION_TAR="/etc/secrets/onchainos-session.tar.gz"
TARGET="$HOME/.onchainos"

if [ -f "$SESSION_TAR" ]; then
  echo "[entrypoint] Mounting onchainos session from secret"
  mkdir -p "$TARGET"
  tar -xzf "$SESSION_TAR" -C "$TARGET" --strip-components=1 2>/dev/null \
    || tar -xzf "$SESSION_TAR" -C "$HOME"  # fallback if tar has full path
  chmod 700 "$TARGET"
  [ -f "$TARGET/keyring.enc" ]      && chmod 600 "$TARGET/keyring.enc"
  [ -f "$TARGET/machine-identity" ] && chmod 600 "$TARGET/machine-identity"
else
  echo "[entrypoint] WARNING: no /etc/secrets/onchainos-session.tar.gz mounted — API calls will fail"
fi

exec "$@"
