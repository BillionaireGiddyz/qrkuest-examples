"""Compare one supplied QR fixture with the Workshop A record. Python 3.11+."""
import base64
import http.client
import json
import os
import sys
from pathlib import Path

HOST = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com"
FIXTURES = Path(__file__).resolve().parents[1]
EXPECTED = "https://example.org/workshop-a"


def compare(png: bytes) -> bool:
    key = os.environ.get("RAPIDAPI_KEY", "")
    if not key or not key.isascii() or not key.isprintable() or " " in key:
        raise SystemExit("Set RAPIDAPI_KEY on the server.")
    if not 0 < len(png) <= 4 * 1024 * 1024:
        raise SystemExit("Use an image up to 4 MiB.")
    body = json.dumps({
        "image_base64": base64.b64encode(png).decode("ascii"),
        "expected_data": EXPECTED,
    })
    headers = {
        "Content-Type": "application/json",
        "X-RapidAPI-Key": key,
        "X-RapidAPI-Host": HOST,
    }
    conn = http.client.HTTPSConnection(HOST, timeout=90)
    try:
        conn.request("POST", "/v1/qr/validate", body=body, headers=headers)
        response = conn.getresponse()
        if response.status != 200:
            raise SystemExit(f"HTTP {response.status}. Hold the file and check access and quota.")
        if response.headers.get_content_type() != "application/json":
            raise SystemExit("Unexpected content type. Hold the file.")
        data = response.read(65537)
        if len(data) > 65536:
            raise SystemExit("Unexpected response length. Hold the file.")
        result = json.loads(data)
        if not isinstance(result, dict) or type(result.get("verified")) is not bool:
            raise SystemExit("Invalid validation result. Hold the file.")
        return result["verified"]
    finally:
        conn.close()


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in ("correct", "swapped"):
        raise SystemExit("Choose one sample: correct or swapped.")
    try:
        match = compare((FIXTURES / f"{sys.argv[1]}-qr.png").read_bytes())
    except (OSError, http.client.HTTPException, ValueError):
        raise SystemExit("File, connection or JSON error. Hold the file and check usage.") from None
    print("MATCH" if match else "REVIEW")
    raise SystemExit(0 if match else 2)
