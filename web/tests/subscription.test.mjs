// Run with: npm test   (node --test, no dependencies)
import assert from "node:assert/strict";
import { test } from "node:test";

import {
  ageText,
  allotmentEstimate,
  bookTotal,
  dailyObservations,
  freshness,
  observations,
  parseExchangeStamp,
  subscriptionView,
} from "../lib/subscription.js";

// Carlsberg India as stored on 23 Dec 2026: columns from one book, total
// from another, category table from a third reading.
const CARLSBERG = {
  status: "allotment",
  subscription_total: 43.540077432146035,
  subscription_qib: 0.81,
  subscription_nii: 19.02,
  subscription_retail: 3.9,
  details: {
    category_bids: {
      at: "21-Dec-2026 19:00:43 IST",
      scope: "nse",
      rows: [
        { key: "qib", bid: 2000874925, offered: 17283777, times: 115.77 },
        { key: "nii", bid: 485973740, offered: 12962834, times: 37.49 },
        { key: "nii_big", bid: 382214035, offered: 8641890, times: 44.23 },
        { key: "nii_small", bid: 103759705, offered: 4320944, times: 24.01 },
        { key: "retail", bid: 147030905, offered: 30246611, times: 4.86 },
      ],
    },
  },
};

test("every figure comes from the one book, not from the columns", () => {
  const view = subscriptionView(CARLSBERG);
  assert.equal(view.source, "book");
  assert.equal(view.qib, 115.77); // the column said 0.81
  assert.equal(view.nii, 37.49); // the column said 19.02
  assert.equal(view.retail, 4.86); // the column said 3.9
  assert.equal(view.total, 43.54);
  assert.equal(view.scope, "nse");
});

test("the total is shares bid over shares offered, never a sum or mean of multiples", () => {
  const total = bookTotal(CARLSBERG.details.category_bids);
  assert.equal(total.bid, 2000874925 + 485973740 + 147030905);
  assert.equal(total.offered, 17283777 + 12962834 + 30246611);
  assert.equal(total.times, 43.54);
  const multiples = [115.77, 37.49, 4.86];
  assert.notEqual(total.times, Math.round(multiples.reduce((a, b) => a + b) * 100) / 100);
  assert.notEqual(total.times, Math.round((multiples.reduce((a, b) => a + b) / 3) * 100) / 100);
});

test("NII's two halves are not counted on top of NII", () => {
  const total = bookTotal(CARLSBERG.details.category_bids);
  const withHalves = total.bid + 382214035 + 103759705;
  assert.notEqual(total.bid, withHalves);
});

test("a stored book total is used as written", () => {
  const book = { rows: [{ key: "retail", times: 0.81 }], total: { bid: 42520383, offered: 204458873, times: 0.21 } };
  assert.deepEqual(bookTotal(book), { bid: 42520383, offered: 204458873, times: 0.21 });
});

test("no total is made up when a category's reservation is missing", () => {
  const book = { rows: [{ key: "qib", bid: 100, offered: 50, times: 2 }, { key: "retail", bid: 300 }] };
  assert.equal(bookTotal(book), null);
  const view = subscriptionView({ subscription_total: 9.9, details: { category_bids: book } });
  // The column may be from another scope and hour: it is not borrowed.
  assert.equal(view.total, null);
  assert.equal(view.qib, 2);
});

test("both exchange scopes are reported, labelled, never blended", () => {
  const view = subscriptionView({
    status: "open",
    details: {
      category_bids: {
        scope: "all",
        at: "23-Dec-2026 14:18:00 IST",
        at_iso: "2026-12-23T14:18:00+05:30",
        rows: [{ key: "retail", times: 0.81 }],
        total: { bid: 42520383, offered: 204458873, times: 0.21 },
        other: { scope: "nse", times: 0.12, at: "23-Dec-2026 14:18:02 IST" },
      },
    },
  });
  assert.equal(view.scope, "all");
  assert.equal(view.total, 0.21);
  assert.deepEqual(view.other, { scope: "nse", times: 0.12, at: "23-Dec-2026 14:18:02 IST" });
});

