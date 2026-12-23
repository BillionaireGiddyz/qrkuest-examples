# How to Generate a QR Code with a Logo in Python

A poster for a workshop needs one link and a recognizable mark. This example sends both to QRKuest API by Kuest APIs and saves a verified 768 × 768 PNG. The logo travels in the request, so you can keep the original artwork off the public web.

## Set up the request

Use Python 3.11 or later and install Requests with `python -m pip install requests`. Open the [QRKuest API listing](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) and check your BASIC access and available quota. Inject your subscriber application key into the server environment as `RAPIDAPI_KEY`. Keep it out of source code and browser scripts.

Place a small, square PNG beside your script as `mark.png`. Use artwork you own. In the example repository you can copy `gallery/mark.png`. Keep the file under 1 MiB with neither side above 2048 pixels. Work in a fresh directory.

## Encode the artwork and save the result

Save this as `poster.py` and run `python poster.py`. Replace the sample URL with your own public workshop page.

```python
import base64
import os
from pathlib import Path

import requests

host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com"
key = os.environ["RAPIDAPI_KEY"]
logo = Path("mark.png").read_bytes()
if not 0 < len(logo) <= 1024 * 1024:
    raise SystemExit("Choose a logo of up to 1 MiB.")

payload = {
    "type": "url",
    "data": "https://example.org/workshops",
    "size": 768,
    "format": "png",
    "preset": "professional",
    "response_type": "json",
    "logo_base64": base64.b64encode(logo).decode("ascii"),
    "logo_size": 0.16,
    "logo_padding": 1,
}

try:
    response = requests.post(
        f"https://{host}/v1/qr/custom",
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
    raise SystemExit("Expected QR metadata.")

result = response.json()
if (result["verified"] is not True or result["error_correction"] != "H"
        or result["format"] != "png" or (result["width"], result["height"]) != (768, 768)):
    raise SystemExit("Unexpected QR metadata.")
png = base64.b64decode(result["image_base64"], validate=True)
if not png.startswith(b"\x89PNG\r\n\x1a\n"):
    raise SystemExit("Expected PNG bytes.")
with open("poster.png", "xb") as output:
    output.write(png)
print("Saved poster.png with error correction H")
```

The `logo_base64` field takes ordinary Base64 without a data URI prefix. The API selects error correction H for logos. A successful result means the final digital file decoded to the submitted URL. The application adds no redirect or tracking. Test a printed copy at the actual viewing distance.

## If the poster did not save

Check the host and key on HTTP 401 or 403. On 422, check the URL, use a smaller mark or simplify the design. The script refuses to overwrite `poster.png`. A timeout or rejection might consume quota, so check usage before sending another request.

This call uses one Generation and one Request. Built-in verification uses no separate Scan. BASIC allows 100 generations, 100 scans and 300 total requests per month, with one request per second. Space requests by at least one second on BASIC or PRO and at least four seconds on ULTRA or MEGA. Wait for each response first. RapidAPI includes 10 GB per subscription per billing cycle and charges the consumer $1 per additional GB, prorated.

[Open QRKuest on RapidAPI](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) and try the same link with the `ocean` preset for your next poster.
