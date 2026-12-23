#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QS_DIR="${QS_DIR:-$HOME/.config/quickshell/ii}"
OVERLAY_DIR="$PROJECT_DIR/overlay/quickshell/ii"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/ii-zuno-music-bar"
BACKUP_FILE="$STATE_DIR/BarContent.qml.original"
MEDIA_BACKUP_FILE="$STATE_DIR/Media.qml.original"
WIDGET_PREVIOUS="$STATE_DIR/ZunoMedia.qml.previous"
PATCH_FILE="$PROJECT_DIR/patches/bar-content.patch"
MEDIA_PATCH_FILE="$PROJECT_DIR/patches/media-hide-track-text.patch"
TARGET_REL="modules/ii/bar/BarContent.qml"
MEDIA_REL="modules/ii/bar/Media.qml"
ICON_SOURCE="icons/hicolor/scalable/apps/Logo.png"
ICON_REL="icons/hicolor/256x256/apps/zuno.png"

log() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

