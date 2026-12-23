// Run with: npm test
import assert from "node:assert/strict";
import { test } from "node:test";

import { articleAllowed, cleanSources, cleanTags } from "../lib/news-rules.js";

const row = (over = {}) => ({
  title: "Acme Polymers public issue opens for bidding",
  summary: "The offer opens today with a price band of Rs 260 to Rs 274.",
  body: ["Bidding runs for three days.", "Allotment follows the close."],
  ...over,
});

test("an ordinary article is shown", () => {
  assert.equal(articleAllowed(row()), true);
});

test("articles stating a grey market premium are not shown, wherever it appears", () => {
  // Real sentences from the archive as it stood on 23 Dec 2026.
  for (const body of [
    "Unofficial grey-market indicators point to a GMP of Rs 98, pointing toward a possible listing value of Rs 196.",
    "The unofficial grey-market premium stands at ₹539.",
    "Informal grey market tracks suggest a GMP of Rs 425, which serves as an unofficial indicator of market sentiment.",
    "Kostak rates were also quoted.",
    "The shares carry an estimated listing price of Rs 1078.",
    "This points to potential listing gains for applicants.",
    "The stock is expected to list at a premium.",
  ]) {
    assert.equal(articleAllowed(row({ body: [body] })), false, body);
  }
  assert.equal(articleAllowed(row({ title: "Acme IPO GMP today" })), false);
  assert.equal(articleAllowed(row({ summary: "Gray-market signals are firm." })), false);
});

test("a factual listing result is not mistaken for a prediction", () => {
  const listed = row({
    title: "Acme Polymers lists at Rs 301 on NSE",
    body: ["The shares opened at Rs 301, a gain of 9.9% over the issue price of Rs 274."],
  });
  assert.equal(articleAllowed(listed), true);
});

test("an article a person has edited since is trusted as read", () => {
  const sebi = row({
    title: "SEBI advises intermediaries not to publish grey market premium",
    updated_at: "2026-12-24T06:00:00+00:00",
  });
  assert.equal(articleAllowed(sebi), true);
  assert.equal(articleAllowed({ ...sebi, updated_at: null }), false);
});

test("nothing is shown for nothing", () => {
  assert.equal(articleAllowed(null), false);
  assert.equal(articleAllowed(undefined), false);
});

test("the gmp tag is dropped and the others are kept", () => {
  assert.deepEqual(cleanTags(["mainboard", "gmp", "GMP", "grey market", "listing", 7]), ["mainboard", "listing"]);
  assert.deepEqual(cleanTags(null), []);
});

test("only https links and paths on this site survive as sources", () => {
  const out = cleanSources([
    { label: "Prospectus", url: "https://nsearchives.nseindia.com/content/ipo/RHP_ACME.zip", kind: "filing" },
    { label: "IPO page", path: "/ipo/acme-polymers-limited", kind: "data", note: "NSE only" },
    { label: "Script", url: "javascript:alert(1)" },
    { label: "Plain http", url: "http://example.com/a" },
    { label: "Off-site path", path: "//evil.example/x" },
    { label: "", url: "https://example.com/" },
    { url: "https://example.com/" },
    "not an object",
  ]);
  assert.equal(out.length, 2);
  assert.equal(out[0].url, "https://nsearchives.nseindia.com/content/ipo/RHP_ACME.zip");
  assert.equal(out[1].path, "/ipo/acme-polymers-limited");
  assert.equal(out[1].note, "NSE only");
  assert.deepEqual(cleanSources("nope"), []);
});
