#!/bin/bash
set -euo pipefail
BASE="${BASE:-https://raw.githubusercontent.com/ktamuly/ghostty-christmas/main}"
DIR="$HOME/.config/ghostty"
APP="$HOME/Library/Application Support/com.mitchellh.ghostty"
START="# >>> ghostty-christmas >>>"
END="# <<< ghostty-christmas <<<"

CONFIG=""
for f in "$APP/config.ghostty" "$APP/config" "$DIR/config.ghostty" "$DIR/config"; do
  if [ -f "$f" ]; then CONFIG="$f"; break; fi
done
[ -n "$CONFIG" ] || CONFIG="$DIR/config"

strip_block() {
  [ -f "$CONFIG" ] || return 0
  awk -v s="$START" -v e="$END" '$0==s{skip=1} !skip{print} $0==e{skip=0}' "$CONFIG"
}
save() { cat "$1" > "$CONFIG"; rm -f "$1"; }  # cat, not mv, so symlinks survive

if [ "${1:-}" = "--remove" ]; then
  t="$(mktemp)"; strip_block > "$t"; save "$t"
  rm -f "$DIR/themes/Christmas" "$DIR/images/christmas.png" "$DIR/shaders/christmas.glsl"
  echo "Removed. Reload Ghostty."
  exit 0
fi

mkdir -p "$DIR/themes" "$DIR/images" "$DIR/shaders"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
echo "Downloading..."
for f in Christmas christmas.png christmas.glsl; do curl -fsSL "$BASE/$f" -o "$tmp/$f"; done
# y is flipped on linux
if [ "$(uname)" != "Darwin" ]; then
  sed 's/const float DOWN = 1.0;/const float DOWN = -1.0;/' "$tmp/christmas.glsl" > "$tmp/x"; mv "$tmp/x" "$tmp/christmas.glsl"
fi
cp "$tmp/Christmas" "$DIR/themes/Christmas"
cp "$tmp/christmas.png" "$DIR/images/christmas.png"
cp "$tmp/christmas.glsl" "$DIR/shaders/christmas.glsl"

if [ -f "$CONFIG" ]; then
  backup="$CONFIG.before-christmas"
  [ -e "$backup" ] || cp "$CONFIG" "$backup"
fi
t="$(mktemp)"
{ strip_block; printf '%s\ntheme = Christmas\n%s\n' "$START" "$END"; } > "$t"
save "$t"

echo "Done. Reload Ghostty with cmd+shift+, (ctrl+shift+, on Linux)"
if grep -qE '^[[:space:]]*(background|foreground|palette|background-image|custom-shader)[[:space:]]*=' "$CONFIG"; then
  echo "Your config sets its own colours or shader, those will override the theme:"
  echo "  $CONFIG"
fi
