// Server-side Node.js 22+. This example sends at most one request.
import { readFile, stat, writeFile } from "node:fs/promises";
import { existsSync } from "node:fs";
import { Buffer } from "node:buffer";

const host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com";
const recipes = JSON.parse(await readFile(new URL("../requests.json", import.meta.url), "utf8"));

function stop(message) {
  console.error(message);
  process.exit(1);
}

async function main() {
  const [name, source, extra] = process.argv.slice(2);
  if (!Object.hasOwn(recipes, name) || extra !== undefined) {
    stop("Choose one example: " + Object.keys(recipes).join(", "));
  }
  const { path, body, upload, file } = recipes[name];
  if (source && !upload) stop("Only logo, decode and validate accept a file.");
  if (existsSync(file)) stop("Move the existing output before making another call.");

  const key = process.env.RAPIDAPI_KEY;
  if (!key || /[^\x21-\x7e]/.test(key)) stop("Set RAPIDAPI_KEY in the server environment.");
  if (upload) {
    const logo = name === "logo";
    const input = source ?? (logo ? new URL("../../gallery/mark.png", import.meta.url) : "qr.png");
    const { size } = await stat(input);
    if (!size || size > (logo ? 1 : 4) * 1024 * 1024) {
      stop("Use a logo up to 1 MiB or a scan image up to 4 MiB.");
    }
    body[upload] = (await readFile(input)).toString("base64");
  }

  const headers = { "X-RapidAPI-Key": key, "X-RapidAPI-Host": host };
  if (body) headers["Content-Type"] = "application/json";
  const response = await fetch("https://" + host + path, {
    method: body ? "POST" : "GET",
    headers,
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(90_000),
    redirect: "error"
  });
  if (response.status !== 200) {
    const hint = {
      401: "Check the key and application.",
      403: "Check access, size and format.",
      422: "Review the upload, input fields or contrast.",
      429: "Check remaining quotas and reset times before another request."
    }[response.status] ?? "Check usage before retrying.";
    stop("HTTP " + response.status + ". " + hint);
  }

  const mime = response.headers.get("content-type")?.split(";")[0];
  const bytes = Buffer.from(await response.arrayBuffer());
  if (!bytes.length || bytes.length > 6 * 1024 * 1024) stop("Unexpected response length.");
  let mismatch = false;
  if (file.endsWith(".json")) {
    if (mime !== "application/json") stop("Expected JSON.");
    const result = JSON.parse(bytes.toString("utf8"));
    if (!result || typeof result !== "object" || Array.isArray(result)) stop("Expected an object.");
    if (name === "decode" && typeof result.data !== "string") stop("Expected decoded text.");
    if (name === "validate") {
      if (typeof result.verified !== "boolean") stop("Expected a verification result.");
      mismatch = !result.verified;
    }
  } else {
    const format = body.format ?? "png";
    const expected = format === "svg" ? "image/svg+xml" : "image/" + format;
    if (mime !== expected || response.headers.get("x-qr-verified") !== "true") {
      stop("Expected a verified image of the requested type.");
    }
    if (name === "logo" && response.headers.get("x-qr-error-correction") !== "H") {
      stop("Expected high error correction.");
    }
  }

  await writeFile(file, bytes, { flag: "wx", mode: 0o600 });
  console.log("Saved " + file);
  if (mismatch) stop("No readable QR matched the expected text.");
}

main().catch(() => stop("File or transport error. Check paths and usage before retrying."));
