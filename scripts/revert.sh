#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

target="$QS_DIR/$TARGET_REL"
media="$QS_DIR/$MEDIA_REL"
if [ ! -f "$target" ]; then
  die "No existe $target."
fi
if [ ! -f "$media" ]; then
  die "No existe $media."
fi
media_applied=0
bar_applied=0
patch -p1 -R --dry-run -s -f -d "$QS_DIR" < "$MEDIA_PATCH_FILE" >/dev/null 2>&1 && media_applied=1 || true
if grep -Fq 'ZunoMedia {' "$target"; then
  patch -p1 -R --dry-run -s -f -d "$QS_DIR" < "$PATCH_FILE" >/dev/null 2>&1 \
    || die "BarContent.qml cambió y el parche inverso no aplica limpiamente; no se modificó nada."
  bar_applied=1
fi
if [ "$media_applied" = 1 ]; then
  patch -p1 -R -s -f -d "$QS_DIR" < "$MEDIA_PATCH_FILE"
  log "[revert] Se restauró la visibilidad original del texto de Media."
fi
if [ "$bar_applied" = 1 ]; then
  patch -p1 -R -s -f -d "$QS_DIR" < "$PATCH_FILE"
  log "[revert] Se retiró la integración de la barra."
fi
widget="$QS_DIR/modules/ii/bar/ZunoMedia.qml"
if [ -f "$widget" ]; then
  cmp -s "$OVERLAY_DIR/modules/ii/bar/ZunoMedia.qml" "$widget" \
    || die "$widget fue modificado localmente; se conserva para no descartar cambios."
  rm -- "$widget"
fi
log "Reversión terminada. Backups conservados en $STATE_DIR (si existían)."
