# QRKuest API for Postman

[QRKuest developer guide](https://kuestapis.pages.dev/#api)

[Postman Collection v2.1](QRKuest.postman_collection.json) · [Blank Postman Environment](QRKuest.postman_environment.json) · [Explore QRKuest on RapidAPI](https://kuestapis.pages.dev/rapidapi)

Inspect all 14 operations without sending a request. Expand a request and open its saved example. The 14 successful responses and one URL validation error came from local runs with synthetic data. Their timings describe those captures only. Each scan example includes its own PNG so you can send it independently.

## Send one request

1. Import both JSON files into a private Postman workspace. Select **QRKuest | Local values only**.
2. Check your RapidAPI subscription, transfer usage and counters. Confirm that the request URL and `X-RapidAPI-Host` in the listing both use the public host below.
3. Set these two **local environment values**. The imported values are blank. Keep the shared values blank and avoid global, runner-data or collection overrides.

| Variable | Local value |
|---|---|
| `RAPIDAPI_HOST` | `custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com` without scheme or path |
| `RAPIDAPI_KEY` | Your subscription's application key. Mark sensitive and keep it private. |

4. Open **QR Generation** and select `POST /v1/qr/generate`. Send the unchanged example. The collection inserts the key as an API Key header and waits 4.1 seconds before sending. A blank value or a different host skips the request in current Postman runtimes. If your client lacks `pm.execution.skipRequest`, update it before use.
5. Check HTTP 200, `verified: true`, `format: png` and `width: 512`. The **Visualize** tab renders the PNG inline from Base64 without an external image host. The collection tests validate the included examples. For custom scan inputs, update the expected URL or match assertion in the collection test script first.

Keep TLS verification enabled and automatic redirects off. Avoid shared workspaces, saved responses containing personal data, key exports and console screenshots. Sensitive display masks do not protect exported values.

## Download a file

Change the JSON generation body's `response_type` from `json` to `binary`. Keep `format` as `png` or select `jpeg`, `webp` or `svg`. Use **Send and Download** or save the successful response body to a file with the matching extension. Check the media type and `X-QR-Verified: true`. If the response is JSON with an error, read its status before saving anything. If you already have a JSON success, decode `image_base64` locally to avoid spending a second generation.

A logo PNG is embedded in the custom example. It automatically selects error correction H. The Wi-Fi and contact examples contain synthetic public details. Anyone with a real image can read the encoded information.

## Plan before running the collection

| Folder | Operations | Generation calls | Scan calls | Total requests |
|---|---|---:|---:|---:|
| QR Generation | generate, custom | 2 | 0 | 2 |
| Specialized QR Codes | wifi, vcard, email, whatsapp, sms, location, event | 7 | 0 | 7 |
| QR Decoding and Validation | decode, validate | 0 | 2 | 2 |
| Styles and Configuration | styles, presets, formats | 0 | 0 | 3 |
| **One iteration** | **All operations** | **9** | **2** | **14** |

All examples fit BASIC. Verification is included with generation. The saved 422 example is for inspection only. One sequential iteration requests nine images. Avoid concurrent runners and monitors. The collection waits before each request and stops scheduling after a failed response check. Stop the runner on any transport problem. Review usage before resending a failed or interrupted call.

| Plan | Monthly hard limits for generations / scans / total requests | Rate | Max side | PDF |
|---|---|---|---:|---|
| BASIC | 100 / 100 / 300 | 1/second | 1024 px | No |
| PRO | 1,500 / 1,500 / 4,500 | 1/second | 2048 px | Yes |
| ULTRA | 5,000 / 5,000 / 15,000 | 15/minute | 4096 px | Yes |
| MEGA | 20,000 / 20,000 / 60,000 | 15/minute | 4096 px | Yes |

Check the current plan in RapidAPI. [Bandwidth is billed separately](https://docs.rapidapi.com/docs/connecting-to-an-api#bandwidth-platform-fee). Each subscription includes 10 GB per cycle, then $1/GB prorated. Hard request limits do not cap this fee. Base64 adds roughly one third to the image bytes.

## Troubleshooting

| Result | Action |
|---|---|
| Skipped | Check the selected environment, host and local key. Never paste the key into the request itself. |
| 401 or 403 | Confirm application access, host, plan, dimensions and requested format. |
| 413 or 415 | Reduce the upload or correct its image type and request encoding. |
| 422 | Read the error code. The saved invalid URL example shows the missing scheme. |
| 429 | Check the current rate window and all three monthly counters before trying again. |
| Timeout, 503 or 504 | Check billing and usage first. Wait for any Retry-After interval and avoid automatic retries. |

For support, send only the operation, HTTP status and UTC time to [Kuestapi@gmail.com](mailto:Kuestapi@gmail.com). Keep credentials and payloads private.
