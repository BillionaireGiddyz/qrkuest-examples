# QR Code Quality Control Before Document Delivery

Compare a small QR image with a trusted destination in a Google Sheets row. A scan that opens the wrong workshop should pause a ticket run. You can use the same step with images rendered by an existing label or certificate system.

[Workflow JSON](qr-before-delivery.json) · [Two example records](quality-check.csv) · [View the original images and responses](../../examples/verification/)

## Before you run

The manual template reads a dedicated Google sheet, submits **one** QR image and its expected URL to QRKuest through RapidAPI, then updates the selected record’s status. It does not send tickets or extract QR codes from PDFs. For a document, supply a separate crop with one QR and its quiet zone intact.

- Use your own n8n installation, Google Sheets credential and [RapidAPI subscription](https://kuestapis.pages.dev/rapidapi). BASIC supports this example. Each execution that reaches validation uses one scan and one request. Separate bandwidth terms apply. Check your remaining balances first.
- Start with synthetic data. Base64 can be read by anyone with sheet access. Google, n8n and RapidAPI process data in this workflow. Check sharing, credential access and execution retention before using real records.
- Each sample cell contains one small 512 px PNG as standard Base64. Google Sheets limits a cell to 50,000 characters, roughly 37.5 kB of image data. This demo accepts PNG only and enforces the cell limit. The [API itself](../../examples/verification/#what-the-api-compares) also accepts JPEG and WebP.

## Set up once

1. Create a restricted test spreadsheet and import [quality-check.csv](quality-check.csv) as plain text into a tab named **Quality**. Preserve the exact headers `id,expected_url,image_base64,status`. Keep the Base64 values on a single line without a data URI prefix.
2. In n8n choose **Import from File** and select [qr-before-delivery.json](qr-before-delivery.json). Open **Select one record**. Supply the spreadsheet ID from the URL between `/spreadsheets/d/` and the next slash. Start with record ID `QR-101`.
3. Select a Google Sheets OAuth2 credential authorized for this test spreadsheet in **Read quality sheet** and **Record outcome**. Confirm the update matches on `id` and maps only `id` to `{{ $json.id }}` and `status` to `{{ $json.status }}`. Keep IDs unique and leave the sheet unchanged during a run.
4. In **Validate QR** confirm the request goes to `https://custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com/v1/qr/validate`. Select **Generic Credential Type → Header Auth**. Use `X-RapidAPI-Key` as the header name and your subscriber key as its value. Store it in Credentials only.
5. Run manually once. Inspect **Confirm sheet write** and the row. If desired, select `QR-102` for a second run. Use one execution at a time. The workflow waits five seconds before each request and has automatic retries disabled.

## Expected results

| Selected record | Expected value | PNG actually contains | Sheet update and branch |
| --- | --- | --- | --- |
| QR-101 | Workshop A | Workshop A | MATCH · Continue to your checks |
| QR-102 | Workshop A | Workshop B | REVIEW · Flag for manual review |

The Google sheet is the source of the expected URL. Never copy that field from the decoded image. Only a selected, unique `READY` row is eligible. Only HTTP 200 with boolean `verified: true` and a confirmed row update reaches **Continue to your checks**. A false result may mean an unreadable QR or different content. Keep manual review separate from delivery.

Any error should leave the document on hold. A write can succeed even if n8n times out. Inspect the sheet and RapidAPI usage before repeating anything. Reconcile the source URL and actual image before returning a row to `READY`. For a production integration, bind approvals to the specific record and image version, and invalidate them when either changes.

This check cannot validate the business record, authenticate a credential, check URL safety or guarantee a physical scan. Test a real print or device separately.

## Local verification

The workflow passed the n8n workflow SDK’s structural validation. The embedded JavaScript was exercised with both real sample images, local QRKuest results and simulated Google Sheets operations, including error branches. Google permissions, the full n8n runtime, live subscription accounting and real sheet updates need testing in your own environment.
