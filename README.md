<p align="center">
  <img src="docs/assets/grid.png" width="64" height="64" alt="QRKuest Grid logo">
</p>

# QRKuest API

**Kuest APIs · Powering what developers build.**

Generate branded QR codes with logos, colors and gradients. QRKuest checks each rendered file against the input and embeds your content directly in a static code. You can also compare existing QR images against the exact text or URL your application expects.

[**Explore QRKuest**](https://kuestapis.pages.dev/) · [**Get Your Free API Key**](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1/pricing) · [**Browse the Developer Guide**](https://kuestapis.pages.dev/#examples) · [**View Integration Examples**](examples/README.md)

![QRKuest API examples for developers](docs/assets/banner.png)

[**Download n8n Workflows**](workflows/n8n/) · [**Import Postman Collection**](postman/QRKuest.postman_collection.json) · [Design gallery](#design-gallery) · [Plans and limits](#plans-and-limits)

## A QR code can scan perfectly and still be wrong.

Your booking record says **Workshop A**. Both images below are readable. Only the first contains the registration link for that record.

| Match · Workshop A | Mismatch · Workshop B |
| :---: | :---: |
| <img src="examples/verification/correct-qr.png" width="210" alt="Workshop A QR code"> | <img src="examples/verification/swapped-qr.png" width="210" alt="Workshop B QR code"> |
| `https://example.org/workshop-a` | `https://example.org/workshop-b` |
| HTTP 200 · `verified: true` | HTTP 200 · `verified: false` |

Give `POST /v1/qr/validate` a PNG, JPEG or WebP as `image_base64` and the booking URL as `expected_data`. A false result means the QR differs or cannot be read. Hold the image for review. You can keep your existing QR generator and add this check before sending tickets, certificates or labels.

The comparison uses the reference you supply. It does not check URL safety, validate a whole document or guarantee a physical scan.

[**Try the interactive demo**](https://kuestapis.pages.dev/verification) · [**Compare the two samples**](examples/verification/) · [Python, Node.js and cURL](examples/verification/#try-one-live-comparison) · [n8n quality control](workflows/n8n/qr-before-delivery.md)

## Make your first QR code

1. Open [QRKuest on RapidAPI](https://kuestapis.pages.dev/rapidapi) and review the [subscription terms](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1/pricing). The examples work on BASIC. Pick the application you want to use and locate its `X-RapidAPI-Key` in the request example.
2. Supply that value as `RAPIDAPI_KEY` in a trusted server environment. The [environment template](.env.example) shows the variable names. The scripts read the process environment directly. Keep keys out of browser code, URLs, Git and shared workspaces.
3. From the repository root, run **one** command. Each creates `qr.png` in the current directory. Scan it to read `https://example.org/workshops`.

| Choose your client | Run one request |
| --- | --- |
| [Python 3.11+](examples/python/qrkuest.py) | `python examples/python/qrkuest.py generate` |
| [JavaScript on Node.js 22+](examples/javascript/qrkuest.mjs) | `node examples/javascript/qrkuest.mjs generate` |
| [PHP 8.2+ with curl](examples/php/qrkuest.php) | `php examples/php/qrkuest.php generate` |
| [C# with .NET 10](examples/csharp/Program.cs) | `dotnet run --project examples/csharp -- generate` |
| [Bash with cURL 7.84+](examples/curl/qrkuest.sh) | `bash examples/curl/qrkuest.sh generate` |

To add your own logo, try `python examples/python/qrkuest.py logo path/to/logo.png`. Omit the file path to use the [sample mark](gallery/mark.png). For a print layout use `svg` in place of `generate`. To check the first PNG, run `node examples/javascript/qrkuest.mjs validate qr.png` and inspect `validated.json`. Wait for each response and respect your plan's rate limit.

## Copy a single request

These three standalone snippets each make one request and save a verified PNG. Pick one, create a fresh working directory and supply `RAPIDAPI_KEY` as above. The full clients also handle uploads, catalogs, scan results and plan errors.

<details>
<summary><strong>Python</strong> · Generate a logo QR using Requests</summary>

Install Requests with `python -m pip install requests`. Place your own small PNG beside this script as `mark.png`.

```python
import base64
import os
from pathlib import Path

import requests

host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com"
response = requests.post(
    f"https://{host}/v1/qr/custom",
    headers={"X-RapidAPI-Key": os.environ["RAPIDAPI_KEY"], "X-RapidAPI-Host": host},
    json={
        "type": "url", "data": "https://example.org/workshops",
        "preset": "professional", "size": 768, "response_type": "json",
        "logo_base64": base64.b64encode(Path("mark.png").read_bytes()).decode("ascii"),
    },
    timeout=90,
    allow_redirects=False,
)
if response.status_code != 200:
    raise SystemExit(f"HTTP {response.status_code}. Check access and usage.")
result = response.json()
if result.get("verified") is not True or result.get("format") != "png":
    raise SystemExit("Expected a verified PNG.")
png = base64.b64decode(result["image_base64"], validate=True)
with open("workshop.png", "xb") as output:
    output.write(png)
```

[Follow the Python logo tutorial](tutorials/python-quickstart.md)

</details>

<details>
<summary><strong>JavaScript</strong> · Download a gradient PNG using Node.js</summary>

Save as `guide.mjs` and run `node guide.mjs` on a server with Node.js 22 or later.

```javascript
import { writeFile } from "node:fs/promises";

const host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com";
const key = process.env.RAPIDAPI_KEY;
if (!key) throw new Error("Set RAPIDAPI_KEY on the server.");

const response = await fetch("https://" + host + "/v1/qr/generate", {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    "X-RapidAPI-Host": host,
    "X-RapidAPI-Key": key
  },
  body: JSON.stringify({ type: "url", data: "https://example.org/guide", preset: "ocean" }),
  signal: AbortSignal.timeout(90_000),
  redirect: "error"
});
if (response.status !== 200 || response.headers.get("x-qr-verified") !== "true" ||
    response.headers.get("content-type")?.split(";")[0] !== "image/png") {
  throw new Error("Expected a verified PNG. HTTP " + response.status);
}
await writeFile("guide.png", Buffer.from(await response.arrayBuffer()), {
  flag: "wx", mode: 0o600
});
```

[Customize gradients and modules](tutorials/javascript-quickstart.md)

</details>

<details>
<summary><strong>cURL</strong> · Save a PNG directly from Bash</summary>

Run this as a Bash script with shell tracing disabled. cURL reads the key through standard input.

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 077
host=custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com
key=$RAPIDAPI_KEY
unset RAPIDAPI_KEY
[[ -n "$key" && "$key" != *[![:graph:]]* ]] || exit 2
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
meta=$(printf 'X-RapidAPI-Key: %s\n' "$key" |
  curl -q -sS --max-time 90 --header @- --header "X-RapidAPI-Host: $host" \
    --json '{"type":"url","data":"https://example.org/menu","preset":"emerald"}' \
    --output "$tmp" --write-out '%{http_code}|%{content_type}|%header{x-qr-verified}' \
    "https://$host/v1/qr/generate")
[[ "$meta" == "200|image/png|true" ]] || { echo 'Expected a verified PNG.' >&2; exit 1; }
set -o noclobber
cat "$tmp" > menu-card.png
```

[Generate SVG for print](tutorials/svg-generation.md)

</details>

## Design gallery

Choose a preset by name, then override the foreground, background, gradient, module shape, finder eyes or logo. Each thumbnail opens the full 768 px PNG. The twelve examples encode different sample paths on `example.org`. The sample pages are placeholders.

| Classic | Minimal | Professional | Rounded |
| :---: | :---: | :---: | :---: |
| [![Classic QR](gallery/classic.png)](gallery/classic.png) | [![Minimal QR](gallery/minimal.png)](gallery/minimal.png) | [![Professional QR](gallery/professional.png)](gallery/professional.png) | [![Rounded QR](gallery/rounded.png)](gallery/rounded.png) |
| **Gradient** | **Ocean** | **Emerald** | **Midnight** |
| [![Gradient QR](gallery/gradient.png)](gallery/gradient.png) | [![Ocean QR](gallery/ocean.png)](gallery/ocean.png) | [![Emerald QR](gallery/emerald.png)](gallery/emerald.png) | [![Midnight QR](gallery/midnight.png)](gallery/midnight.png) |
| **Violet** | **Luxury** | **Corporate** | **Print** |
| [![Violet QR](gallery/violet.png)](gallery/violet.png) | [![Luxury QR](gallery/luxury.png)](gallery/luxury.png) | [![Corporate QR](gallery/corporate.png)](gallery/corporate.png) | [![Print QR](gallery/print.png)](gallery/print.png) |

Use **PNG** for general display, **SVG** for scalable layouts, **JPEG** or **WebP** for existing image pipelines, and **PDF** on paid plans for print workflows. Binary responses save directly to a file. Set `response_type` to `json` for Base64, dimensions, QR version, correction level, verification and processing time.

Logos use high error correction. Supply standard Base64 without a data URI prefix. An image can be PNG, JPEG or WebP, up to 1 MiB and 2048 px per side for logos or 4 MiB and 4096 px per side for scans. Keep the quiet zone clear and test a physical proof at its intended size.

## All 14 endpoints

Send JSON to the POST routes. [Sample request bodies](examples/requests.json) show exact field names. Each generation creates one static QR with no QRKuest redirect, branding or service expiry. A linked destination still depends on its owner.

| Method | Path | Use it for |
| --- | --- | --- |
| POST | `/v1/qr/generate` | Text, Unicode, links or telephone numbers |
| POST | `/v1/qr/custom` | Brand colors, styled modules and a logo |
| POST | `/v1/qr/wifi` | [Guest Wi-Fi settings](tutorials/wifi.md) |
| POST | `/v1/qr/vcard` | A contact card |
| POST | `/v1/qr/email` | An email draft |
| POST | `/v1/qr/whatsapp` | A WhatsApp conversation link |
| POST | `/v1/qr/sms` | An SMS draft |
| POST | `/v1/qr/location` | Geographic coordinates |
| POST | `/v1/qr/event` | A calendar invitation |
| POST | `/v1/qr/decode` | Read the text from a raster QR image |
| POST | `/v1/qr/validate` | [Check readability or an exact expected value](tutorials/qr-validation.md) |
| GET | `/v1/styles` | Shapes, gradients and correction levels |
| GET | `/v1/presets` | All twelve design recipes |
| GET | `/v1/formats` | Service-wide output and scan formats |

## Plans and limits

Monthly prices in USD. Review the [current RapidAPI pricing and terms](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1/pricing) before subscribing.

| Plan | Monthly | Generations | Scans | Total requests | Maximum side | PDF | Rate |
| --- | ---: | ---: | ---: | ---: | ---: | :---: | --- |
| BASIC | $0 | 100 | 100 | 300 | 1024 px | — | 1/second |
| PRO | $6.99 | 1,500 | 1,500 | 4,500 | 2048 px | Yes | 1/second |
| ULTRA | $14.99 | 5,000 | 5,000 | 15,000 | 4096 px | Yes | 15/minute |
| MEGA | $39.99 | 20,000 | 20,000 | 60,000 | 4096 px | Yes | 15/minute |

- All three monthly counters have **hard limits with no paid request overages**. Each call counts toward total Requests. A generation uses one Generation, including built-in verification. Decode and validate share Scans. Catalog lookups use only Requests.
- For example, generating one PNG and then validating the downloaded file uses two Requests, one Generation and one Scan. Check your actual plan, remaining balances and reset times in RapidAPI. A rejected request or retry can consume quota.
- RapidAPI includes **10 GB per subscription per billing cycle**. It charges the consumer $1 per additional GB, prorated. This separate fee can apply even with hard request caps. Check any payment requirements before enrollment.
- Send one request at a time. Allow at least one second between calls on BASIC and PRO or four seconds on ULTRA and MEGA. Wait for each response before starting another call.

[**Get Your Free API Key**](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1/pricing) · [**Explore QRKuest on RapidAPI**](https://kuestapis.pages.dev/rapidapi) · [**Developer Website**](https://kuestapis.pages.dev/)

## Postman and n8n

Import the [Postman collection](postman/QRKuest.postman_collection.json) and [blank environment](postman/QRKuest.postman_environment.json). Choose the environment, confirm the host shown in the listing and set the key as a local, unshared value. Inspect saved examples before sending a single request.

[Browse n8n Templates](workflows/n8n/) and import one JSON file into n8n. Select a Header Auth credential for `X-RapidAPI-Key`. Review the manual trigger and the destination before starting with a single sample. Each generated QR uses quota.

| Workflow | What you get |
| --- | --- |
| [Google Sheets to Google Drive](workflows/n8n/google-sheets-qr.json) | Create PNGs for queued rows and record saved results. Requires your own authorized Google connections. |
| [Event tickets](workflows/n8n/event-tickets.json) | Encode your ticket links for scanning at check-in. |
| [Certificates](workflows/n8n/certificates.json) | Point readers to your certificate verification page. |
| [Digital business cards](workflows/n8n/digital-business-cards.json) | Turn sample contact details into vCard codes. |
| [Inventory labels](workflows/n8n/inventory-labels.json) | Generate scannable codes for inventory records. |
| [Quality control before document delivery](workflows/n8n/qr-before-delivery.md) | Compare an existing PNG with a Google Sheets record and flag differences for review. One scan and one request per comparison. |

## Error handling

| Result | What to check |
| --- | --- |
| 200 and `verified` false on validation | The image has no readable QR or the expected text differs. Hold the file for review. |
| 401 or 403 | Check the app, API host, subscription, size and format. |
| 413, 415 or 422 | Check file size, supported image types, input fields and color contrast. |
| 429 | Pause. Check the rate window and each monthly counter before the next call. |
| 503, 504 or a timeout | Check usage and any retry guidance before a later attempt. Avoid automatic resubmission. |

## Privacy and safety

Anyone with a copy can read the data in a static code. Base64 provides no encryption. QRKuest does not fetch encoded links or add scan tracking. A phone may contact the destination when someone scans the code. RapidAPI handles requests and responses and can keep detailed logs. Use synthetic or approved public data in these examples. Keep private credentials, personal records and confidential files out of demos.

## What was checked

All five clients ran 20 examples each against a controlled local API. The checks covered all 14 routes, independent decoding of 75 generated images, validation mismatches, missing keys, existing files, redirects and HTTP errors. The five standalone tutorial snippets also ran locally. C# was compiled with Roslyn and executed on .NET. The SDK project build and subscriber billing were outside these checks.

## Support

Email [Kuestapi@gmail.com](mailto:Kuestapi@gmail.com) with the endpoint, HTTP status and approximate UTC time. Omit keys, images and private data. See [security reporting](SECURITY.md) and [how to contribute](CONTRIBUTING.md).

The [MIT license](LICENSE) covers original example code only. Branding, artwork, the service and its backend are excluded.
