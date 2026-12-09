"use client";

/**
 * The alerts that went out recently, with the ones not seen on this device
 * marked New. "Seen" is a timestamp in this browser — the list itself is the
 * same for everyone (it is what was broadcast), so there is nothing per
 * reader to store anywhere else.
 */

import Link from "next/link";
import { useEffect, useState } from "react";

const SEEN_KEY = "notif-seen-at";

const TYPE_LABEL = {
  new_ipo: "New IPO",
  ipo_open: "Opens",
  ipo_closing: "Closes today",
  allotment: "Allotment",
  listing: "Listing",
  listing_result: "Listing result",
};

function when(iso) {
  if (!iso) return "";
  return new Date(iso).toLocaleString("en-IN", {
    timeZone: "Asia/Kolkata",
    day: "numeric",
    month: "short",
    hour: "numeric",
    minute: "2-digit",
  });
}

export default function NotificationHistory({ items }) {
  const [seenAt, setSeenAt] = useState(null);

  useEffect(() => {
    let previous = "";
    try {
      previous = localStorage.getItem(SEEN_KEY) || "";
      if (items[0]?.sent_at) localStorage.setItem(SEEN_KEY, items[0].sent_at);
    } catch {
      /* without storage nothing is marked new */
    }
    setSeenAt(previous);
  }, [items]);

  if (!items.length) {
    return (
      <section className="card notif-card">
        <h2 className="notif-title">Recent alerts</h2>
        <p className="notif-sub">Alerts that go out will be listed here.</p>
      </section>
    );
  }

  return (
    <section className="card notif-card" aria-labelledby="notif-history">
      <h2 id="notif-history" className="notif-title">Recent alerts</h2>
      <ol className="notif-history">
        {items.map((item) => {
          const unread = seenAt !== null && seenAt !== "" && item.sent_at > seenAt;
          return (
            <li key={item.event_key} className="notif-history-item" data-unread={unread}>
              <Link href={item.url || `/ipo/${item.slug}`} className="notif-history-link">
                <span className="notif-history-meta">
                  <span className="notif-type">{TYPE_LABEL[item.type] || item.type}</span>
                  <time dateTime={item.sent_at}>{when(item.sent_at)}</time>
                  {unread && <span className="notif-new">New</span>}
                </span>
                <span className="notif-history-title">{item.title}</span>
                <span className="notif-history-body">{item.body}</span>
              </Link>
            </li>
          );
        })}
      </ol>
    </section>
  );
}
