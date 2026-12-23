#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

DRY_RUN=0
FORCE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --force) FORCE=1 ;;
    -h|--help) echo "Uso: $0 [--dry-run] [--force]"; exit 0 ;;
    *) die "Opción desconocida: $arg" ;;
  esac
done

target="$QS_DIR/$TARGET_REL"
media="$QS_DIR/$MEDIA_REL"
[ -f "$target" ] || die "No existe $target (usa QS_DIR=/ruta/a/quickshell/ii)."
[ -f "$media" ] || die "No existe $media."
[ -s "$PATCH_FILE" ] || die "Falta el parche $PATCH_FILE."
[ -s "$MEDIA_PATCH_FILE" ] || die "Falta el parche $MEDIA_PATCH_FILE."
[ -f "$OVERLAY_DIR/modules/ii/bar/ZunoMedia.qml" ] || die "Falta ZunoMedia.qml."
icon_source="$PROJECT_DIR/overlay/$ICON_SOURCE"
[ -s "$icon_source" ] || die "Falta el icono $icon_source."
icon_target="$HOME/.local/share/$ICON_REL"
[ ! -e "$icon_target" ] || cmp -s "$icon_source" "$icon_target" \
  || die "$icon_target ya existe y es distinto; no se sobrescribió."

bar_applied=0
media_applied=0
patch -p1 -R --dry-run -s -f -d "$QS_DIR" < "$PATCH_FILE" >/dev/null 2>&1 && bar_applied=1 || true
patch -p1 -R --dry-run -s -f -d "$QS_DIR" < "$MEDIA_PATCH_FILE" >/dev/null 2>&1 && media_applied=1 || true

validate_patch() {
  local rel="$1" file="$2" already="$3"
  [ "$already" = 1 ] && return 0
  local expected actual
  expected="$(awk -v f="$rel" '$2 == f { print $1 }' "$PROJECT_DIR/patches/baseline.sha256")"
  actual="$(sha256sum "$file" | awk '{print $1}')"
  if [ "$actual" != "$expected" ] && [ "$FORCE" != 1 ]; then
    die "$rel difiere del baseline. Usa --force solo si revisaste el diff."
  fi
  local patch_name="$PATCH_FILE"
  [ "$rel" != "$MEDIA_REL" ] || patch_name="$MEDIA_PATCH_FILE"
  patch -p1 --dry-run -s -f -d "$QS_DIR" < "$patch_name" >/dev/null 2>&1 \
    || die "El parche para $rel no aplica limpiamente. No se modificó nada."
}

validate_patch "$TARGET_REL" "$target" "$bar_applied"
validate_patch "$MEDIA_REL" "$media" "$media_applied"

if [ "$DRY_RUN" = 1 ]; then
  log "[simulación] Instalaría widget e icono y ocultaría los metadatos de ambos reproductores."
  exit 0
fi

mkdir -p "$STATE_DIR"
if ! grep -Fq 'ZunoMedia {' "$target" && [ ! -f "$BACKUP_FILE" ]; then
  cp -a "$target" "$BACKUP_FILE"
  log "[backup] $BACKUP_FILE"
fi
if [ "$media_applied" != 1 ] && [ ! -f "$MEDIA_BACKUP_FILE" ]; then
  cp -a "$media" "$MEDIA_BACKUP_FILE"
  log "[backup] $MEDIA_BACKUP_FILE"
fi
widget_target="$QS_DIR/modules/ii/bar/ZunoMedia.qml"
if [ -f "$widget_target" ] && ! cmp -s "$OVERLAY_DIR/modules/ii/bar/ZunoMedia.qml" "$widget_target"; then
  grep -Fq 'org.mpris.MediaPlayer2.zuno' "$widget_target" \
    || die "Ya existe un ZunoMedia.qml ajeno al proyecto; no se sobrescribió."
  if [ ! -f "$WIDGET_PREVIOUS" ]; then
    cp -a "$widget_target" "$WIDGET_PREVIOUS"
    log "[backup] versión anterior del widget guardada en $WIDGET_PREVIOUS"
  fi
fi
install -D -m 0644 "$OVERLAY_DIR/modules/ii/bar/ZunoMedia.qml" "$widget_target"
install -D -m 0644 "$icon_source" "$icon_target"
if [ "$bar_applied" != 1 ]; then
  patch -p1 -s --no-backup-if-mismatch -d "$QS_DIR" < "$PATCH_FILE"
fi
if [ "$media_applied" != 1 ]; then
  patch -p1 -s --no-backup-if-mismatch -d "$QS_DIR" < "$MEDIA_PATCH_FILE"
fi
log "Widget e icono instalados. Reinicia Quickshell con Ctrl+Super+R."
