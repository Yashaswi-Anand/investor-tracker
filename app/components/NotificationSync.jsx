"use client";

/**
 * Keeps this browser's push registration current, on any page.
 *
 * Push tokens change — the browser rotates them, a user clears site data,
 * FCM expires one — and a signed-in reader may have changed their choices
 * on another device. This re-reads the token (and the account settings) on
 * page load and rewrites the registration only when something differs, or
 * once a week.
 *
 * It does nothing at all, and loads no Firebase code, for a reader who has
 * not turned notifications on in this browser — which is nearly everyone.
 */

import { useEffect, useRef } from "react";
import { useAuth } from "./AuthProvider";

export default function NotificationSync() {
  const { user, loading } = useAuth();
  const doneFor = useRef(undefined);

  useEffect(() => {
    if (loading) return;
    const uid = user?.uid || null;
    if (doneFor.current === uid) return;
    doneFor.current = uid;

    let cancelled = false;
    (async () => {
      const lib = await import("../../lib/notifications");
      const local = lib.readLocalSettings();
      if (!local.enabled || lib.permissionState() !== "granted") return;
      const support = await lib.pushSupport();
      if (!support.ok || cancelled) return;
      const settings = (uid && (await lib.loadAccountSettings(uid))) || local;
      lib.writeLocalSettings(settings);
      const token = await lib.pushToken();
      if (cancelled || !lib.needsSync(token, settings, uid)) return;
      await lib.saveDevice({ token, settings, uid });
    })().catch(() => {
      /* a background refresh must never surface an error on a page */
    });
    return () => {
      cancelled = true;
    };
  }, [user, loading]);

  return null;
}
