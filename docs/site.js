"use strict";

const menu = document.querySelector(".nav-button");
const nav = document.querySelector("#nav");
const dialog = document.querySelector("dialog");
const notice = document.querySelector(".toast");
const tabs = Array.from(document.querySelectorAll('[role="tab"]'));

function closeMenu() {
  menu.setAttribute("aria-expanded", "false");
}

menu.addEventListener("click", () => {
  menu.setAttribute("aria-expanded", String(menu.getAttribute("aria-expanded") !== "true"));
});
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && menu.getAttribute("aria-expanded") === "true") {
    closeMenu();
    menu.focus();
  }
});
document.addEventListener("click", (event) => {
  if (!menu.contains(event.target)) closeMenu();
});
document.addEventListener("focusin", (event) => {
  if (!nav.contains(event.target) && !menu.contains(event.target)) closeMenu();
});

let noticeTimer;
function announce(message) {
  clearTimeout(noticeTimer);
  notice.textContent = message;
  noticeTimer = setTimeout(() => { notice.textContent = ""; }, 3200);
}

async function copy(text, message) {
  try {
    await navigator.clipboard.writeText(text);
    announce(message);
  } catch {
    const box = dialog.querySelector("textarea");
    box.value = text;
    if (!dialog.open) dialog.showModal();
    box.select();
  }
}

document.querySelector("#close").addEventListener("click", () => dialog.close());

// Load only the bundled logo. No QR data or credentials are sent from this page.
const marked = new Set(["professional", "gradient", "midnight", "corporate"]);
const mark = fetch("assets/mark.png", { mode: "same-origin", redirect: "error" })
  .then(async (response) => {
    if (!response.ok || !response.headers.get("content-type")?.startsWith("image/png")) return null;
    const bytes = new Uint8Array(await response.arrayBuffer());
    return btoa(Array.from(bytes, byte => String.fromCharCode(byte)).join(""));
  })
  .catch(() => null);

document.querySelector(".samples").addEventListener("click", async (event) => {
  const button = event.target.closest("button[data-preset]");
  if (!button) return;
  const preset = button.dataset.preset;
  const request = {
    type: "url",
    data: "https://example.org/paper-flight/" + preset,
    format: "png",
    size: 768,
    preset
  };
  if (marked.has(preset)) {
    request.logo_base64 = await mark;
    if (!request.logo_base64) {
      announce("The logo could not load. Reload the page before copying this design.");
      return;
    }
  }
  document.querySelector(".samples .chosen")?.classList.remove("chosen");
  button.classList.add("chosen");
  await copy(JSON.stringify(request, null, 2), "Copied " + preset + " JSON for POST /v1/qr/custom");
});

function show(tab) {
  for (const other of tabs) {
    const active = other === tab;
    other.tabIndex = active ? 0 : -1;
    other.setAttribute("aria-selected", String(active));
    document.getElementById(other.getAttribute("aria-controls")).hidden = !active;
  }
}

tabs.forEach((tab, index) => {
  tab.addEventListener("click", () => show(tab));
  tab.addEventListener("keydown", event => {
    const move = {
      ArrowRight: (index + 1) % tabs.length,
      ArrowLeft: (index + tabs.length - 1) % tabs.length,
      Home: 0,
      End: tabs.length - 1
    };
    if (!Object.hasOwn(move, event.key)) return;
    event.preventDefault();
    const next = tabs[move[event.key]];
    show(next);
    next.focus();
  });
});

document.querySelector(".copy-code").addEventListener("click", () => {
  const code = document.querySelector('[role="tabpanel"]:not([hidden]) code');
  copy(code.textContent, "Copied the " + tabs.find(tab => tab.tabIndex === 0).textContent + " example");
});

// Add simple highlighting while retaining the literal source for copying.
for (const code of document.querySelectorAll(".editor code")) {
  const parts = code.textContent.split(/("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|#!.*|\b(?:from|import|if|or|using|const|try|await|throw|class|return|public|new|true|false|with|as|raise)\b)/g);
  code.replaceChildren(...parts.map((part, index) => {
    if (index % 2 === 0) return part;
    const span = document.createElement("span");
    span.className = part.startsWith("#!") ? "comment" : /^["']/.test(part) ? "literal" : "keyword";
    span.textContent = part;
    return span;
  }));
}

function revealAnchor() {
  const section = document.getElementById(location.hash.slice(1));
  if (section instanceof HTMLDetailsElement) section.open = true;
}
window.addEventListener("hashchange", revealAnchor);
revealAnchor();
