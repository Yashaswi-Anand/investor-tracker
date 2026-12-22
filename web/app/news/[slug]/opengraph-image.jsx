import { readFile } from "node:fs/promises";
import { join } from "node:path";
import { ImageResponse } from "next/og";
import { SITE } from "../../../lib/config";
import { getIpoBySlug } from "../../../lib/data";
import { fmtDate } from "../../../lib/format";
import { getNewsPost } from "../../../lib/news";

/**
 * The article's image: a branded card drawn here, never a publisher's photo.
 *
 * Served at /news/{slug}/opengraph-image. It is the share preview (Next wires
 * it into the page's og:image), the picture at the top of the article, the
 * thumbnail on the news list, and the image the app shows.
 *
 * Cached for a day: the card is a snapshot of the story when it was written,
 * and the news list asks for one per article, so rendering on every request
 * would cost a render per thumbnail per visitor.
 *
 * The rupee sign needs a font that has it: the built-in one does not. So
 * the card fetches Noto Sans from Google Fonts, cut down to the characters
 * this card uses, once per render (and the card is cached for a day). If
 * that fetch fails the card falls back to the built-in font and writes
 * "Rs", because a box where the currency should be is worse than two
 * letters.
 *
 * No GMP: the grey market premium is not shown on cards (see the GMP
 * visibility setting); the figures are our own issue data.
 */

export const revalidate = 86400;
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";
export const alt = "IPO Investor news";

const C = {
  ink: "#0b3f53",
  deep: "#0f5d7a",
  mid: "#2e728b",
  mist: "#f2f6f7",
  soft: "#cde0e7",
  gain: "#7ee2a8",
  loss: "#ffb4a8",
};

let logoCache;
async function logo() {
  if (logoCache !== undefined) return logoCache;
  try {
    const png = await readFile(join(process.cwd(), "public", "icons", "icon-192.png"));
    logoCache = `data:image/png;base64,${png.toString("base64")}`;
  } catch {
    logoCache = null;
  }
  return logoCache;
}

/**
 * Noto Sans at `weight`, holding only the characters in `text`, as a TTF
 * for the image renderer. Null if Google Fonts cannot be reached.
 */
async function notoSans(weight, text) {
  try {
    const css = await (
      await fetch(
        `https://fonts.googleapis.com/css2?family=Noto+Sans:wght@${weight}&text=${encodeURIComponent(text)}`,
        { signal: AbortSignal.timeout(4000) }
      )
    ).text();
    const url = css.match(/src: url\((.+?)\) format\('(opentype|truetype)'\)/)?.[1];
    if (!url) return null;
    const res = await fetch(url, { signal: AbortSignal.timeout(4000) });
    return res.ok ? await res.arrayBuffer() : null;
  } catch {
    return null;
  }
}

const money = (sign) => (n) => `${sign}${Number(n).toLocaleString("en-IN")}`;

/** Up to four figures for the bottom row, from our own IPO data. */
function stats(ipo, rs) {
  if (!ipo) return [];
  const out = [];
  if (ipo.price_band_low != null && ipo.price_band_high != null) {
    out.push({
      label: "Price band",
      value:
        ipo.price_band_low === ipo.price_band_high
          ? rs(ipo.price_band_high)
          : `${rs(ipo.price_band_low)}–${Number(ipo.price_band_high).toLocaleString("en-IN")}`,
    });
  }
  if (ipo.listing_price != null && ipo.listing_gain_pct != null) {
    const g = Number(ipo.listing_gain_pct);
    out.push({
      label: "Listing gain",
      value: `${g > 0 ? "+" : ""}${g.toFixed(1)}%`,
      tone: g >= 0 ? C.gain : C.loss,
    });
  }
  if (ipo.subscription_total != null && Number(ipo.subscription_total) > 0) {
    out.push({ label: "Subscribed", value: `${Number(ipo.subscription_total).toFixed(2)}x` });
  }
  if (ipo.listing_date && (ipo.status === "closed" || ipo.status === "listed")) {
    out.push({ label: "Listing", value: fmtDate(ipo.listing_date, true) });
  } else if (ipo.open_date && ipo.close_date) {
    out.push({ label: "Bidding", value: `${fmtDate(ipo.open_date)} – ${fmtDate(ipo.close_date)}` });
  }
  return out.slice(0, 4);
}

