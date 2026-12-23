#!/usr/bin/env bash
# One server-side request. Bash, cURL 7.84+ and standard Unix tools.
set -euo pipefail
umask 077
fail() { printf '%s\n' "$1" >&2; exit 1; }

host=custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com
key=${RAPIDAPI_KEY:-}
unset RAPIDAPI_KEY
action=${1:-}
(( $# <= 2 )) || fail 'Use one example and an optional image path.'
if (( $# == 2 )) && [[ "$action" != logo && "$action" != decode && "$action" != validate ]]; then
    fail 'Only logo, decode and validate accept an image path.'
fi
root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -f "$tmp/body" "$tmp/result"; rmdir "$tmp"' EXIT

# Stream Base64 directly into a private temporary request body.
encode_file() {
    local file=$1 limit=$2 prefix=$3 bytes
    [[ -f "$file" && -r "$file" ]] || fail 'Choose a readable local file.'
    bytes=$(wc -c < "$file")
    (( bytes > 0 && bytes <= limit * 1024 * 1024 )) || fail "Input must be 1 byte to $limit MiB."
    {
        printf '%s' "$prefix"
        base64 < "$file" | tr -d '\r\n'
        printf '"}'
    } > "$tmp/body"
}

case "$action" in
    generate)
        path=/v1/qr/generate
        output=qr.png
        printf '%s' '{"type":"url","data":"https://example.org/workshops","format":"png","size":512}' > "$tmp/body"
        ;;
    text)
        path=/v1/qr/generate
        output=hello.png
        printf '%s' '{"data":"Hello, 世界!"}' > "$tmp/body"
        ;;
    telephone)
        path=/v1/qr/generate
        output=call.png
        printf '%s' '{"type":"telephone","data":"+12025550123"}' > "$tmp/body"
        ;;
    logo)
        path=/v1/qr/custom
        output=logo.png
        file=${2:-$root/gallery/mark.png}
        encode_file "$file" 1 '{"type":"url","data":"https://example.org/workshops","size":768,"preset":"professional","logo_size":0.16,"logo_padding":1,"logo_base64":"'
        ;;
    custom)
        path=/v1/qr/custom
        output=custom.png
        printf '%s' '{"type":"url","data":"https://example.org/workshops","size":768,"foreground":"#123464","gradient":{"type":"linear","end_color":"#006858","angle":45},"module_shape":"rounded","eye_shape":"rounded"}' > "$tmp/body"
        ;;
    svg)
        path=/v1/qr/generate
        output=qr.svg
        printf '%s' '{"type":"url","data":"https://example.org/workshops","format":"svg","foreground":"#134976","size":768}' > "$tmp/body"
        ;;
    jpeg)
        path=/v1/qr/generate
        output=qr.jpeg
        printf '%s' '{"type":"url","data":"https://example.org/workshops","format":"jpeg","preset":"corporate"}' > "$tmp/body"
        ;;
    webp)
        path=/v1/qr/generate
        output=qr.webp
        printf '%s' '{"type":"url","data":"https://example.org/workshops","format":"webp","preset":"ocean"}' > "$tmp/body"
        ;;
    wifi)
        path=/v1/qr/wifi
        output=guest.png
        printf '%s' '{"ssid":"Workshop;Guests","security":"WPA","password":"sample,only-2027","hidden":false}' > "$tmp/body"
        ;;
    vcard)
        path=/v1/qr/vcard
        output=contact.png
        printf '%s' '{"name":"Ari Lane","phone":"+12025550123","email":"ari@example.org","organization":"Workshop Studio","size":768,"preset":"professional"}' > "$tmp/body"
        ;;
    whatsapp)
        path=/v1/qr/whatsapp
        output=whatsapp.png
        printf '%s' '{"phone":"+12025550123","message":"Is there room in the Saturday workshop?"}' > "$tmp/body"
        ;;
    email)
        path=/v1/qr/email
        output=email.png
        printf '%s' '{"to":"classes@example.org","subject":"Workshop booking","body":"Please send me the schedule."}' > "$tmp/body"
        ;;
    sms)
        path=/v1/qr/sms
        output=sms.png
        printf '%s' '{"phone":"+12025550123","message":"I am at the studio."}' > "$tmp/body"
        ;;
    location)
        path=/v1/qr/location
        output=map.png
        printf '%s' '{"latitude":40.4168,"longitude":-3.7038}' > "$tmp/body"
        ;;
    event)
        path=/v1/qr/event
        output=event.png
        printf '%s' '{"summary":"Design workshop","location":"Studio 2","start":"2027-09-18T10:00:00Z","end":"2027-09-18T12:00:00Z","size":768}' > "$tmp/body"
        ;;
    decode)
        path=/v1/qr/decode
        output=decoded.json
        file=${2:-qr.png}
        encode_file "$file" 4 '{"image_base64":"'
        ;;
    validate)
        path=/v1/qr/validate
        output=validated.json
        file=${2:-qr.png}
        encode_file "$file" 4 '{"expected_data":"https://example.org/workshops","image_base64":"'
        ;;
    styles)
        path=/v1/styles
        output=styles.json
        ;;
    presets)
        path=/v1/presets
        output=presets.json
        ;;
    formats)
        path=/v1/formats
        output=formats.json
        ;;
    *) fail 'Choose one example: generate, text, telephone, logo, custom, svg, jpeg, webp, wifi, vcard, whatsapp, email, sms, location, event, decode, validate, styles, presets, formats' ;;
