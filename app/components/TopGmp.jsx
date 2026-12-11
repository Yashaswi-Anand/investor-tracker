"use client";

/**
 * Best premium among open issues and among upcoming ones, for one board.
 *
 * Mainboard and SME are different propositions — different lot sizes,
 * different money at risk — so a single "top GMP" across both mostly reports
 * whichever board happens to be running hotter that week. The toggle keeps
 * them separate; Mainboard leads because it is what most readers arrive for.
 *
 * Ranked by GMP as a PERCENTAGE of the price band, not by rupees: ₹60 on a
 * ₹120 issue is a different proposition from ₹60 on a ₹900 one, and ranking
 * by the rupee figure would hand the top spot to the most expensive issue
 * every time.
 *
 * With `bySubscription` (the admin's "Replace GMP with subscription" switch)
 * the same tile ranks by total subscription instead: open issues, and those
 * that closed and await allotment. Upcoming issues have no subscription yet.
 */

import Link from "next/link";
import { useState } from "react";

const BOARDS = [
  { key: "mainboard", label: "Mainboard" },
  { key: "sme", label: "SME" },
];

const boardOf = (ipo) => (ipo.board || "Mainboard").toLowerCase();

const pct = (ipo) =>
  ipo.gmp != null && ipo.price_band_high
    ? (Number(ipo.gmp) / Number(ipo.price_band_high)) * 100
    : null;

const subs = (ipo) =>
  ipo.subscription_total != null && Number(ipo.subscription_total) > 0
    ? Number(ipo.subscription_total)
    : null;

const GMP_MODE = {
  title: "Top GMP (% of price)",
  stages: [
    ["Open", ["open"]],
    ["Upcoming", ["upcoming"]],
  ],
  score: pct,
  empty: "No premium yet",
  value: (ipo) => `${pct(ipo) > 0 ? "+" : ""}${pct(ipo).toFixed(0)}%`,
  hint: (ipo) => `${ipo.name} — GMP ₹${ipo.gmp} on ₹${ipo.price_band_high}`,
};

const SUBS_MODE = {
  title: "Top subscribed",
  stages: [
    ["Open", ["open"]],
    ["Closed", ["closed", "allotment"]],
  ],
  score: subs,
  empty: "No bids yet",
  value: (ipo) => `${subs(ipo).toFixed(subs(ipo) >= 100 ? 0 : 1)}x`,
  hint: (ipo) => `${ipo.name} — subscribed ${subs(ipo).toFixed(2)} times`,
};

function best(ipos, board, statuses, score) {
  const candidates = ipos.filter(
    (i) => boardOf(i) === board && statuses.includes(i.status) && score(i) != null
  );
  if (!candidates.length) return null;
  return candidates.reduce((top, i) => (score(i) > score(top) ? i : top));
}

export default function TopGmp({ ipos, bySubscription = false }) {
  const [board, setBoard] = useState("mainboard");
  const mode = bySubscription ? SUBS_MODE : GMP_MODE;

  return (
    <div className="stat-tile stat-tile-wide">
      <div className="top-gmp-head">
        <div className="k">{mode.title}</div>
        <div className="top-gmp-boards" role="tablist" aria-label="Board">
          {BOARDS.map((item) => (
            <button
              key={item.key}
              type="button"
              role="tab"
              className="board-chip"
              data-active={board === item.key}
              aria-selected={board === item.key}
              onClick={() => setBoard(item.key)}
            >
              {item.label}
            </button>
          ))}
        </div>
      </div>

      <div className="top-gmp">
        {mode.stages.map(([label, statuses]) => {
          const status = statuses[0];
          const ipo = best(ipos, board, statuses, mode.score);
          return ipo ? (
            <Link
              key={status}
              href={`/ipo/${ipo.slug}`}
              className="top-gmp-row"
              title={mode.hint(ipo)}
            >
              <span className="top-gmp-label">{label}</span>
              <span className="top-gmp-name">{ipo.short_name || ipo.name}</span>
              <span className="top-gmp-pct num">
                {mode.value(ipo)}
              </span>
            </Link>
          ) : (
            <div key={status} className="top-gmp-row" data-empty="true">
              <span className="top-gmp-label">{label}</span>
              <span className="top-gmp-name">{mode.empty}</span>
            </div>
          );
        })}
      </div>
    </div>
  );
}
