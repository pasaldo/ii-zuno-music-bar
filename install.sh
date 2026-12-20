#!/usr/bin/env bash
set -euo pipefail
VERSION="0.1.0"
SELF="${BASH_SOURCE[0]:-}"
ROOT=""
[ -f "$SELF" ] && ROOT="$(cd "$(dirname "$(readlink -f "$SELF")")" && pwd)"
REPO="${II_ZUNO_MUSIC_BAR_REPO:-pasaldo/ii-zuno-music-bar}"
ARCHIVE="${II_ZUNO_MUSIC_BAR_ARCHIVE_URL:-https://github.com/$REPO/archive/HEAD.tar.gz}"

if [ -z "$ROOT" ] || [ ! -f "$ROOT/scripts/apply.sh" ]; then
  command -v curl >/dev/null 2>&1 || { echo "Se requiere curl para el modo remoto." >&2; exit 1; }
  command -v tar >/dev/null 2>&1 || { echo "Se requiere tar para extraer el proyecto." >&2; exit 1; }
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/ii-zuno-music-bar.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL "$ARCHIVE" -o "$tmp/project.tar.gz"
  mkdir "$tmp/src"
  tar -xzf "$tmp/project.tar.gz" --strip-components=1 -C "$tmp/src"
  set +e
  bash "$tmp/src/install.sh" "$@"
  rc=$?
  set -e
  rm -rf "$tmp"
  trap - EXIT
  exit "$rc"
fi

MODE=install
DRY_RUN=0
FORCE=0
QS_DIR_ARG=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --force) FORCE=1 ;;
    --verify) MODE=verify ;;
    --uninstall) MODE=uninstall ;;
    --qs-dir) shift; QS_DIR_ARG="${1:?--qs-dir requiere ruta}" ;;
    -V|--version) echo "ii-zuno-music-bar $VERSION"; exit 0 ;;
    -h|--help)
      cat <<EOF
Uso: install.sh [--dry-run] [--force] [--verify] [--uninstall] [--qs-dir DIR]
Instala los controles MPRIS exclusivos de Zuno en la barra superior end-4.
Instalación rápida: curl -fsSL https://raw.githubusercontent.com/$REPO/master/install.sh | bash
EOF
      exit 0 ;;
    *) echo "Opción desconocida: $1" >&2; exit 2 ;;
  esac
  shift
done
[ -z "$QS_DIR_ARG" ] || export QS_DIR="$QS_DIR_ARG"
export QS_DIR="${QS_DIR:-$HOME/.config/quickshell/ii}"
case "$MODE" in
  verify) exec bash "$ROOT/scripts/verify.sh" ;;
  uninstall) exec bash "$ROOT/scripts/revert.sh" ;;
esac
[ -f "$QS_DIR/shell.qml" ] || { echo "No se encontró end-4 en $QS_DIR" >&2; exit 1; }
command -v patch >/dev/null 2>&1 || { echo "Falta patch (paquete patch)." >&2; exit 1; }
args=()
[ "$DRY_RUN" = 0 ] || args+=(--dry-run)
[ "$FORCE" = 0 ] || args+=(--force)
bash "$ROOT/scripts/apply.sh" "${args[@]}"
[ "$DRY_RUN" = 1 ] || bash "$ROOT/scripts/verify.sh"
