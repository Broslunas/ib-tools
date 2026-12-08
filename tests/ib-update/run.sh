#!/usr/bin/env bash
# Prueba el control de versiones y --force sin acceder a la red.
set -euo pipefail

update="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../bin" && pwd)/ib-update}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/fake-bin" "$tmp/config/ib-tools"
cat > "$tmp/fake-bin/curl" <<'CURL'
#!/usr/bin/env bash
url="${!#}"
case "$url" in
  */VERSION*)
    printf 'version\n' >> "$CALL_LOG"
    [[ "${VERSION_FAIL:-0}" != 1 ]] || exit 22
    printf '%s' "$REMOTE_VERSION"
    ;;
  */install.sh*)
    printf 'install\n' >> "$CALL_LOG"
    printf 'printf "installed\\n" >> "$INSTALL_LOG"\n'
    ;;
  *) exit 22 ;;
esac
CURL
chmod +x "$tmp/fake-bin/curl"
printf '1.4.15\n' > "$tmp/config/ib-tools/version"
export HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/config"
export PATH="$tmp/fake-bin:/usr/bin:/bin"
export CALL_LOG="$tmp/calls" INSTALL_LOG="$tmp/installed"
export LANG=es_ES.UTF-8 REMOTE_VERSION=1.4.15

# Una instalación al día no descarga el instalador.
"$update" >/dev/null
test "$(cat "$tmp/calls")" = version
test ! -e "$INSTALL_LOG"

# --force reinstala aunque VERSION no responda.
VERSION_FAIL=1 "$update" --force >/dev/null
test "$(cat "$tmp/calls")" = $'version\ninstall'
test "$(cat "$INSTALL_LOG")" = installed

# Sin --force, un fallo al consultar VERSION debe abortar antes de instalar.
if VERSION_FAIL=1 "$update" >/dev/null 2>&1; then
  echo "ib-update debía fallar sin VERSION y sin --force" >&2
  exit 1
fi
test "$(cat "$tmp/calls")" = $'version\ninstall\nversion'

# La actualización normal sigue instalando cuando la versión remota es nueva.
REMOTE_VERSION=1.4.16 "$update" >/dev/null
test "$(cat "$tmp/calls")" = $'version\ninstall\nversion\nversion\ninstall'
test "$(wc -l < "$INSTALL_LOG")" -eq 2

echo "ib-update: caso correcto"
