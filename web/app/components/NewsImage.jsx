"use client";

/**
 * An article's picture: its AI photo with a small "AI image" label, or the
 * branded card. If the photo fails to load, the card takes its place, so a
 * story never shows a broken image.
 *
 * Plain <img>: the card is drawn on our own server and the photo is already
 * a sized JPEG on Supabase; next/image would only proxy them again.
 */

import { useState } from "react";

export default function NewsImage({ article, className, alt = "", width, height, loading }) {
  const [failed, setFailed] = useState(false);
  const ai = article.aiImage && !failed;
  const src = ai ? article.image : article.card || article.image;
  return (
    <>
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img
        className={className}
        src={src}
        alt={alt}
        width={width}
        height={height}
        loading={loading}
        decoding="async"
        // The AI photo carries the headline's words near its edges, so it is
        // never cropped (globals.css shows it whole wherever it sits).
        data-whole={ai || undefined}
        onError={ai ? () => setFailed(true) : undefined}
      />
      {ai ? (
        <span className="news-ai-badge" title="An AI-generated picture for illustration, not a photo of the company">
          AI image
        </span>
      ) : null}
    </>
  );
}
