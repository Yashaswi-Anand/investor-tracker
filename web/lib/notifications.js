/**
 * IPO notification settings and web push registration.
 *
 * WHERE THINGS LIVE
 *   localStorage "notif-settings"           this browser's own choices; the
 *                                           only copy for a signed-out reader
 *   users/{uid}/settings/notifications      a signed-in reader's choices,
 *                                           shared by all their devices
 *   push_devices/{deviceId}                 this browser's push token, the
 *                                           settings it should receive, and
 *                                           the uid if signed in
 * The scheduler (scraper/notify.py) reads the last two with a service
 * account and sends through FCM. Rules: firebase/firestore.rules.
 *
 * NOTHING LOADS UNTIL IT IS WANTED. Firestore and Messaging are imported on
 * first use, the same lazy pattern as lib/pans.js, so a reader who never
 * opens the settings page pays nothing for any of this.
 *
 * PERMISSION IS ASKED ONLY ON A CLICK. requestPermission() is called from
 * enable(), which the settings page runs only from the master toggle —
 * browsers penalise sites that ask on load, and readers rightly hate it.
 *
 * ONE SERVICE WORKER. The site already has /sw.js (offline page, install
 * support). Messaging is handed that registration instead of registering
 * firebase-messaging-sw.js, which would have fought it for the root scope,
 * and sw.js draws the notifications itself from data-only messages.
 */

import { getFirebaseAuth, isFirebaseConfigured } from "./firebase";

export const NOTIFICATION_TYPES = [
  {
    key: "new_ipo",
    label: "New IPO announced",
    hint: "When an upcoming IPO first appears.",
  },
  {
    key: "ipo_open",
    label: "IPO opens",
    hint: "The day bidding starts.",
  },
  {
    key: "ipo_closing",
    label: "Closes today",
    hint: "The last day to apply.",
  },
  {
    key: "allotment",
    label: "Allotment date",
    hint: "The day allotment is finalised, with a link to check.",
  },
  {
    key: "listing",
    label: "Listing date",
    hint: "The morning shares list.",
  },
  {
    key: "listing_result",
    label: "Listing gain or loss",
    hint: "The actual listing price against the issue price, once known.",
  },
];

export const DEFAULT_PREFS = Object.fromEntries(
  NOTIFICATION_TYPES.map((type) => [type.key, true])
);

const SETTINGS_KEY = "notif-settings";
const DEVICE_KEY = "notif-device-id";
const SYNC_KEY = "notif-last-sync";

/** The VAPID public key from Firebase console -> Cloud Messaging -> Web
 *  Push certificates. Public by design, like the web apiKey. */
const VAPID_KEY = process.env.NEXT_PUBLIC_FIREBASE_VAPID_KEY || "";

// ---------------------------------------------------------------------------
// Local settings
// ---------------------------------------------------------------------------

/** {enabled, prefs}. Off until the reader turns it on; every type on. */
export function readLocalSettings() {
  try {
    const raw = JSON.parse(localStorage.getItem(SETTINGS_KEY) || "null");
    if (raw && typeof raw === "object") return normalise(raw);
  } catch {
    /* storage blocked or corrupt — fall through to defaults */
  }
  return { enabled: false, prefs: { ...DEFAULT_PREFS } };
}

export function writeLocalSettings(settings) {
  try {
    localStorage.setItem(SETTINGS_KEY, JSON.stringify(normalise(settings)));
  } catch {
    /* private mode: the choice lasts for this page only */
  }
}

/** Only the known keys, only booleans, missing ones on. */
export function normalise(settings) {
  const prefs = {};
  for (const { key } of NOTIFICATION_TYPES) {
    const value = settings?.prefs?.[key];
    prefs[key] = typeof value === "boolean" ? value : true;
  }
  return { enabled: settings?.enabled === true, prefs };
}

/**
 * This browser's random id: 16 random bytes, base64url (22 characters).
 * The id is the device's capability to update its own registration, so it
 * is random rather than derived from anything about the device.
 */
