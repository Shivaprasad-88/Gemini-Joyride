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

PATCH_FILE="$(mktemp)"
trap 'rm -f "$PATCH_FILE"' EXIT

# Reassemble the numbered Base64 parts. Try the normal numeric order first,
# then all remaining orders in case the parts were uploaded out of sequence.
python3 - "$ROOT" "$PATCH_FILE" <<'PY'
import base64, gzip, itertools, pathlib, sys
root, output = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
parts = sorted(root.glob("Gemini-Joyride.patch.b64.*"),
               key=lambda p: int(p.name.rsplit(".", 1)[1]))
if not parts:
    raise SystemExit("No Gemini migration patch parts were found.")
encoded_parts = [p.read_text(encoding="ascii").strip() for p in parts]
orders = [tuple(range(len(parts)))]
orders.extend(p for p in itertools.permutations(range(len(parts))) if p != orders[0])
for order in orders:
    encoded = "".join(encoded_parts[i] for i in order)
    try:
        compressed = base64.b64decode(encoded, validate=True)
        patch = gzip.decompress(compressed)
        if not patch.startswith((b"diff --git ", b"From ")):
            continue
        output.write_bytes(patch)
        print("Reassembled and validated migration patch using part order:",
              ", ".join(parts[i].name for i in order))
        break
    except (ValueError, OSError, EOFError):
        continue
else:
    raise SystemExit("Migration patch parts are incomplete or corrupted; no valid gzip patch could be reconstructed.")
PY

git -C "$ROOT" apply --check "$PATCH_FILE"
git -C "$ROOT" apply "$PATCH_FILE"
echo "Gemini migration applied. Open this folder in Android Studio."
