#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEY_STORE="$ROOT/app/src/main/java/inc/fun/joyride/GeminiApiKeyStore.kt"
if [[ -f "$KEY_STORE" ]]; then
  echo "Gemini migration is already applied."
  exit 0
fi

git -C "$ROOT" submodule update --init --depth 1 upstream
while IFS= read -r -d '' item; do
  cp -a "$item" "$ROOT/"
done < <(find "$ROOT/upstream" -mindepth 1 -maxdepth 1 ! -name .git -print0)

cat "$ROOT"/Gemini-Joyride.patch.b64.* | base64 -d > "$ROOT/Gemini-Joyride.patch.gz"
PATCH_FILE="$(mktemp)"
trap 'rm -f "$PATCH_FILE" "$ROOT/Gemini-Joyride.patch.gz"' EXIT
gzip -dc "$ROOT/Gemini-Joyride.patch.gz" > "$PATCH_FILE"
git -C "$ROOT" apply --check "$PATCH_FILE"
git -C "$ROOT" apply "$PATCH_FILE"
echo "Gemini migration applied. Open this folder in Android Studio."