export function deviceId() {
  try {
    let id = localStorage.getItem(DEVICE_KEY);
    if (id && /^[A-Za-z0-9_-]{22,64}$/.test(id)) return id;
    const bytes = crypto.getRandomValues(new Uint8Array(16));
    id = btoa(String.fromCharCode(...bytes))
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=+$/, "");
    localStorage.setItem(DEVICE_KEY, id);
    return id;
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------------------
// Support and permission
// ---------------------------------------------------------------------------

/**
 * Whether this browser can receive notifications from the site, and if
 * not, why — in words for the settings page.
 */
export async function pushSupport() {
  if (typeof window === "undefined") return { ok: false, reason: "server" };
  if (!isFirebaseConfigured() || !VAPID_KEY) {
    return { ok: false, reason: "not-configured" };
  }
  if (!("Notification" in window) || !("serviceWorker" in navigator) || !("PushManager" in window)) {
    // iPhone and iPad: only once the site is added to the Home Screen.
    const ios = /iPad|iPhone|iPod/.test(navigator.userAgent);
    return { ok: false, reason: ios ? "ios-install" : "unsupported" };
  }
  try {
    const { isSupported } = await import("firebase/messaging");
    if (!(await isSupported())) return { ok: false, reason: "unsupported" };
  } catch {
    return { ok: false, reason: "unsupported" };
  }
  return { ok: true };
}

/** "granted" | "denied" | "default" | "unsupported" */
export function permissionState() {
  if (typeof window === "undefined" || !("Notification" in window)) return "unsupported";
  return Notification.permission;
}

// ---------------------------------------------------------------------------
// Firebase handles
// ---------------------------------------------------------------------------

let dbPromise = null;
let messagingPromise = null;

async function getDb() {
  const auth = await getFirebaseAuth();
  if (!auth) return null;
  if (!dbPromise) {
    dbPromise = import("firebase/firestore").then(({ getFirestore }) =>
      getFirestore(auth.app)
    );
  }
  try {
    return await dbPromise;
  } catch (error) {
    dbPromise = null;
    throw error;
  }
}

async function getMessagingHandle() {
  const auth = await getFirebaseAuth();
  if (!auth) return null;
  if (!messagingPromise) {
    messagingPromise = import("firebase/messaging").then(({ getMessaging }) =>
      getMessaging(auth.app)
    );
  }
  try {
    return await messagingPromise;
  } catch (error) {
    messagingPromise = null;
    throw error;
  }
}

/** The site's existing service worker, registering it if this page load
 *  has not (it is only auto-registered in production builds). */
async function serviceWorker() {
  const existing = await navigator.serviceWorker.getRegistration("/");
  const registration =
    existing || (await navigator.serviceWorker.register("/sw.js", { updateViaCache: "none" }));
  await navigator.serviceWorker.ready;
  return registration;
}

/** This browser's FCM token. Throws if permission is not granted. */
export async function pushToken() {
  const messaging = await getMessagingHandle();
  if (!messaging) throw new Error("not-configured");
  const { getToken } = await import("firebase/messaging");
  const token = await getToken(messaging, {
    vapidKey: VAPID_KEY,
    serviceWorkerRegistration: await serviceWorker(),
  });
  if (!token) throw new Error("no-token");
  return token;
}

// ---------------------------------------------------------------------------
// Firestore
// ---------------------------------------------------------------------------

export async function loadAccountSettings(uid) {
  if (!uid) return null;
  const db = await getDb();
  if (!db) return null;
  const { doc, getDoc } = await import("firebase/firestore");
  const snapshot = await getDoc(doc(db, "users", uid, "settings", "notifications"));
  return snapshot.exists() ? normalise(snapshot.data()) : null;
}

export async function saveAccountSettings(uid, settings) {
  if (!uid) return;
  const db = await getDb();
  if (!db) return;
  const { doc, setDoc, serverTimestamp } = await import("firebase/firestore");
  const clean = normalise(settings);
  await setDoc(doc(db, "users", uid, "settings", "notifications"), {
    enabled: clean.enabled,
    prefs: clean.prefs,
    updatedAt: serverTimestamp(),
  });
}

/** Write this browser's registration. Overwrites the whole document, so no
 *  read is needed and none is allowed. */
export async function saveDevice({ token, settings, uid }) {
  const id = deviceId();
  const db = await getDb();
  if (!db || !id) return;
  const { doc, setDoc, serverTimestamp } = await import("firebase/firestore");
  const clean = normalise(settings);
  await setDoc(doc(db, "push_devices", id), {
    token,
    platform: "web",
    enabled: clean.enabled,
    prefs: clean.prefs,
    uid: uid || null,
    locale: "en",
    updatedAt: serverTimestamp(),
  });
  try {
    localStorage.setItem(
      SYNC_KEY,
      JSON.stringify({ at: Date.now(), fingerprint: fingerprint(token, clean, uid) })
    );
  } catch {
    /* fine: the next load just writes again */
  }
}

function fingerprint(token, settings, uid) {
  return JSON.stringify([token, settings.enabled, settings.prefs, uid || null]);
}

/** True when the registration on the server may be out of date. */
export function needsSync(token, settings, uid) {
  try {
    const last = JSON.parse(localStorage.getItem(SYNC_KEY) || "null");
    if (!last) return true;
    // Re-written at least weekly, so a registration the scheduler removed
    // (or that expired on FCM's side) comes back without anyone noticing.
    if (Date.now() - last.at > 7 * 24 * 3600 * 1000) return true;
    return last.fingerprint !== fingerprint(token, normalise(settings), uid);
  } catch {
    return true;
  }
}

// ---------------------------------------------------------------------------
// The two actions the settings page needs
// ---------------------------------------------------------------------------

/**
 * Turn notifications on: ask permission (this must run from a click),
 * register the token, save everywhere. Resolves to "granted" or the
 * permission that stopped it.
 */
export async function enable(settings, uid) {
  const permission = await Notification.requestPermission();
  if (permission !== "granted") return permission;
  const next = normalise({ ...settings, enabled: true });
  const token = await pushToken();
  writeLocalSettings(next);
  await Promise.all([saveDevice({ token, settings: next, uid }), saveAccountSettings(uid, next)]);
  return "granted";
}

/**
 * Save a change (master off, or one type toggled). The token stays
 * registered while off, so turning back on is instant and the individual
 * choices come back exactly as they were.
 */
export async function update(settings, uid) {
  const next = normalise(settings);
  writeLocalSettings(next);
  const jobs = [saveAccountSettings(uid, next)];
  if (permissionState() === "granted") {
    jobs.push(pushToken().then((token) => saveDevice({ token, settings: next, uid })));
  }
  await Promise.all(jobs);
  return next;
}

/**
 * A notification drawn by this browser right now, through the same service
 * worker the real ones use: it proves that alerts can appear here. It does
 * not travel through FCM — that path is tested from the scheduler with
 * `python notify.py --test-device <id>`.
 */
export async function showTestNotification() {
  const registration = await serviceWorker();
  await registration.showNotification("Test notification", {
    body: "IPO alerts will appear like this on this device.",
    icon: "/icons/icon-192.png",
    badge: "/icons/favicon.png",
    tag: "investor-test",
    data: { url: "/settings/notifications" },
  });
}