test("a row with no book falls back to its columns and claims no scope or time", () => {
  const view = subscriptionView({ subscription_total: 2.49, details: {} });
  assert.equal(view.source, "columns");
  assert.equal(view.total, 2.49);
  assert.equal(view.scope, null);
  assert.equal(view.atDate, null);
});

test("zero, null and absent stay three different things", () => {
  const zero = subscriptionView({ details: { category_bids: { rows: [{ key: "qib", bid: 0, offered: 100, times: 0 }] } } });
  assert.equal(zero.qib, 0);
  assert.equal(zero.retail, null);
  const none = subscriptionView({ details: {} });
  assert.equal(none.any, false);
  assert.equal(none.total, null);
});

test("an unknown scope is not guessed", () => {
  const view = subscriptionView({ details: { category_bids: { rows: [{ key: "retail", times: 1.2 }] } } });
  assert.equal(view.scope, null);
});

test("exchange stamps are read as Indian time", () => {
  assert.equal(parseExchangeStamp("22-Dec-2026 17:00:00 IST").toISOString(), "2026-12-22T11:30:00.000Z");
  assert.equal(parseExchangeStamp("07-Sep-2026 12:42").toISOString(), "2026-09-07T07:12:00.000Z");
  assert.equal(parseExchangeStamp("Updated as on null"), null);
  assert.equal(parseExchangeStamp(""), null);
});

const openView = (iso) => ({ any: true, atDate: new Date(iso) });
const OPEN = { status: "open" };

test("a fresh book during bidding hours is live", () => {
  const f = freshness(OPEN, openView("2026-12-23T14:18:00+05:30"), new Date("2026-12-23T14:40:00+05:30"));
  assert.equal(f.state, "live");
  assert.equal(f.ageMinutes, 22);
});

test("an old book while bids are being taken is stale", () => {
  // Wednesday 2:40pm, book from Tuesday's close.
  const f = freshness(OPEN, openView("2026-12-22T17:00:00+05:30"), new Date("2026-12-23T14:40:00+05:30"));
  assert.equal(f.state, "stale");
});

test("last night's closing book is not called stale before the market has had time to move", () => {
  // Wednesday 8:19am: the book is Tuesday's 5pm close, and that is correct.
  const early = freshness(OPEN, openView("2026-12-22T17:00:00+05:30"), new Date("2026-12-23T08:19:00+05:30"));
  assert.equal(early.state, "previous");
  // Wednesday 10:20am: bidding has only just resumed.
  const justOpen = freshness(OPEN, openView("2026-12-22T17:00:00+05:30"), new Date("2026-12-23T10:20:00+05:30"));
  assert.equal(justOpen.state, "previous");
});

test("an evening with no book from that day's session is stale", () => {
  const f = freshness(OPEN, openView("2026-12-22T17:00:00+05:30"), new Date("2026-12-23T20:00:00+05:30"));
  assert.equal(f.state, "stale");
});

test("once bidding has closed the last book is final, however old", () => {
  const f = freshness({ status: "allotment" }, openView("2026-12-21T19:00:43+05:30"), new Date("2026-12-30T12:00:00+05:30"));
  assert.equal(f.state, "final");
});

test("a figure with no source time says so", () => {
  assert.equal(freshness(OPEN, { any: true, atDate: null }).state, "untimed");
  assert.equal(freshness(OPEN, { any: false }).state, "none");
});

// Sagar Defence, as stored: one 5pm book written four times.
const SAGAR = [
  { recorded_at: "2026-12-22T12:02:08+00:00", qib: 0, nii: 0.1, retail: 0.4, total: 0.1 },
  { recorded_at: "2026-12-22T16:06:23+00:00", qib: 0, nii: 0.1, retail: 0.4, total: 0.1 },
  { recorded_at: "2026-12-22T21:39:49+00:00", qib: 0, nii: 0.1, retail: 0.4, total: 0.1 },
  { recorded_at: "2026-12-23T02:49:19+00:00", qib: 0, nii: 0.1, retail: 0.4, total: 0.1 },
];

