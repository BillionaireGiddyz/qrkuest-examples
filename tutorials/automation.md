# Turn a list of links into verified QR images in n8n

Start with one certificate. The [certificate workflow](../workflows/n8n/certificates.json) generates a 1024 px PNG and makes it available for download in n8n. Once it works, switch to a [spreadsheet queue](../workflows/n8n/google-sheets-qr.json) for a small team.

You need n8n and a subscription to [QRKuest API by Kuest APIs](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1). The first example uses one generation and one total request. No separate scan is needed.

## 1. Try a certificate

Import the JSON file in n8n. In **Generate QR**, use **Generic Credential Type → Header Auth**. Set the credential's header name to `X-RapidAPI-Key` and its value to your subscriber key. Compare the existing URL and `X-RapidAPI-Host` with the listing before sending. The [setup guide](../workflows/README.md) includes the expected hostname and access checks.

**Edit records** contains this synthetic input. Use the sample first. It encodes a demonstration address that may not resolve to a real record.

~~~json
{
  "records": [
    {
      "certificate_id": "CERT-024",
      "verification_url": "https://example.org/verify/cert-024"
    }
  ]
}
~~~

Choose **Execute workflow**. After the five-second pacing delay, n8n submits the following body to `POST /v1/qr/generate`.

~~~json
{
  "type": "url",
  "data": "https://example.org/verify/cert-024",
  "size": 1024,
  "format": "png",
  "preset": "print",
  "response_type": "json"
}
~~~

In **Download PNGs**, open the **Binary** tab and save `certificate-CERT-024.png` from the `data` field. Confirm the scan returns your intended link. For a real certificate, point to an existing issuer page that can confirm its status. QRKuest checks that the file decodes. Your registry determines authenticity.

## 2. Follow the data

| Node | What it does |
|---|---|
| Edit records | Supplies the records to process. Replace the full JSON value with your own set when ready. |
| Check records | Rejects duplicates and malformed inputs before API calls. IDs start with a letter or digit, contain at most 48 ASCII letters, digits, hyphens or underscores and are unique ignoring case. URL examples require an HTTPS domain and at most 220 characters. |
| One at a time → Pace requests | Sends a single item through the loop and waits five seconds before each call. A second concurrent workflow would share your quota. |
| Generate QR | Submits JSON with a 90-second timeout. Redirects and automatic retries are disabled. The full response includes its HTTP status so the following node can handle errors. |
| Require verified PNG | Requires HTTP 200, `verified: true`, the expected dimensions, PNG format and MIME type, and an image field with a PNG Base64 prefix. |
| Build PNG | Converts `png` from Base64 to a binary item named `data` and assigns a filename using the record ID. |
| Download PNGs | Returns the finished files together after the loop. Save them before leaving the execution. |

Use up to five records per run. The other downloadable examples have purpose-specific input fields.

- [Tickets](../workflows/n8n/event-tickets.json) take `ticket_id` and `check_in_url`. Use individual links. The check-in system must enforce redemption and prevent reuse.
- [Inventory labels](../workflows/n8n/inventory-labels.json) take `sku` and `item_url`. Use a stable URL so stock changes do not require new labels.
- [Digital business cards](../workflows/n8n/digital-business-cards.json) take `card_id`, `name`, `phone`, `email` and `organization`. The workflow uses `POST /v1/qr/vcard`. Keep phone numbers in international format with a leading plus. Only share approved details.

## 3. Move to a Sheets queue

Import the [Google Sheets workflow](../workflows/n8n/google-sheets-qr.json) separately. Follow [the credential and column mapping steps](../workflows/README.md#set-up-google-sheets-and-drive). Use the [sample CSV](../workflows/n8n/queue.csv) in a dedicated `Queue` tab. Check that the two READY rows have blank file IDs and the other two are on HOLD.

Run once with a private folder in My Drive. Expect `sheet-P-0.png` and `sheet-P-3.png`. After each upload the workflow records the file ID and changes that row to SAVED. Leave completed rows as SAVED. HOLD rows are ignored. Two READY rows use two generation calls and two total requests.

If a file was uploaded but the sheet update failed, inspect the file in Drive and reconcile its ID and status manually. Upload and row updates are separate operations. Repeating a READY row can create a duplicate file and use another generation.

## 4. Recover without resending completed records

- On a 401 or 403, check your credential and plan. On a 422, review the input that failed.
- On a 429, check both rate and monthly quotas. On a timeout or 503, check usage first and respect any Retry-After guidance. A retry can consume another call.
- After an interruption, inspect completed runs of **Build PNG** in the active execution. Save any successful images, then remove completed input records before another run.
- Keep source URLs, generated files and contact data private. Review n8n execution retention, pinned data and destination permissions. Never include customer data in a support message.

BASIC allows 100 generations, 100 scans and 300 total requests per monthly cycle, up to 1024 px and one request per second. PDF requires a paid plan. PRO permits one request per second. ULTRA and MEGA permit 15 per minute. All plans have hard request limits. RapidAPI includes [10 GB of bandwidth per subscription cycle](https://docs.rapidapi.com/docs/connecting-to-an-api#bandwidth-platform-fee) and charges $1/GB prorated beyond that allowance. Check balances before each run. Test a printed sample under actual lighting, distance and size conditions.
