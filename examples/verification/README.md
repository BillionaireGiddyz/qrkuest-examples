# Verify a QR against the right workshop

Two tickets are ready for export. Both QR codes scan. The booking record says Workshop A. Will each ticket send its holder to the correct workshop?

| [Workshop A · Match](correct-qr.png) | [Workshop B · Review](swapped-qr.png) |
|:---:|:---:|
| <img src="correct-qr.png" alt="Workshop A QR code" width="240"> | <img src="swapped-qr.png" alt="Workshop B QR code" width="240"> |
| `https://example.org/workshop-a` | `https://example.org/workshop-b` |
| `verified: true` | `verified: false` |

Both 512 px PNGs passed QRKuest’s digital check against their **own** generation inputs. A later mix-up can put either image on the wrong ticket. Use a value from the original booking record for the second check, even if a different tool created the QR. The sample URLs are reserved placeholders.

## Explore without an API key

[Switch the expected workshop](https://kuestapis.pages.dev/verification) or [open the side-by-side image](comparison.png). Both use the same two sample QR codes.

Read [the captured validation responses](results.json). The first letter identifies the image, the second the expected workshop. All four comparisons returned HTTP 200 locally through the QRKuest API. Processing times are observations from that run and vary.

| Image | Expected A | Expected B |
| --- | --- | --- |
| `correct-qr.png` · A | aa · true | ab · false |
| `swapped-qr.png` · B | ba · false | bb · true |

## Try one live comparison

1. Review [QRKuest on RapidAPI](https://kuestapis.pages.dev/rapidapi) and your limits first. BASIC includes 100 generations, 100 scans and 300 total requests per monthly cycle. Separate platform bandwidth terms apply.
2. Set `RAPIDAPI_KEY` in a trusted server environment through your secret manager. Keep it out of browser code, command history, shared files and Git. No sample needs a paid plan.
3. From the repository root choose **one** command. Each compares the chosen file against Workshop A and uses one scan and one overall request. No generation is needed. To try the other image, wait at least five seconds after the response and replace `correct` with `swapped`.

| Client | Command |
| --- | --- |
| [Python 3.11+](python/validate.py) · standard library | `python examples/verification/python/validate.py correct` |
| [Node.js 22+](nodejs/validate.mjs) · built-in fetch | `node examples/verification/nodejs/validate.mjs correct` |
| [Bash and cURL 7.84+](curl/validate.sh) · Python 3 for JSON | `bash examples/verification/curl/validate.sh correct` |

The shell example uses `python3` by default. Set `PYTHON=python` if that is the name of your Python 3 executable.

| Exit | Meaning | Action |
| --- | --- | --- |
| 0 · MATCH | The returned boolean `verified` is true. | Continue to your other document checks. |
| 2 · REVIEW | The image differs from the reference or has no readable QR. | Hold delivery. Check the source row and image. |
| 1 · error | The input, subscription, transport or response prevented a decision. | Hold delivery. Check status, limits and usage before considering another request. |

## What the API compares

Send `POST /v1/qr/validate` with standard Base64 bytes of a **single QR image** and the exact text from your application. The example below shows where the client substitutes the encoded image. No data URI prefix is needed.

```json
{
  "image_base64": "<standard Base64 of correct-qr.png>",
  "expected_data": "https://example.org/workshop-a"
}
```

**Match** · HTTP 200

```json
{"verified": true, "processing_ms": 2.846}
```

**Swapped image** · HTTP 200 with the same expectation

```json
{"verified": false, "processing_ms": 2.475}
```

HTTP 200 means the comparison ran. Only a boolean `true` can pass. Always supply `expected_data` for a comparison. If omitted or null, the API checks readability alone. A trailing slash, changed letter case or extra space can change the result.

For diagnosis, `POST /v1/qr/decode` accepts only the `image_base64` field and returns `data` and `processing_ms` for a readable QR. A blank image returned HTTP 422 with `qr_not_found` during decoding and HTTP 200 with `verified: false` during validation. Each separate decode adds one scan and one request. Treat decoded text as untrusted input.

- Supply a non-animated PNG, JPEG or WebP, up to 4 MiB before Base64 and 4096 px per side. For a PDF or document, extract and isolate the QR image yourself, including its quiet zone.
- On 413, 415 or 422 inspect dimensions, file format and encoding. On 401 or 403 check access. On 429 check the rate window and balances. A timeout can consume quota. Avoid automatic retries.
- QRKuest compares digital content. Your application controls record accuracy, customer identity, ticket redemption and approval. The check does not visit a URL or establish safety, ownership or availability. Test printed samples using the intended camera, paper and size.
- Use synthetic or approved data. Base64 is readable and RapidAPI may retain request details.

## Reproduce the fixtures

The original `POST /v1/qr/custom` request used the Ocean preset. To generate B, change only the last letter of the URL to `b`. Each generation uses one generation and one request including the automatic check.

```json
{"type":"url","data":"https://example.org/workshop-a","preset":"ocean","size":512,"format":"png"}
```

The three clients were checked with local transport substitutions against QRKuest and controlled error fixtures. Subscriber debits require a real consumer account to verify.

[Open the n8n quality-control guide](../../workflows/n8n/qr-before-delivery.md) · [See all endpoints](../../README.md#all-14-endpoints)
