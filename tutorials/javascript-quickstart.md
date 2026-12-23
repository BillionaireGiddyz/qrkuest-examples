# How to Generate Custom QR Codes in Node.js

Make a high-contrast QR code for a menu card with a blue-to-teal gradient and rounded modules. The example uses Node's built-in `fetch` and writes a PNG only after checking the response headers and file signature.

## Prepare a server-side script

Use Node.js 22 or later. Check BASIC access on the [QRKuest API listing](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) and supply the subscriber application key as `RAPIDAPI_KEY` in your server environment. Never bundle this key into a web page. For a browser preview, call your own authenticated backend.

## Create the menu card

Save as `menu.mjs`, then run `node menu.mjs` in a directory without an existing `menu.png`.

```javascript
import { writeFile } from "node:fs/promises";

const host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com";
const key = process.env.RAPIDAPI_KEY;
if (!key) throw new Error("Set RAPIDAPI_KEY on your server.");

const payload = {
  type: "url",
  data: "https://example.org/menu",
  format: "png",
  size: 768,
  foreground: "#123464",
  background: "#FFFFFF",
  gradient: { type: "linear", end_color: "#006858", angle: 45 },
  module_shape: "rounded",
  eye_shape: "rounded",
  quiet_zone: 4
};

async function saveMenu() {
  const response = await fetch("https://" + host + "/v1/qr/custom", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-RapidAPI-Host": host,
      "X-RapidAPI-Key": key
    },
    body: JSON.stringify(payload),
    signal: AbortSignal.timeout(90_000),
    redirect: "error"
  });
  if (response.status === 429) {
    throw new Error("Check your rate window and monthly quotas.");
  }
  if (response.status !== 200) {
    throw new Error("Request failed with HTTP " + response.status);
  }
  const headers = response.headers;
  if (headers.get("content-type")?.split(";")[0] !== "image/png" ||
      headers.get("x-qr-verified") !== "true" || headers.get("x-qr-size") !== "768") {
    throw new Error("Expected a verified 768 px PNG.");
  }
  const png = Buffer.from(await response.arrayBuffer());
  if (png.subarray(0, 8).toString("hex") !== "89504e470d0a1a0a") {
    throw new Error("Unexpected file type.");
  }
  await writeFile("menu.png", png, { flag: "wx", mode: 0o600 });
  console.log("Saved menu.png");
}

saveMenu().catch(error => {
  console.error(error.code === "EEXIST" ? "menu.png already exists." : error.message);
  process.exitCode = 1;
});
```

Expect a 768 × 768 PNG that scans to `https://example.org/menu`. The gradient starts at `foreground`. An angle of 45 degrees takes the second color toward the bottom right. Keep the white border clear of text and trim marks.

## Handle failures

Check credentials and plan limits for 401 or 403. For 422, choose darker colors or a simpler pattern. If an intermediary removes verification headers, request `response_type: "json"` and check `verified` before decoding `image_base64`. Avoid automatic retries because a previous request may have counted.

This example consumes one Generation and one Request. BASIC allows 100 generations, 100 scans and 300 total requests per month, with one request per second. Space requests by at least one second on BASIC or PRO and at least four seconds on ULTRA or MEGA. Wait for each response first. RapidAPI includes 10 GB per subscription per billing cycle and charges the consumer $1 per additional GB, prorated.

[Explore QRKuest API by Kuest APIs](https://rapidapi.com/BillionaireGiddyz/api/custom-qr-code-generator-with-logo-qrkuest1) and customize the menu URL and colors for your own project.
