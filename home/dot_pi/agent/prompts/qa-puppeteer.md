---
description: Puppeteer headless-browser QA harness (Node) — the stack behind the web surface of the quality-engineer skill. Environment, run command, and the parameterized harness template with the CONFIG block. Load when a round's web surface must be tested de-facto in a real browser. The quality-engineer skill stays generic; this file carries the Puppeteer-specific mechanics.
argument-hint: <task>
---

# QA-PUPPETEER ${1:-the web QA round} ${@:2}

Load for web QA with a real headless browser. The **practice** (what to check,
in what order, the report shape) lives in the `quality-engineer` skill — this
file is only the Puppeteer/Node mechanics: environment, run command, and the
harness template.

## Environment

Node (any current version) with global `puppeteer` (`npm ls -g puppeteer`) and
its Chrome downloaded (`~/.cache/puppeteer`). If missing:
`npm install -g puppeteer && npx puppeteer browsers install chrome`.

The harness is a parameterized script written to `/tmp/qa-browser.js` — **never
committed to the project repo** (the repo stays dependency-free). It is fully
driven by a `CONFIG` block: fill in the app's login flow, page list, form
selectors, and an API probe. Run it with:

```bash
NODE_PATH="$(npm root -g)" \
QA_URL=http://127.0.0.1:PORT QA_TOKEN=<credential> \
node /tmp/qa-browser.js
```

It exits 0 only when every check is green, writes `/tmp/qa-fail.png` on any
failure, and prints one PASS/FAIL line per check. The QA report quotes these
lines verbatim.

## Harness template (fill CONFIG; keep the engine)

