// Run with: npm test
import assert from "node:assert/strict";
import { test } from "node:test";

import { cleanReport, createLimiter, PER_ADDRESS, sameOrigin, SITE_WIDE } from "../lib/error-log-gate.js";
import { commitBody, sendErrorLog } from "../lib/error-log.js";

test("only this site's own pages may report", () => {
  assert.equal(sameOrigin("https://investor.socialriser.com", "investor.socialriser.com"), true);
  assert.equal(sameOrigin("http://localhost:3333", "localhost:3333"), true);
  assert.equal(sameOrigin("https://evil.example", "investor.socialriser.com"), false);
  assert.equal(sameOrigin(null, "investor.socialriser.com"), false);
  assert.equal(sameOrigin("null", "investor.socialriser.com"), false);
});

test("a report cannot claim another source or carry extra fields", () => {
  const r = cleanReport({ source: "backend", message: "x", level: "fatal", key: "k", where: 5 });
  assert.deepEqual(r, { source: "web", level: "error", message: "x", where: "", detail: "", version: "" });
  for (const bad of [null, [], "x", {}, { message: "  " }, { message: 4 }]) assert.equal(cleanReport(bad), null);
});

test("one address is limited, and its limit ends with the minute", () => {
  const allow = createLimiter();
  for (let i = 0; i < PER_ADDRESS.limit; i += 1) assert.equal(allow("a", 1e6), true);
  assert.equal(allow("a", 1e6), false);
  assert.equal(allow("b", 1e6), true);
  assert.equal(allow("a", 1e6 + PER_ADDRESS.windowMs), true);
});

test("many addresses together meet the site-wide cap", () => {
  const allow = createLimiter();
  let ok = 0;
  for (let i = 0; i < SITE_WIDE.limit + 50; i += 1) ok += allow(`a${i}`, 1e7) ? 1 : 0;
  assert.equal(ok, SITE_WIDE.limit);
});

test("a development server reports nothing", async (t) => {
  const { NODE_ENV } = process.env;
  const realFetch = globalThis.fetch;
  t.after(() => {
    globalThis.fetch = realFetch;
    if (NODE_ENV === undefined) delete process.env.NODE_ENV;
    else process.env.NODE_ENV = NODE_ENV;
    delete globalThis.window;
  });
  let sent = 0;
  globalThis.fetch = async () => ((sent += 1), { ok: true });
  globalThis.window = {}; // the browser's path, which needs no project id
  const report = { source: "web", message: "Boom", where: "/" };

  process.env.NODE_ENV = "development";
  assert.equal(await sendErrorLog(report), false);
  assert.equal(sent, 0);
  process.env.NODE_ENV = "production";
  assert.equal(await sendErrorLog(report), true);
  assert.equal(sent, 1);
});

test("the write carries the key only when there is one", () => {
  const report = { source: "web", message: "Boom", where: "/ipo", detail: "", version: "1" };
  assert.equal("key" in commitBody(report).body.writes[0].update.fields, false);
  const { fields } = commitBody(report, "secret").body.writes[0].update;
  assert.deepEqual(fields.key, { stringValue: "secret" });
});
