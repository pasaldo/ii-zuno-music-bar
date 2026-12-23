#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

errors=0
target="$QS_DIR/$TARGET_REL"
if [ ! -f "$target" ]; then
  echo "FALTA: $target"; errors=$((errors + 1))
elif grep -Fq 'ZunoMedia {' "$target"; then
  echo "[ok] Integración en barra presente."
else
  echo "[pendiente] Integración aún no aplicada."
fi
if [ -f "$QS_DIR/modules/ii/bar/ZunoMedia.qml" ]; then
  cmp -s "$OVERLAY_DIR/modules/ii/bar/ZunoMedia.qml" "$QS_DIR/modules/ii/bar/ZunoMedia.qml" \
    && echo "[ok] Widget coincide con el overlay." \
    || { echo "DIFIERE: ZunoMedia.qml"; errors=$((errors + 1)); }
else
  echo "[pendiente] Widget no instalado."
fi
icon_source="$PROJECT_DIR/overlay/$ICON_SOURCE"
icon_target="$HOME/.local/share/$ICON_REL"
if [ -f "$icon_target" ]; then
  cmp -s "$icon_source" "$icon_target" \
    && echo "[ok] Icono de Zuno instalado." \
    || { echo "DIFIERE: $icon_target"; errors=$((errors + 1)); }
else
  echo "FALTA: $icon_target"; errors=$((errors + 1))
fi
media="$QS_DIR/$MEDIA_REL"
if [ -f "$media" ] && patch -p1 -R --dry-run -s -f -d "$QS_DIR" < "$MEDIA_PATCH_FILE" >/dev/null 2>&1; then
  echo "[ok] Texto de metadatos oculto en Media."
else
  echo "FALTA: parche de texto oculto en Media."; errors=$((errors + 1))
fi
for file in "$PROJECT_DIR/install.sh" "$SCRIPT_DIR/apply.sh" "$SCRIPT_DIR/revert.sh" "$SCRIPT_DIR/verify.sh"; do
  bash -n "$file" || errors=$((errors + 1))
done
if command -v qmllint >/dev/null 2>&1; then
  qmllint -I "$QS_DIR" "$OVERLAY_DIR/modules/ii/bar/ZunoMedia.qml" || errors=$((errors + 1))
else
  echo "[aviso] qmllint no está instalado; se omite lint QML."
fi
[ "$errors" -eq 0 ] || die "$errors error(es) de verificación."
echo "Verificación terminada."