esac

[[ -n "$key" && "$key" != *[![:graph:]]* ]] || fail 'Set RAPIDAPI_KEY on your server.'
[[ ! -e "$output" && ! -L "$output" ]] || fail 'Move the existing output before making another call.'
options=()
if [[ -f "$tmp/body" ]]; then
    options+=(--header 'Content-Type: application/json' --data-binary "@$tmp/body")
fi

# -q skips .curlrc. The key goes through stdin, never through curl's arguments.
meta=$(printf 'X-RapidAPI-Key: %s\n' "$key" |
    curl -q -sS --max-time 90 --max-filesize 6291456 --header @- \
        --header "X-RapidAPI-Host: $host" "${options[@]}" \
        --output "$tmp/result" \
        --write-out '%{http_code}|%{content_type}|%header{x-qr-verified}|%header{x-qr-error-correction}' \
        "https://$host$path") || fail 'Transport failed. Check usage before retrying.'
IFS='|' read -r status mime verified correction <<< "$meta"
case "$status" in
    200) ;;
    401|403) fail "HTTP $status. Check your key, application and plan access." ;;
    422) fail 'HTTP 422. Review the image, input fields or contrast.' ;;
    429) fail 'HTTP 429. Check remaining quotas and reset times before another request.' ;;
    *) fail "HTTP $status. Check usage before retrying." ;;
esac

[[ -s "$tmp/result" ]] || fail 'Empty response.'
mime=${mime%%;*}
extension=${output##*.}
mismatch=false
if [[ "$extension" == json ]]; then
    [[ "$mime" == application/json ]] || fail 'Expected a JSON result.'
    if [[ "$action" == validate ]]; then
        if grep -Eq '"verified"[[:space:]]*:[[:space:]]*false' "$tmp/result"; then
            mismatch=true
        else
            grep -Eq '"verified"[[:space:]]*:[[:space:]]*true' "$tmp/result" || fail 'No verification result.'
        fi
    fi
else
    expected="image/$extension"
    if [[ "$extension" == svg ]]; then expected='image/svg+xml'; fi
    [[ "$mime" == "$expected" && "$verified" == true ]] || fail 'Expected a verified image.'
    [[ "$action" != logo || "$correction" == H ]] || fail 'Expected high error correction.'
fi
set -o noclobber
cat "$tmp/result" > "$output"
printf 'Saved %s\n' "$output"
if [[ "$mismatch" == true ]]; then fail 'No readable QR matched the expected text.'; fi
