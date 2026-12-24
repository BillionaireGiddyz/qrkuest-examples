#!/usr/bin/env bash
# Bash + cURL 7.84+ + Python 3 for JSON. Run without shell tracing.
set -euo pipefail
umask 077
fail() { printf '%s\n' "$1" >&2; exit 1; }
[[ $# = 1 && ( "$1" = correct || "$1" = swapped ) ]] || fail 'Choose correct or swapped.'
key=${RAPIDAPI_KEY:-}
unset RAPIDAPI_KEY
[[ -n "$key" && "$key" != *[![:graph:]]* ]] || fail 'Set RAPIDAPI_KEY on the server.'

host=custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
python=${PYTHON:-python3}
tmp=$(mktemp -d)
trap 'rm -f "$tmp/request" "$tmp/response"; rmdir "$tmp"' EXIT
"$python" - "$root/$1-qr.png" > "$tmp/request" <<'PY'
import base64, json, sys
with open(sys.argv[1], "rb") as f:
    image = f.read(4 * 1024 * 1024 + 1)
if not 0 < len(image) <= 4 * 1024 * 1024:
    raise SystemExit("Use an image up to 4 MiB.")
print(json.dumps({
    "image_base64": base64.b64encode(image).decode("ascii"),
    "expected_data": "https://example.org/workshop-a",
}))
PY

# cURL reads the key from stdin. No redirects or automatic retries.
meta=$(printf 'X-RapidAPI-Key: %s\n' "$key" |
    curl -q -sS --max-time 90 --header @- --header "X-RapidAPI-Host: $host" \
        --json "@$tmp/request" --output "$tmp/response" \
        --write-out '%{http_code}|%{content_type}' \
        "https://$host/v1/qr/validate") || fail 'Request failed. Hold the file and check usage.'
[[ "${meta%%;*}" = '200|application/json' ]] ||
    fail "HTTP ${meta%%|*}. Check response type, access and quota. Hold the file."
"$python" - "$tmp/response" <<'PY'
import json, sys
with open(sys.argv[1], "rb") as f:
    try:
        result = json.load(f)
    except ValueError:
        raise SystemExit("Unexpected JSON. Hold the file.")
if not isinstance(result, dict) or type(result.get("verified")) is not bool:
    raise SystemExit("Invalid validation result. Hold the file.")
print("MATCH" if result["verified"] else "REVIEW")
raise SystemExit(0 if result["verified"] else 2)
PY