```js
#!/usr/bin/env node
// qa-browser.js — de-facto browser QA harness (Puppeteer, headless).
// Fill CONFIG for the app under test, then:
//   NODE_PATH="$(npm root -g)" QA_URL=http://127.0.0.1:PORT QA_TOKEN=<cred> node qa-browser.js
// Exit 0 = all checks green; 1 = any red. Screenshot to /tmp/qa-fail.png on failure.
const puppeteer = require("puppeteer");

// ---- CONFIG: the only project-specific part. Read the app's real HTML for
// selectors (form[action=...], input[name=...]) — never guess a selector. ----
const CONFIG = {
  baseUrl: process.env.QA_URL || "http://127.0.0.1:8080",

  // Login flow (form-based session cookie; adapt to your app's auth)
  login: {
    path: "/login",                        // page hosting the credential form
    credentialField: 'input[name="token"]',// credential input selector
    submit: 'button[type="submit"]',       // submit button selector
    errorSelector: ".login-error",         // shown on wrong credentials ("" = skip)
    wrongCredential: "definitely-wrong",   // value guaranteed to fail
    redirectAfter: "/",                    // expected URL after success
  },

  // Authenticated pages: 200, lang attribute, no template error
  pages: ["/", "/status", "/records", "/plan", "/foods", "/review"],

  // API endpoints for the auth contract (401 without, 200 with Bearer)
  apiProbe: { path: "/api/today" },

  // Data forms: fill fields, submit, then verify via authenticated API/DOM.
  // kind "select" picks an <option>; kind "value" sets input value + input event.
  forms: [
    {
      name: "primary data form",
      actionSelector: 'form[action="/log/workout"]',
      fields: [
        ['select[name="session_type"]', "select", "strength_a"],
        ['select[name="set_0_exercise"]', "select", "Squat"],
        ['input[name="set_0_reps"]', "value", "5"],
        ['input[name="day"]', "value", process.env.QA_DAY || "2025-01-01"],
      ],
      // Returns { ok, detail }. Usually: authenticated fetch to an API that
      // mirrors the form, assert the submitted row exists.
      verify: async (page, token, baseUrl) => {
        const body = await page.evaluate(async (b, t) => {
          const r = await fetch(b + "/api/today", { headers: { Authorization: "Bearer " + t } });
          return r.ok ? await r.json() : null;
        }, baseUrl, token);
        const day = process.env.QA_DAY || "2025-01-01";
        const hit = (body && body.workouts || []).find((w) => w.day === day);
        return { ok: !!(hit && hit.sets && hit.sets.length), detail: hit ? JSON.stringify(hit.sets[0]) : "no row" };
      },
    },
    // Add one entry per data form the app has (weight, meals, settings, ...).
  ],
};
// ----------------------------------------------------------------------------

const results = [];
let browserErrors = [];
function check(name, ok, detail = "") {
  results.push({ name, ok, detail });
  console.log(`${ok ? "PASS" : "FAIL"}  ${name}${detail ? `  (${detail})` : ""}`);
}

// --no-sandbox: required on Ubuntu 23.10+ / ALPHA distros where AppArmor blocks
// unprivileged user namespaces (Chromium then cannot create its sandbox and
// dies with "No usable sandbox!"). The harness only ever opens the LOCAL app
// under test — never untrusted content — so the trade-off is fine. Do NOT add
// --no-sandbox to a browser that navigates the open web.
const launchArgs = ["--no-sandbox", "--disable-setuid-sandbox"];

(async () => {
  const browser = await puppeteer.launch({ headless: true, args: launchArgs });
  const page = await browser.newPage();
  page.on("console", (m) => { if (m.type() === "error") browserErrors.push(m.text()); });
  page.on("pageerror", (e) => browserErrors.push(String(e)));

  try {
    const L = CONFIG.login;

    // 1. Anonymous visit must redirect to login (never raw 401 JSON)
    await page.goto(CONFIG.baseUrl + "/", { waitUntil: "networkidle0" });
    check("anonymous visit redirects to login",
      page.url().endsWith(L.path), `final=${page.url()}`);

    // 2. Wrong credential: error shown, still on login
    await page.type(L.credentialField, L.wrongCredential);
    await Promise.all([
      page.waitForNavigation({ waitUntil: "networkidle0", timeout: 10000 }).catch(() => {}),
      page.click(L.submit),
    ]);
    const hasError = L.errorSelector === "" || (await page.$(L.errorSelector)) !== null;
    check("wrong credential shows error", hasError && page.url().endsWith(L.path));

    // 3. Right credential: session cookie set, lands on redirectAfter
    await page.$eval(L.credentialField, (el, v) => { el.value = v; }, process.env.QA_TOKEN || "");
    await Promise.all([
      page.waitForNavigation({ waitUntil: "networkidle0", timeout: 10000 }),
      page.click(L.submit),
    ]);
    check("login lands on the app", page.url() === CONFIG.baseUrl + L.redirectAfter,
      `final=${page.url()}`);

    // 4. Every page: 200, lang attribute, no template error in the body
    for (const p of CONFIG.pages) {
      const r = await page.goto(CONFIG.baseUrl + p, { waitUntil: "networkidle0" });
      const html = await page.content();
      const lang = (html.match(/lang="([a-z]{2})"/) || [])[1];
      const ok = r.status() === 200 && lang && !html.includes("template error");
      check(`GET ${p} renders`, ok,
        `status=${r.status()} lang=${lang || "?"} bytes=${html.length}`);
    }

    // 5. Each configured form: fill, submit, verify
    const TOKEN = process.env.QA_TOKEN || "";
    for (const f of CONFIG.forms) {
      await page.goto(CONFIG.baseUrl + "/", { waitUntil: "networkidle0" });
      for (const [sel, kind, val] of f.fields) {
        if (kind === "select") await page.select(sel, val);
        else await page.$eval(sel, (el, v) => { el.value = v; el.dispatchEvent(new Event("input", { bubbles: true })); }, val);
      }
      await Promise.all([
        page.waitForNavigation({ waitUntil: "networkidle0", timeout: 10000 }),
        page.click(f.actionSelector + " button[type=\"submit\"]"),
      ]);
      const r = await f.verify(page, TOKEN, CONFIG.baseUrl);
      check(`${f.name} writes data`, r.ok, r.detail);
    }

    // 6. API auth contract: no credential → 401, Bearer → 200
    const noAuth = await page.evaluate(async (b) => (await fetch(b + CONFIG.apiProbe.path)).status, CONFIG.baseUrl);
    check("API without credential is 401", noAuth === 401, `code=${noAuth}`);

    // 7. Zero console/page errors while exercising the whole app
    check("no console/page errors", browserErrors.length === 0, browserErrors.join(" | "));
  } catch (e) {
    check("harness ran without exceptions", false, String(e).slice(0, 300));
  }

  const failed = results.filter((r) => !r.ok);
  if (failed.length) await page.screenshot({ path: "/tmp/qa-fail.png", fullPage: true }).catch(() => {});
  await browser.close();
  console.log(`\n${results.length - failed.length}/${results.length} checks green`);
  process.exit(failed.length ? 1 : 0);
})();
```

## Notes

- Sandbox: on Ubuntu 23.10+ / any distro with AppArmor userns restrictions,
  Chromium fails with "No usable sandbox!" unless launched with `--no-sandbox`
  (the template already does). The harness only ever opens the local app under
  test — never untrusted content — so this is an acceptable trade-off; do not
  add `--no-sandbox` to a browser that navigates the open web.
- Adapting CONFIG: read the app's actual HTML for selectors
  (`form[action=...]`, `input[name=...]`) — never guess; a wrong selector is a
  false FAIL. Add pages and form entries as the app grows. Keep the engine's
  four invariants: assert body content, not just status codes; capture console
  errors; screenshot on failure; exit non-zero on any red.

Everything in English.
