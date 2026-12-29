// Run with: npm test
import assert from "node:assert/strict";
import { test } from "node:test";

import {
  adsAllowedOn,
  adsTxtLine,
  clientId,
  consentRecord,
  mayServe,
  readConsent,
  sellersFile,
  validPublisherId,
  validSlotId,
} from "../lib/ads.js";

const PUB = "pub-1234567890123456"; // shape only; not a real account
const ON = { enabled: true, publisherId: PUB, pathname: "/news", consent: "granted", slotId: "1234567890" };

test("ads never run on a page where a PAN or an account is handled", () => {
  for (const path of [
    "/allotment", "/allotment/", "/allotment?ipo=acme", "/allotment#pan",
    "/account", "/login", "/login?next=/account", "/delete-account", "/configuration",
  ]) {
    assert.equal(adsAllowedOn(path), false, path);
    assert.equal(mayServe({ ...ON, pathname: path }), false, path);
  }
});

test("ads never run on offer documents, APIs, policy pages or error screens", () => {
  for (const path of [
    "/api/doc/acme-limited/rhp", "/api/news", "/api/quote/ACME",
    "/privacy", "/terms", "/contact", "/editorial", "/about", "/faq",
    "/offline.html", "/_not-found", "/some/unknown/page", "", null, undefined,
  ]) {
    assert.equal(adsAllowedOn(path), false, String(path));
  }
});

test("a page nobody listed carries no ads", () => {
  // The allow-list is the point: a new route is ad-free until someone decides otherwise.
  assert.equal(adsAllowedOn("/brand-new-feature"), false);
  assert.equal(adsAllowedOn("/ipo/acme-limited/extra"), false);
  assert.equal(adsAllowedOn("/news/a-story/opengraph-image"), false);
});

test("public content pages are eligible", () => {
  for (const path of ["/", "/ipo", "/ipo/", "/ipo/acme-polymers-limited", "/news", "/news/acme-opens-1a2b3c", "/ipo?page=2"]) {
    assert.equal(adsAllowedOn(path), true, path);
  }
});

test("the kill switch alone turns everything off", () => {
  assert.equal(mayServe(ON), true);
  assert.equal(mayServe({ ...ON, enabled: false }), false);
  // Only the boolean true counts; a truthy string from a mis-set variable does not.
  assert.equal(mayServe({ ...ON, enabled: "true" }), false);
  assert.equal(mayServe({ ...ON, enabled: undefined }), false);
});

test("no ad request without a clear yes", () => {
  assert.equal(mayServe({ ...ON, consent: null }), false);
  assert.equal(mayServe({ ...ON, consent: "denied" }), false);
  assert.equal(mayServe({ ...ON, consent: undefined }), false);
});

test("no ad request without a real publisher id and a real ad unit", () => {
  assert.equal(mayServe({ ...ON, publisherId: "" }), false);
  assert.equal(mayServe({ ...ON, publisherId: "pub-0000000000000000" }), false);
  assert.equal(mayServe({ ...ON, slotId: "" }), false);
  assert.equal(mayServe({ ...ON, slotId: "REPLACE_ME" }), false);
  // Asking about the script alone needs no slot.
  const { slotId, ...scriptOnly } = ON;
  assert.equal(mayServe(scriptOnly), true);
});

test("a publisher id is 'pub-' and sixteen digits, and never the placeholder", () => {
  assert.equal(validPublisherId(PUB), true);
  for (const bad of ["", null, "pub-123", "ca-pub-1234567890123456", "pub-12345678901234567", "pub-0000000000000000", "pub-abcdefghijklmnop", "1234567890123456"]) {
    assert.equal(validPublisherId(bad), false, String(bad));
  }
  assert.equal(clientId(PUB), "ca-pub-1234567890123456");
  assert.equal(clientId("pub-0000000000000000"), null);
  assert.equal(validSlotId("1234567890"), true);
  assert.equal(validSlotId("12ab"), false);
});

test("ads.txt carries exactly Google's line, or nothing", () => {
  assert.equal(adsTxtLine(PUB), "google.com, pub-1234567890123456, DIRECT, f08c47fec0942fa0");
  assert.equal(adsTxtLine(""), null);
  assert.equal(adsTxtLine("pub-0000000000000000"), null);
  assert.equal(adsTxtLine("ca-pub-1234567890123456"), null);
});

test("ads.txt and app-ads.txt answer in plain text, or 404 with no id", async () => {
  const real = sellersFile(adsTxtLine(PUB));
  assert.equal(real.status, 200);
  assert.match(real.headers.get("content-type"), /^text\/plain/);
  assert.equal(await real.text(), "google.com, pub-1234567890123456, DIRECT, f08c47fec0942fa0\n");
  assert.equal(sellersFile(adsTxtLine("")).status, 404);
});

test("stored consent is believed only when clear and recent", () => {
  const now = Date.UTC(2026, 11, 23);
  assert.equal(readConsent(consentRecord("granted", now), now), "granted");
  assert.equal(readConsent(consentRecord("denied", now), now), "denied");
  assert.equal(readConsent(null, now), null);
  assert.equal(readConsent("not json", now), null);
  assert.equal(readConsent(JSON.stringify({ choice: "yes", at: now }), now), null);
  assert.equal(readConsent(JSON.stringify({ choice: "granted" }), now), null);
  // A choice from the future, or older than six months, is asked again.
  assert.equal(readConsent(consentRecord("granted", now + 60000), now), null);
  assert.equal(readConsent(consentRecord("granted", now - 181 * 86400000), now), null);
});

test("anything other than granted is recorded as denied", () => {
  assert.equal(JSON.parse(consentRecord("maybe", 1)).choice, "denied");
});
