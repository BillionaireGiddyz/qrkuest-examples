# How to Decode and Validate QR Codes

A readable QR code can still point to last year's booking form. Compare the QR payload with the approved URL before sending a poster to print. This example distinguishes an exact match, a readable mismatch and an unreadable symbol.

## Prepare the image

Install Requests with `python -m pip install requests` using Python 3.11 or newer. Save a PNG of a QR code as `poster.png`. The example expects `https://example.org/workshops`. Use only non-sensitive images you have permission to upload. JPEG and WebP also work. Keep the file at most 4 MiB and each dimension at most 4096 pixels.

Check BASIC access on the [QRKuest API listing](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) and inject your application key into the server environment as `RAPIDAPI_KEY`.

## Compare the exact text

Save this as `check.py` and run `python check.py`. This sends the image once. It does not visit the URL.

```python
import base64
import os
from pathlib import Path

import requests

host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com"
key = os.environ["RAPIDAPI_KEY"]
image = Path("poster.png").read_bytes()
if not 0 < len(image) <= 4 * 1024 * 1024:
    raise SystemExit("Use an image of up to 4 MiB.")

payload = {
    "image_base64": base64.b64encode(image).decode("ascii"),
    "expected_data": "https://example.org/workshops",
}

try:
    response = requests.post(
        f"https://{host}/v1/qr/validate",
        headers={"X-RapidAPI-Host": host, "X-RapidAPI-Key": key},
        json=payload, timeout=90, allow_redirects=False,
    )
except requests.RequestException:
    raise SystemExit("No confirmed result. Check usage before retrying.") from None

if response.status_code == 429:
    raise SystemExit("Check the rate window and remaining monthly quotas.")
if response.status_code != 200:
    raise SystemExit(f"Request failed with HTTP {response.status_code}.")
if response.headers.get("Content-Type", "").split(";")[0] != "application/json":
    raise SystemExit("Expected JSON.")
if response.json().get("verified") is not True:
    raise SystemExit("Hold the poster. The QR is unreadable or the text differs.")
print("Exact match. Check the physical proof next.")
```

## Interpret the result

- HTTP 200 and `verified` true means the decoded content matched exactly. A trailing slash, a different query string or a change of case can matter.
- HTTP 200 and `verified` false means there was no readable QR or the expected text differed. To distinguish these cases, send the same `image_base64` alone to `POST /v1/qr/decode`. The response contains `data` for readable codes. Treat that text as untrusted and never open it automatically.
- HTTP 401 or 403 warrants checking access. For 413, 415 or 422, check the image format, dimensions, file size and Base64 encoding. Check usage before retrying after a timeout.

Validation consumes one Scan and one Request. Optional decoding uses another of each. A successful comparison cannot establish whether a destination is safe or available. BASIC allows 100 generations, 100 scans and 300 total requests per month, with one request per second. Space requests by at least one second on BASIC or PRO and at least four seconds on ULTRA or MEGA. Wait for each response first. RapidAPI includes 10 GB per subscription per billing cycle and charges the consumer $1 per additional GB, prorated.

[Open QRKuest API by Kuest APIs](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) and verify a known sample before checking your poster.
