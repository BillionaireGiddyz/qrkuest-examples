# QRKuest API examples

[QRKuest developer guide](https://kuestapis.pages.dev/#examples)

Pick one language and one example. Each invocation sends at most one request to QRKuest API by Kuest APIs and writes a new file in the current directory. Start with `generate` to create `qr.png`, a 512 px code for `https://example.org/workshops`.

## Set up access

1. Open the [QRKuest API listing](https://kuestapis.pages.dev/rapidapi). Confirm your BASIC access, remaining quotas and bandwidth terms. Copy the application key from your RapidAPI app into a server-side secret manager.
2. Inject that key into the process environment as `RAPIDAPI_KEY`. Keep it out of URLs, arguments, log files and source control. Do not run these clients in a browser or expose PHP as a public endpoint.
3. Run one command below from the repository root. Keep generated files out of Git. If you repeat an example, move the previous output first.

| Language | Requirements | Make one PNG |
| --- | --- | --- |
| [Python](python/qrkuest.py) | Python 3.11+, standard library | `python examples/python/qrkuest.py generate` |
| [JavaScript](javascript/qrkuest.mjs) | Node.js 22+, native fetch | `node examples/javascript/qrkuest.mjs generate` |
| [PHP](php/qrkuest.php) | PHP 8.2+ CLI with curl and a trusted CA store | `php examples/php/qrkuest.php generate` |
| [C#](csharp/Program.cs) | .NET 10 SDK | `dotnet run --project examples/csharp -- generate` |
| [cURL](curl/qrkuest.sh) | Bash, cURL 7.84+, base64 and standard Unix utilities | `bash examples/curl/qrkuest.sh generate` |

**Run one command at a time.** Wait for each response. Allow at least one second between calls on BASIC and PRO or four seconds on ULTRA and MEGA. A successful generation checks the digital output and saves a file. The examples require a matching content type and `X-QR-Verified` set to `true`. The logo example also checks for correction level H. Try an actual print proof before ordering a production run.

## Change the example

Replace `generate` in your chosen command with a name below. For example, `node examples/javascript/qrkuest.mjs logo` places the [sample mark](../gallery/mark.png) in a PNG. Supply a different local image by adding its path as a second argument. The clients encode the image as standard Base64 with no data URI prefix.

| Name | What it does | New file |
| --- | --- | --- |
| `generate` | Encode an HTTPS URL directly | `qr.png` |
| `text` | Preserve Unicode text | `hello.png` |
| `telephone` | Encode a phone link | `call.png` |
| `logo` | Embed a Base64 logo using the professional preset | `logo.png` |
| `custom` | Combine a linear gradient and rounded modules | `custom.png` |
| `svg` | Create a scalable vector code | `qr.svg` |
| `jpeg` | Generate a JPEG with the corporate preset | `qr.jpeg` |
| `webp` | Generate a WebP with the ocean preset | `qr.webp` |
| `wifi` | Encode a fictional guest network | `guest.png` |
| `vcard` | Create a contact card | `contact.png` |
| `whatsapp` | Open a WhatsApp draft | `whatsapp.png` |
| `email` | Open an email draft | `email.png` |
| `sms` | Open an SMS draft | `sms.png` |
| `location` | Encode coordinates | `map.png` |
| `event` | Encode a calendar invitation | `event.png` |
| `decode` | Read one QR from `qr.png` | `decoded.json` |
| `validate` | Check `qr.png` against the expected workshop URL | `validated.json` |
| `styles` | Discover shape and color constraints | `styles.json` |
| `presets` | List the available designs | `presets.json` |
| `formats` | Inspect image and scan formats | `formats.json` |

For `decode` and `validate`, append a local file path to replace `qr.png`. A successful HTTP response can contain `"verified":false`. The validation example saves that JSON and returns a nonzero exit code so a pipeline can pause. Treat decoded content as untrusted text. These scripts do not open destinations or send messages.

The Python, JavaScript, PHP and C# clients use [requests.json](requests.json). The cURL script carries the same inputs in its `case` branches. To adapt them, edit the sample `body` values in a private copy. If you change the workshop URL, also change `expected_data` under `validate` to match exactly. C# copies the sample data and logo during build. Use JSON serializers for dynamic fields.

## Protect data and control usage

- BASIC provides 100 Generations, 100 Scans shared by decoding and validation, and 300 total Requests monthly. All calls draw on Requests. Generating and validating one PNG in separate calls uses two Requests, one Generation and one Scan. Built-in generation verification needs no additional call.
- BASIC supports PNG, JPEG, WebP and SVG up to 1024 px. Service-wide format discovery can include formats outside your subscription. Use a PNG, JPEG or WebP for uploads. Logo limits are 1 MiB and 2048 px per side. Scan limits are 4 MiB and 4096 px per side.
- RapidAPI includes 10 GB per subscription per billing cycle. The consumer pays $1 per additional GB prorated, separately from request caps. Check current usage before testing. Avoid running all examples as a batch.
- The gateway can log requests and responses. Use synthetic or approved public data only. Never submit confidential Wi-Fi credentials, private contact details or images containing sensitive metadata. The resulting code exposes its payload to anyone who can scan it.

## Recover from an error

The examples use a 90-second timeout, refuse redirects and do not automatically retry. A rejected or timed-out request may count. Check usage before making another call.

| Result | Next step |
| --- | --- |
| HTTP 401 or 403 | Check the selected RapidAPI app, key, subscription, format and size. |
| HTTP 413, 415 or 422 | Check byte limits, file type, JSON fields, contrast and logo size. |
| HTTP 429 | Pause. Check the rate window and each monthly balance. Wait for the relevant reset before another call. |
| HTTP 503, 504 or interrupted connection | Check remaining quota and any retry guidance. If safe, make one later attempt. |
| No verified file | Inspect the status and content type. If the gateway filters headers, use the [JSON result example](../tutorials/python-quickstart.md). |

For a walkthrough, try [Python with a logo](../tutorials/python-quickstart.md), [Node.js gradients](../tutorials/javascript-quickstart.md), [SVG printing](../tutorials/svg-generation.md), [Wi-Fi cards](../tutorials/wifi.md) or [exact payload validation](../tutorials/qr-validation.md).