test("one frozen book is one observation, not a new day", () => {
  assert.equal(observations(SAGAR).length, 1);
  const { days } = dailyObservations(SAGAR);
  assert.deepEqual(days.map((d) => d.date), ["2026-12-22"]);
});

test("the source's time places a snapshot, not the time it was stored", () => {
  // Stored at 02:49 UTC on the 23rd (08:19 IST), observed at 5pm on the 22nd.
  const { days } = dailyObservations([
    { recorded_at: "2026-12-23T02:49:19+00:00", source_at: "2026-12-22T11:30:00+00:00", scope: "all", total: 0.1 },
  ]);
  assert.equal(days[0].date, "2026-12-22");
  assert.equal(days[0].observed, true);
});

test("two reads of the same source instant collapse; a later instant does not", () => {
  const rows = [
    { recorded_at: "2026-12-22T12:02:00+00:00", source_at: "2026-12-22T11:30:00+00:00", total: 0.1 },
    { recorded_at: "2026-12-22T16:06:00+00:00", source_at: "2026-12-22T17:00:00+05:30", total: 0.1 },
    { recorded_at: "2026-12-23T06:00:00+00:00", source_at: "2026-12-23T05:30:00+00:00", total: 0.1 },
  ];
  assert.equal(observations(rows).length, 2);
});

test("a genuine unchanged reading next day is kept when the source dated it", () => {
  const rows = [
    { recorded_at: "2026-12-22T12:00:00+00:00", source_at: "2026-12-22T11:30:00+00:00", total: 5.44 },
    { recorded_at: "2026-12-23T12:00:00+00:00", source_at: "2026-12-23T11:30:00+00:00", total: 5.44 },
  ];
  assert.deepEqual(dailyObservations(rows).days.map((d) => d.date), ["2026-12-22", "2026-12-23"]);
});

test("a change of exchange scope between days is flagged", () => {
  const { mixedScope } = dailyObservations([
    { recorded_at: "2026-12-20T12:00:00+00:00", source_at: "2026-12-20T11:30:00+00:00", scope: "all", total: 2.3 },
    { recorded_at: "2026-12-21T12:00:00+00:00", source_at: "2026-12-21T11:30:00+00:00", scope: "nse", total: 43.5 },
  ]);
  assert.equal(mixedScope, true);
});

test("an allotment estimate is provisional while bidding is open", () => {
  const ipo = { status: "open", details: { category_bids: { rows: [{ key: "retail", times: 0.4 }] } } };
  const est = allotmentEstimate(ipo);
  assert.equal(est.phase, "provisional");
  assert.equal(est.oversubscribed, false);
  assert.equal(est.oneIn, null);
});

test("an oversubscribed category gives odds as a floor, and only after the close is it final", () => {
  const rows = [{ key: "retail", times: 57.6 }, { key: "nii_small", times: 24.01 }];
  const closed = { status: "closed", details: { category_bids: { rows } } };
  assert.deepEqual(allotmentEstimate(closed), { times: 57.6, oversubscribed: true, oneIn: 58, phase: "final" });
  assert.equal(allotmentEstimate(closed, "nii_small").oneIn, 24);
});

test("no estimate without a figure, and none once the issue has listed", () => {
  assert.equal(allotmentEstimate({ status: "open", details: {} }), null);
  assert.equal(allotmentEstimate({ status: "open", details: { category_bids: { rows: [{ key: "retail", bid: 5 }] } } }), null);
  const listed = { status: "listed", details: { category_bids: { rows: [{ key: "retail", times: 3 }] } } };
  assert.equal(allotmentEstimate(listed), null);
  assert.equal(allotmentEstimate({ status: "upcoming", subscription_retail: 2 }), null);
});

test("ages read naturally", () => {
  assert.equal(ageText(22), "22 min");
  assert.equal(ageText(130), "2 h 10 min");
  assert.equal(ageText(60 * 72), "3 days");
});
