"use client";

/**
 * Advertising: the consent prompt, the script, and the slots.
 *
 * WITH ADS OFF THIS FILE DOES NOTHING. `live` is false unless the build was
 * made with NEXT_PUBLIC_ADS_ENABLED=true and a real publisher id; then every
 * export below returns null, no storage is read and no request is made.
 *
 * WITH ADS ON, in this order:
 *   1. Nothing loads until the reader answers the prompt. Declining is one
 *      tap, the same size as accepting, and means no ad script at all.
 *   2. The script is added to the page only on a route lib/ads.js allows.
 *      It is never part of the server's HTML, so a page that is not on the
 *      list cannot contain it however it was reached.
 *   3. Moving from an allowed page to one that is not (say, from an article
 *      to /allotment) reloads the page once, so the script that was loaded
 *      for the article is gone before a PAN can be typed.
 *   4. Each slot has its space reserved in CSS before any ad arrives, is
 *      labelled "Advertisement", and sits between blocks of content, away
 *      from buttons, tabs and pagination.
 *
 * Readers in the EEA, the UK and Switzerland must be asked through a
 * Google-certified consent platform. Google's own (AdSense → Privacy &
 * messaging) is delivered by the ad script itself and must be switched on
 * in the account before ads are enabled; see ADSENSE.md.
 */

import { usePathname } from "next/navigation";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from "react";
import {
  CONSENT_KEY,
  adsAllowedOn,
  clientId,
  consentRecord,
  mayServe,
  readConsent,
  validSlotId,
} from "../../lib/ads";
import { ADS, adsLive } from "../../lib/config";

const SCRIPT_ID = "adsbygoogle-js";
const AdsContext = createContext({ ready: false, consent: null, pathname: null, open: () => {} });

/** Lets the footer's "Advertising choices" link reopen the prompt. */
export const OPEN_EVENT = "ipo-ads-choices";

function stored() {
  try {
    return readConsent(window.localStorage.getItem(CONSENT_KEY));
  } catch {
    return null;
  }
}

/** Mounted once, in the root layout. */
export function AdsRoot({ children }) {
  const live = adsLive();
  const pathname = usePathname();
  const [consent, setConsent] = useState(null);
  const [asked, setAsked] = useState(false); // storage has been read
  const [prompt, setPrompt] = useState(false);
  const [ready, setReady] = useState(false);

  const allowedHere = live && adsAllowedOn(pathname);

  useEffect(() => {
    if (!live) return;
    const choice = stored();
    setConsent(choice);
    setAsked(true);
    const reopen = () => setPrompt(true);
    window.addEventListener(OPEN_EVENT, reopen);
    return () => window.removeEventListener(OPEN_EVENT, reopen);
  }, [live]);

  // A script loaded for an earlier page must not survive onto a page that
  // may not carry ads. One reload, and the fresh document never had it.
  useEffect(() => {
    if (!live || allowedHere) return;
    if (document.getElementById(SCRIPT_ID)) window.location.reload();
  }, [live, allowedHere, pathname]);

  useEffect(() => {
    if (!mayServe({ enabled: ADS.enabled, publisherId: ADS.publisherId, pathname, consent })) {
      return;
    }
    if (document.getElementById(SCRIPT_ID)) {
      setReady(true);
      return;
    }
    const script = document.createElement("script");
    script.id = SCRIPT_ID;
    script.async = true;
    script.crossOrigin = "anonymous";
    script.src = `https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${clientId(ADS.publisherId)}`;
    script.onload = () => setReady(true);
    document.head.appendChild(script);
  }, [consent, pathname]);

  const choose = useCallback((choice) => {
    try {
      window.localStorage.setItem(CONSENT_KEY, consentRecord(choice));
    } catch {
      // Storage refused (private mode): the choice holds for this page only.
    }
    setPrompt(false);
    // Withdrawing after the script has loaded takes a reload to undo.
    if (choice !== "granted" && document.getElementById(SCRIPT_ID)) {
      window.location.reload();
      return;
    }
    setConsent(choice === "granted" ? "granted" : "denied");
  }, []);

  const value = useMemo(
    () => ({ ready, consent, pathname, open: () => setPrompt(true) }),
    [ready, consent, pathname]
  );

  if (!live) return children;

  // Asked on an eligible page when there is no recent answer, or anywhere
  // when the reader reopens it from the footer.
  const show = prompt || (asked && consent == null && allowedHere);

  return (
    <AdsContext.Provider value={value}>
      {children}
      {show && (
        <section className="consent-bar" role="dialog" aria-modal="false" aria-labelledby="consent-title">
          <p id="consent-title">
            <strong>Advertising on this site.</strong> IPO Investor is free and
            is paid for by ads from Google. If you allow them, Google and its
            partners use cookies to show and measure ads, which may be based
            on your visits to this and other sites. If you decline, no ad
            script is loaded. Pages where you sign in or enter a PAN never
            carry ads. <a href="/privacy#advertising">How this works</a>
          </p>
          <div className="consent-actions">
            <button type="button" onClick={() => choose("denied")}>
              Decline
            </button>
            <button type="button" onClick={() => choose("granted")}>
              Allow ads
            </button>
          </div>
        </section>
      )}
    </AdsContext.Provider>
  );
}

/**
 * One ad, between two blocks of content.
 *
 * `placement` is a key of ADS.slots. Renders nothing unless every gate in
 * lib/ads.js is open, so a page can place it unconditionally.
 */
export function AdSlot({ placement, format = "display" }) {
  const { ready, consent, pathname } = useContext(AdsContext);
  const slotId = ADS.slots[placement];
  const pushed = useRef(false);
  const ok =
    adsLive() &&
    validSlotId(slotId) &&
    mayServe({ enabled: ADS.enabled, publisherId: ADS.publisherId, pathname, consent, slotId });

  useEffect(() => {
    if (!ok || !ready || pushed.current) return;
    pushed.current = true;
    try {
      (window.adsbygoogle = window.adsbygoogle || []).push({});
    } catch {
      // An ad that fails to fill is not an error worth a report.
    }
  }, [ok, ready]);

  if (!ok) return null;
  return (
    <aside className="ad-slot" data-format={format} aria-label="Advertisement">
      <span className="ad-slot-label">Advertisement</span>
      <div className="ad-slot-frame">
        <ins
          className="adsbygoogle"
          data-ad-client={clientId(ADS.publisherId)}
          data-ad-slot={slotId}
          data-ad-format="auto"
          data-full-width-responsive="true"
        />
      </div>
    </aside>
  );
}

/** Footer link that reopens the prompt. Absent when ads are off. */
export function AdChoicesLink() {
  if (!adsLive()) return null;
  return (
    <button
      type="button"
      className="link-button"
      onClick={() => window.dispatchEvent(new Event(OPEN_EVENT))}
    >
      Advertising choices
    </button>
  );
}