export default async function Image({ params }) {
  const { slug } = await params;
  const post = await getNewsPost(slug);
  const ipo = post?.ipoSlug ? await getIpoBySlug(post.ipoSlug) : null;
  const mark = await logo();

  const title = post?.title || "IPO news";
  const company = ipo?.short_name || ipo?.name || post?.company || null;
  const board = ipo?.board ? `${ipo.board} IPO` : "IPO News";
  const when = post?.published ? fmtDate(post.published.slice(0, 10), true) : null;
  const titleSize = title.length > 80 ? 50 : title.length > 55 ? 56 : 62;

  // Every character the card can draw, so the font cut has them all.
  const draft = stats(ipo, money("₹"));
  const typed = [
    title, company, board, when, SITE.name, "investor.socialriser.com",
    ...draft.flatMap((f) => [f.label, f.value]), "0123456789,.-–+%x·₹ ",
  ].filter(Boolean).join("");
  // Labels, the company and the board are drawn in capitals.
  const glyphs = `${typed}${typed.toUpperCase()}`;
  const [regular, bold] = await Promise.all([notoSans(400, glyphs), notoSans(800, glyphs)]);
  const fonts = regular && bold
    ? [
        { name: "Noto Sans", data: regular, weight: 400, style: "normal" },
        { name: "Noto Sans", data: bold, weight: 700, style: "normal" },
        { name: "Noto Sans", data: bold, weight: 800, style: "normal" },
      ]
    : null;
  const figures = fonts ? draft : stats(ipo, money("Rs "));

  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          padding: "54px 64px",
          color: C.mist,
          backgroundColor: C.ink,
          backgroundImage: `linear-gradient(125deg, ${C.mid} 0%, ${C.deep} 45%, ${C.ink} 100%)`,
          fontFamily: fonts ? "Noto Sans" : "sans-serif",
        }}
      >
        {/* Brand row */}
        <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 16 }}>
            {mark && (
              // eslint-disable-next-line @next/next/no-img-element, jsx-a11y/alt-text
              <img src={mark} width={56} height={56} style={{ borderRadius: 14 }} />
            )}
            <div style={{ display: "flex", fontSize: 30, fontWeight: 700, letterSpacing: -0.5 }}>
              {SITE.name}
            </div>
          </div>
          <div
            style={{
              display: "flex",
              padding: "10px 22px",
              borderRadius: 999,
              fontSize: 22,
              fontWeight: 700,
              letterSpacing: 2,
              textTransform: "uppercase",
              color: C.ink,
              backgroundColor: C.soft,
            }}
          >
            {board}
          </div>
        </div>

        {/* Company and headline */}
        <div style={{ display: "flex", flexDirection: "column", gap: 18 }}>
          {company && (
            <div
              style={{
                display: "flex",
                fontSize: 28,
                fontWeight: 700,
                letterSpacing: 1,
                textTransform: "uppercase",
                color: C.soft,
              }}
            >
              {company}
            </div>
          )}
          <div
            style={{
              display: "flex",
              fontSize: titleSize,
              fontWeight: 800,
              lineHeight: 1.12,
              letterSpacing: -1.5,
              maxWidth: 1060,
            }}
          >
            {title}
          </div>
        </div>

        {/* Figures, or the date when the story is not about one issue */}
        {figures.length > 0 ? (
          <div style={{ display: "flex", gap: 16 }}>
            {figures.map((f) => (
              <div
                key={f.label}
                style={{
                  display: "flex",
                  flexDirection: "column",
                  gap: 6,
                  padding: "16px 22px",
                  borderRadius: 18,
                  backgroundColor: "rgba(242, 246, 247, 0.12)",
                  border: "1px solid rgba(242, 246, 247, 0.22)",
                }}
              >
                <div style={{ display: "flex", fontSize: 19, color: C.soft, letterSpacing: 1, textTransform: "uppercase" }}>
                  {f.label}
                </div>
                <div style={{ display: "flex", fontSize: 32, fontWeight: 800, color: f.tone || C.mist }}>
                  {f.value}
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div style={{ display: "flex", fontSize: 24, color: C.soft }}>
            {when ? `${when} · investor.socialriser.com` : "investor.socialriser.com"}
          </div>
        )}
      </div>
    ),
    fonts ? { ...size, fonts } : size
  );
}
