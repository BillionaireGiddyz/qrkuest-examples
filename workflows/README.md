# QRKuest API workflows for n8n

[QRKuest developer guide](https://kuestapis.pages.dev/#workflows)

Generate PNG files or compare an existing QR with a trusted reference. Each template starts with a **Manual Trigger** and runs one item at a time. To try the smallest example, start with [certificate verification](n8n/certificates.json). It needs only a RapidAPI credential.

| Workflow | Input | Output | Calls with the included data |
|---|---|---|---:|
| [Event tickets](n8n/event-tickets.json) | Ticket IDs and individual check-in links | Two 768 px midnight PNGs | 2 |
| [Certificate verification](n8n/certificates.json) | Certificate ID and registry URL | One 1024 px print PNG | 1 |
| [Digital business cards](n8n/digital-business-cards.json) | Public name, phone, email and organization | One 768 px vCard PNG | 1 |
| [Inventory labels](n8n/inventory-labels.json) | Stock codes and item URLs | Two 512 px classic PNGs | 2 |
| [Google Sheets to Drive](n8n/google-sheets-qr.json) | [Sample queue](n8n/queue.csv) with two READY rows | Two 768 px professional PNGs in your folder and file IDs in the sheet | 2 |
| [Quality control before document delivery](n8n/qr-before-delivery.json) | One selected record from the [quality sheet](n8n/quality-check.csv) | MATCH or REVIEW written to the selected row | 1 per run |

All examples fit BASIC. The first four end in **Download PNGs**. They do not send email, publish files or require Google access. Sheets to Drive writes to Google Drive and updates a sheet you select. For the sixth workflow use the [separate quality-control guide](n8n/qr-before-delivery.md). It reads and updates a dedicated sheet and calls validation only.

## Import and connect the five generation workflows

1. Download one workflow JSON file. In n8n create a workflow and use **Import from File**. Use a current installation with the built-in Code, HTTP Request, Wait, Loop Over Items and Convert to File nodes.
2. Open [QRKuest API on RapidAPI](https://kuestapis.pages.dev/rapidapi). Review the plan and remaining balances. Check that the request URL and `X-RapidAPI-Host` in the snippet both use `custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com`. Stop if they differ from the imported **Generate QR** node.
3. In that node select **Generic Credential Type → Header Auth**. Create or select a credential called **QRKuest**. Set its header **Name** to `X-RapidAPI-Key` and its **Value** to your own subscriber key. The node already supplies the public host header. Keep your key in n8n Credentials. There are no embedded keys or account bindings.
4. In **Edit records**, review the JSON before selecting **Execute workflow**. For Sheets, follow the setup below instead. Do not run multiple copies, retry an unfinished execution or send other requests using the same quota while the workflow runs.
5. For downloadable templates, open **Download PNGs → Binary → data** and save each file during the current execution. Check the destination and scan a proof at the intended print size. The [automation tutorial](../tutorials/automation.md) explains the file checks and recovery steps.

## Set up Google Sheets and Drive

Use a dedicated spreadsheet and a restricted **My Drive** folder. Verify its inherited sharing permissions. The workflow never requests a public sharing link.

1. Create a tab named `Queue`. Import [queue.csv](n8n/queue.csv) there using plain text for the IDs. Keep row 1 as `id,url,status,file_id`. Keep IDs unique even across completed rows.
2. Open **Choose storage** and supply `spreadsheetId` and `folderId` as IDs only. Copy the text after `/spreadsheets/d/` up to the next slash and the text after `/folders/` before any query string. Both settings start blank.
3. Select a Google Sheets OAuth2 credential with access to this spreadsheet in **Read queue** and **Mark saved**. Select a Google Drive OAuth2 credential in **Store private PNG**. Use accounts with only the access needed. Recheck that **Mark saved** matches on `id` and updates `status` and `file_id`. If n8n refreshes the column mapping, restore the three values shown below.
4. Run once. Review **Saved rows** and confirm every new Drive ID against the file in your folder before the next run. Leave the sheet unchanged during execution.

| Column | Value used by Mark saved |
|---|---|
| `id` | `{{ $json.id }}` as the matching key |
| `status` | Literal `SAVED` |
| `file_id` | `{{ $json.file_id }}` from the upload |

The workflow reads the queue, skips `HOLD` and `SAVED`, and rejects duplicate IDs, more than five READY rows, or a READY row with an existing file ID before sending any QR request. A queue with no eligible rows sends nothing. An interrupted upload or a failed row update can leave a file in Drive without a matching `SAVED` row. Inspect Drive first and reconcile that row manually. Never rerun the whole queue blindly.

## Limits and privacy

Each generated image uses one generation and one total request, including the finished-file check. Quality control instead uses one scan and one request for an existing image. A five-second Wait runs before each QRKuest request, including the first. Automatic retries and redirects are off. Keep one execution active across all six templates.

BASIC has 100 generations, 100 scans and 300 total requests per monthly cycle, one request per second, up to 1024 px and no PDF. PRO permits one request per second. ULTRA and MEGA permit 15 per minute. All plans use monthly hard limits. [RapidAPI bandwidth](https://docs.rapidapi.com/docs/connecting-to-an-api#bandwidth-platform-fee) is separate, with 10 GB per subscription cycle included and $1/GB prorated after that. Check your current terms before sending.

Treat URLs, contact information, Base64 and image files as readable data. Use synthetic inputs first. The templates request no retained execution data. Check instance retention, manual execution settings, pinning and Google permissions separately. Store sensitive access checks on your server. For support, contact [Kuestapi@gmail.com](mailto:Kuestapi@gmail.com) with only the workflow name, UTC time and HTTP status.

## Verification scope

The exports were checked with the n8n workflow SDK. A local harness exercised the embedded JavaScript, the built-in loop and file conversion operations and the QR API with synthetic inputs. Google storage and sheet updates were simulated. Test the permissions, mappings and downloads in your n8n instance before using production data.
