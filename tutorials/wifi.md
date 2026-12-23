# How to Create a Wi-Fi QR Code Programmatically

A guest can scan a Wi-Fi card instead of typing a network name and password. Assume anyone holding the card can recover those credentials.

## Choose safe inputs

Use Python 3.11 or later and install Requests with `python -m pip install requests`. Confirm BASIC access on the [QRKuest API listing](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1). Keep your subscriber key in the server environment as `RAPIDAPI_KEY`.

Use fictional credentials for this exercise. The gateway can retain request and response content in logs. Keep private network passwords and other sensitive credentials out of API calls. If a network must stay confidential, generate its code offline.

## Send the network fields

Save as `guest.py` and run `python guest.py` in a fresh directory. The sample name contains a semicolon and the password contains a comma. Enter the original characters. QRKuest escapes the Wi-Fi payload for you.

```python
import os

import requests

host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com"
key = os.environ["RAPIDAPI_KEY"]
payload = {
    "ssid": "Workshop;Guests",
    "security": "WPA",
    "password": "sample,only-2027",
    "hidden": False,
    "size": 768,
    "format": "png",
    "preset": "classic",
}

try:
    response = requests.post(
        f"https://{host}/v1/qr/wifi",
        headers={"X-RapidAPI-Host": host, "X-RapidAPI-Key": key},
        json=payload, timeout=90, allow_redirects=False,
    )
except requests.RequestException:
    raise SystemExit("No confirmed result. Check usage before retrying.") from None

if response.status_code == 429:
    raise SystemExit("Check the rate window and remaining monthly quotas.")
if response.status_code != 200:
    raise SystemExit(f"Request failed with HTTP {response.status_code}.")
if (response.headers.get("Content-Type", "").split(";")[0] != "image/png"
        or response.headers.get("X-QR-Verified") != "true"
        or not response.content.startswith(b"\x89PNG\r\n\x1a\n")):
    raise SystemExit("Expected a verified PNG.")

with open("guest.png", "xb") as output:
    output.write(response.content)
print("Saved guest.png")
```

Expect a 768 × 768 PNG. A compatible phone can offer a connection to `Workshop;Guests`. The sample network need not exist. Verification checks the encoded Wi-Fi text. It cannot establish whether the network accepts those credentials.

## Diagnose a failed request

Check access on 401 or 403. On 422, check that the SSID fits 32 UTF-8 bytes, that WPA has a password and that `hidden` is a boolean. For an open network set `security` to `nopass` and omit `password`. Check usage before retrying a timeout. Replace the card whenever the guest credentials change.

The call uses one Generation and one Request. BASIC allows 100 generations, 100 scans and 300 total requests per month, with one request per second. Space requests by at least one second on BASIC or PRO and at least four seconds on ULTRA or MEGA. Wait for each response first. RapidAPI includes 10 GB per subscription per billing cycle and charges the consumer $1 per additional GB, prorated.

[Try QRKuest API by Kuest APIs](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) with the fictional network first.
