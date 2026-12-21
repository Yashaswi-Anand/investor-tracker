"use client";

/**
 * The header menu.
 *
 * The site has four places to be and no room in a phone header for four
 * links beside a wordmark and a theme toggle. News keeps its own button on a
 * wide screen because it is the one people come back for; everything else,
 * and News on a phone, lives behind this. Contact is a footer link rather
 * than a fifth item here — it is looked for once, not returned to.
 *
 * Deliberately not a modal. None of these is destructive, and a scrim plus a
 * slide-up sheet for a list of links would be ceremony for something that
 * should feel like a tap.
 */

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, useState } from "react";

import { FEATURES } from "../../lib/config";
import useIsAdmin from "./useIsAdmin";

const ALL_ITEMS = [
  {
    href: "/",
    label: "All IPOs",
    note: "Subscription, price band and dates",
    icon: (
      <path
        d="M4 6h16M4 12h16M4 18h10"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinecap="round"
      />
    ),
  },
  {
    href: "/news",
    label: "IPO News",
    note: "Headlines through the day",
    icon: (
      <path
        d="M4 5.5h11a1 1 0 0 1 1 1v11a1.5 1.5 0 0 0 1.5 1.5H6a2 2 0 0 1-2-2v-11Zm12 3h2.5A1.5 1.5 0 0 1 20 10v7.5a1.5 1.5 0 0 1-3 0M7 9h5M7 12.5h5M7 16h3"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    ),
  },
  {
    href: "/about",
    label: "About",
    note: "Where the numbers come from",
    icon: (
      <path
        d="M12 16v-4.5M12 8.2h.01M12 3.5a8.5 8.5 0 1 1 0 17 8.5 8.5 0 0 1 0-17Z"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.7"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    ),
  },
  {
    href: "/allotment",
    label: "Check allotment",
    note: "Allotment status by PAN",
    icon: (
      <path
        d="M9 11l2 2 4-4M7 4h10a2 2 0 0 1 2 2v13a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Zm3-3h4v4H10z"
        fill="none"
        stroke="currentColor"
        strokeWidth="1.7"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    ),
  },
]

// Shown only to site admins (see useIsAdmin).
// Unfinished features are left out of the menu entirely.
const ITEMS = ALL_ITEMS.filter(
  (item) => item.href !== "/allotment" || FEATURES.allotmentCheck
);

const ADMIN_ITEM = {
  href: "/configuration",
  label: "Configuration",
  note: "Site-wide display switches",
  icon: (
    <path
      d="M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm7.4-3a7.4 7.4 0 0 0-.1-1.2l2-1.6-2-3.4-2.4 1a7.6 7.6 0 0 0-2-1.2L14.5 3h-4l-.4 2.6a7.6 7.6 0 0 0-2 1.2l-2.4-1-2 3.4 2 1.6a7.4 7.4 0 0 0 0 2.4l-2 1.6 2 3.4 2.4-1a7.6 7.6 0 0 0 2 1.2l.4 2.6h4l.4-2.6a7.6 7.6 0 0 0 2-1.2l2.4 1 2-3.4-2-1.6c.1-.4.1-.8.1-1.2Z"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.6"
      strokeLinejoin="round"
    />
  ),
};

// Check allotment is now offered again: the page supports checking several
// issues at once, and the menu is how a reader finds it. See
// app/allotment/page.jsx for the three things that hid it and what restores
// each of them.;

export default function SiteMenu() {
  const [open, setOpen] = useState(false);
  const rootRef = useRef(null);
  const pathname = usePathname();
  const { admin } = useIsAdmin();
  const items = admin ? [...ITEMS, ADMIN_ITEM] : ITEMS;

  // Navigating is the end of the menu's job. Without this it survives a
  // client-side route change and sits open over the page it just opened.
  useEffect(() => setOpen(false), [pathname]);

  useEffect(() => {
    if (!open) return undefined;
    const away = (event) => {
      if (rootRef.current && !rootRef.current.contains(event.target)) setOpen(false);
    };
    const escape = (event) => event.key === "Escape" && setOpen(false);
    document.addEventListener("pointerdown", away);
    document.addEventListener("keydown", escape);
    return () => {
      document.removeEventListener("pointerdown", away);
      document.removeEventListener("keydown", escape);
    };
  }, [open]);

  return (
    <div className="site-menu" ref={rootRef}>
      <button
        type="button"
        className="menu-button"
        aria-haspopup="menu"
        aria-expanded={open}
        aria-label={open ? "Close menu" : "Open menu"}
        onClick={() => setOpen((v) => !v)}
      >
        <svg viewBox="0 0 24 24" width="19" height="19" aria-hidden="true">
          {open ? (
            <path
              d="M6 6l12 12M18 6 6 18"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
            />
          ) : (
            <path
              d="M4 7h16M4 12h16M4 17h16"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
            />
          )}
        </svg>
      </button>

      {open && (
        <nav className="menu-pop" aria-label="Site sections">
          {items.map((item) => {
            const active =
              item.href === "/" ? pathname === "/" : pathname.startsWith(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className="menu-item"
                data-active={active || undefined}
                aria-current={active ? "page" : undefined}
              >
                <svg viewBox="0 0 24 24" width="19" height="19" aria-hidden="true">
                  {item.icon}
                </svg>
                <span className="menu-item-text">
                  <span className="menu-item-label">{item.label}</span>
                  <span className="menu-item-note">{item.note}</span>
                </span>
              </Link>
            );
          })}
        </nav>
      )}
    </div>
  );
}
