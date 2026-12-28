import test from "node:test";
import assert from "node:assert/strict";
import { hasSharePrice } from "../lib/bars.js";
import { datesAnswer } from "../lib/format.js";

const NSE = {
  status: "listed", symbol: "NSE",
  open_date: "2026-09-17", close_date: "2026-09-21", listing_date: "2026-09-24",
};

test("a listed issue is spoken of in the past", () => {
  const text = datesAnswer(NSE, "2026-12-29");
  assert.match(text, /opened on 17 .* closed on 21 .*The shares listed on 24 /);
  assert.doesNotMatch(text, /expected|opens|closes/);
});

test("an issue that has not listed yet still says expected", () => {
  assert.match(datesAnswer({ ...NSE, status: "upcoming" }, "2026-09-10"), /opens on .* closes on .*Listing is expected on 24 /);
  assert.match(datesAnswer({ ...NSE, status: "open" }, "2026-09-21"), /opened on .* closes on /);
  assert.match(datesAnswer({ ...NSE, status: "closed" }, "2026-09-21"), /opened on .* closed on .*expected/);
  assert.doesNotMatch(datesAnswer({ ...NSE, status: "closed", listing_date: null }, "2026-09-22"), /isting/);
});

test("no share price card for a stock NSE does not trade", () => {
  assert.equal(hasSharePrice(NSE, "2026-12-29"), false);
  // Just listed: the first bar comes in the evening.
  assert.equal(hasSharePrice(NSE, "2026-09-24"), true);
  const traded = { ...NSE, details: { prices: [{ d: "2026-09-24", c: 100 }] } };
  assert.equal(hasSharePrice(traded, "2026-12-29"), true);
  assert.equal(hasSharePrice({ ...traded, status: "closed" }, "2026-12-29"), false);
  assert.equal(hasSharePrice({ ...traded, symbol: null }, "2026-12-29"), false);
});
