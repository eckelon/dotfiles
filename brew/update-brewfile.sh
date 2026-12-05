#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BREWFILE="$SCRIPT_DIR/Brewfile"

brew autoremove
brew bundle dump --file="$BREWFILE" --force

# Keep what was asked for by hand. `brew leaves` also drops explicitly installed
# formulae that something else depends on (node, ripgrep), so ask brew instead.
ON_REQUEST=$(brew info --json=v2 --installed | python3 -c 'import json,sys
for f in json.load(sys.stdin)["formulae"]:
    if any(i.get("installed_on_request") for i in f.get("installed", [])):
        print(f["full_name"])')
tmp=$(mktemp)

while IFS= read -r line; do
  case "$line" in
    \#*)
      ;;
    brew\ *)
      pkg=$(echo "$line" | sed 's/brew "\([^"]*\)".*/\1/')
      if echo "$ON_REQUEST" | grep -qx "$pkg"; then
        echo "$line"
      fi
      ;;
    *)
      echo "$line"
      ;;
  esac
done < "$BREWFILE" > "$tmp"

mv "$tmp" "$BREWFILE"
echo "Brewfile updated at $BREWFILE"
