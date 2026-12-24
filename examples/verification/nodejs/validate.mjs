// Node.js 22+. Run on a server, keeping the subscriber key out of browser code.
import { readFile } from "node:fs/promises";

const host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com";
const expected = "https://example.org/workshop-a";

async function compare(png, key) {
  if (!png.length || png.length > 4 * 1024 * 1024) throw new Error();
  const response = await fetch("https://" + host + "/v1/qr/validate", {
    method: "POST",
    redirect: "error",
    signal: AbortSignal.timeout(90_000),
    headers: {
      "Content-Type": "application/json",
      "X-RapidAPI-Key": key,
      "X-RapidAPI-Host": host,
    },
    body: JSON.stringify({
      image_base64: png.toString("base64"),
      expected_data: expected,
    }),
  });
  if (response.status !== 200) {
    console.error("HTTP " + response.status + ". Check access and quota.");
    throw new Error();
  }
  if (response.headers.get("content-type")?.split(";")[0] !== "application/json") {
    throw new Error();
  }
  const result = await response.json();
  if (typeof result?.verified !== "boolean") throw new Error();
  return result.verified;
}

const sample = process.argv[2];
const key = process.env.RAPIDAPI_KEY;
if (process.argv.length !== 3 || !["correct", "swapped"].includes(sample)) {
  console.error("Choose one sample: correct or swapped.");
  process.exitCode = 1;
} else if (!key || /[^!-~]/.test(key)) {
  console.error("Set RAPIDAPI_KEY on the server.");
  process.exitCode = 1;
} else {
  try {
    const png = await readFile(new URL("../" + sample + "-qr.png", import.meta.url));
    const match = await compare(png, key);
    console.log(match ? "MATCH" : "REVIEW");
    process.exitCode = match ? 0 : 2;
  } catch {
    console.error("Could not verify the image. Hold the file and check usage.");
    process.exitCode = 1;
  }
}
