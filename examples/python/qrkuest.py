"""Run one QRKuest example from a trusted server. Python 3.11+, standard library."""

import base64
import http.client
import json
import os
import sys
from pathlib import Path

HOST = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com"
EXAMPLES = Path(__file__).resolve().parents[1]
MAX_RESPONSE = 6 * 1024 * 1024


def request(name, sample, source):
    key = os.environ.get("RAPIDAPI_KEY", "")
    if not key or not key.isascii() or not key.isprintable() or " " in key:
        raise SystemExit("Set RAPIDAPI_KEY in your server environment.")

    headers = {"X-RapidAPI-Key": key, "X-RapidAPI-Host": HOST}
    body = sample.get("body")
    if field := sample.get("upload"):
        logo = name == "logo"
        path = source or (EXAMPLES.parent / "gallery/mark.png" if logo else Path("qr.png"))
        limit = (1 if logo else 4) * 1024 * 1024
        with path.open("rb") as input_file:
            data = input_file.read(limit + 1)
        if not 0 < len(data) <= limit:
            raise SystemExit("Use a logo up to 1 MiB or a scan image up to 4 MiB.")
        body[field] = base64.b64encode(data).decode("ascii")

    method = "GET" if body is None else "POST"
    if body is not None:
        headers["Content-Type"] = "application/json"
        body = json.dumps(body).encode("utf-8")

    # One attempt. Never forward credentials to a redirect.
    connection = http.client.HTTPSConnection(HOST, timeout=90)
    try:
        connection.request(method, sample["path"], body=body, headers=headers)
        response = connection.getresponse()
        if response.status != 200:
            hint = {
                401: "Check the key and application.",
                403: "Check access, size and format.",
                422: "Review the image, input fields or contrast.",
                429: "Check remaining quotas and reset times before another request.",
            }.get(response.status, "Check usage before retrying.")
            raise SystemExit(f"HTTP {response.status}. {hint}")
        data = response.read(MAX_RESPONSE + 1)
        if not data or len(data) > MAX_RESPONSE:
            raise SystemExit("Unexpected response length.")
        return response.headers, data
    finally:
        connection.close()


def main():
    samples = json.loads((EXAMPLES / "requests.json").read_text(encoding="utf-8"))
    args = sys.argv[1:]
    if not args or args[0] not in samples or len(args) > 2:
        raise SystemExit("Choose one example: " + ", ".join(samples))
    name = args[0]
    sample = samples[name]
    if len(args) == 2 and "upload" not in sample:
        raise SystemExit("Only logo, decode and validate accept an input file.")
    destination = Path(sample["file"])
    if destination.exists():
        raise SystemExit("Move the previous output before using another request.")

    headers, data = request(name, sample, Path(args[1]) if len(args) == 2 else None)
    mime = headers.get_content_type()
    mismatch = False
    if destination.suffix == ".json":
        if mime != "application/json" or not isinstance(result := json.loads(data), dict):
            raise SystemExit("Expected a JSON object.")
        if name == "decode" and not isinstance(result.get("data"), str):
            raise SystemExit("Expected decoded text.")
        if name == "validate":
            if not isinstance(result.get("verified"), bool):
                raise SystemExit("Expected a verification result.")
            mismatch = not result["verified"]
    else:
        fmt = sample["body"].get("format", "png")
        expected = "image/svg+xml" if fmt == "svg" else "image/" + fmt
        if mime != expected or headers.get("X-QR-Verified") != "true":
            raise SystemExit("Expected a verified image of the requested type.")
        if name == "logo" and headers.get("X-QR-Error-Correction") != "H":
            raise SystemExit("Expected high error correction.")

    with destination.open("xb") as output:
        output.write(data)
    print(f"Saved {destination}")
    if mismatch:
        raise SystemExit("No readable QR matched the expected text.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, http.client.HTTPException, ValueError):
        raise SystemExit(
            "File or transport error. Check paths and usage before retrying."
        ) from None
