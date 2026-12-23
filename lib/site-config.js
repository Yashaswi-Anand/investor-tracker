/**
 * Site-wide display switches, set by an admin from /configuration.
 *
 * WHERE THEY LIVE. Firestore, document site_config/display:
 *   { hideGmpHome, hideGmpCarousel, hideGmpIpoList, hideGmpIpoDetail: bool,
 *     updatedAt: timestamp }
 * One switch per part of the site, each meaning "show subscription in place
 * of GMP here". The carousel exists only in the app. A field that is missing
 * falls back to the older single `hideGmp` switch, then to false.
 * The security rules (firebase/firestore.rules) let anyone read it and only
 * an admin write it. The app reads the same document, so one switch moves
 * the website and every phone together.
 *
 * WHO IS AN ADMIN. Whoever has a document at admins/{uid}. Those documents
 * are created by hand in the Firebase console; no client can write them.
 * Keying on the uid keeps anyone's email address out of this public repo.
 *
 * FAILING SOFT. If Firestore cannot be reached the site shows what it showed
 * before the switch existed (GMP on). Missing document = switch off.
 */

import { gmpEnabled } from "./config";
import { getFirebaseAuth } from "./firebase";

/** Page key -> Firestore field. */
export const DISPLAY_FIELDS = Object.freeze({
  home: "hideGmpHome",
  carousel: "hideGmpCarousel",
  ipoList: "hideGmpIpoList",
  ipoDetail: "hideGmpIpoDetail",
});

export const DEFAULT_DISPLAY = Object.freeze({
  home: false,
  carousel: false,
  ipoList: false,
  ipoDetail: false,
});

/** Every surface hidden: what the site reports while FEATURES.gmp is off. */
export const ALL_HIDDEN = Object.freeze({
  home: true,
  carousel: true,
  ipoList: true,
  ipoDetail: true,
});

/**
 * True when every website page shows subscription, so nothing on the
 * website shows GMP. The carousel is app-only and does not count here.
 */
export const hidesAllGmp = (display) =>
  display.home === true && display.ipoList === true && display.ipoDetail === true;

/** From a plain {field: value} object (SDK) or a REST fields map. */
function parseDisplay(read) {
  const legacy = read("hideGmp") === true;
  const out = {};
  for (const [key, field] of Object.entries(DISPLAY_FIELDS)) {
    const value = read(field);
    out[key] = typeof value === "boolean" ? value : legacy;
  }
  return out;
}

const PROJECT = process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID;
const API_KEY = process.env.NEXT_PUBLIC_FIREBASE_API_KEY;

/** Seconds a server render may reuse the last answer. A flip shows within this. */
const REVALIDATE = 20;

/**
 * Server side: the current switches, via Firestore's REST API (no SDK in
 * the server bundle). Never throws.
 */
export async function getDisplayConfig() {
  // The site-wide flag outranks the admin switches, and fails closed: with
  // GMP off there is nothing an unreachable Firestore could turn back on.
  if (!gmpEnabled()) return ALL_HIDDEN;
  if (!PROJECT || !API_KEY) return DEFAULT_DISPLAY;
  const url =
    `https://firestore.googleapis.com/v1/projects/${encodeURIComponent(PROJECT)}` +
    `/databases/(default)/documents/site_config/display?key=${encodeURIComponent(API_KEY)}`;
  try {
    const res = await fetch(url, { next: { revalidate: REVALIDATE } });
    if (res.status === 404) return DEFAULT_DISPLAY;
    if (!res.ok) return DEFAULT_DISPLAY;
    const body = await res.json();
    const fields = body?.fields || {};
    return parseDisplay((name) => fields[name]?.booleanValue);
  } catch {
    return DEFAULT_DISPLAY;
  }
}

let dbPromise = null;

/** Browser side: the Firestore instance, or null when Firebase is not set up. */
export async function getDb() {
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

/**
 * Browser side: true when the signed-in user has an admins/{uid} document.
 * The rules let a user read only their own entry, so this reveals nothing
 * about anyone else. Any failure means "not an admin".
 */
export async function isAdmin(uid) {
  if (!uid) return false;
  try {
    const db = await getDb();
    if (!db) return false;
    const { doc, getDoc } = await import("firebase/firestore");
    const snap = await getDoc(doc(db, "admins", uid));
    return snap.exists();
  } catch {
    return false;
  }
}

/** Browser side: live switches. Returns an unsubscribe function. */
export async function watchDisplayConfig(onChange, onError) {
  const db = await getDb();
  if (!db) return () => {};
  const { doc, onSnapshot } = await import("firebase/firestore");
  return onSnapshot(
    doc(db, "site_config", "display"),
    (snap) => {
      const data = snap.data() || {};
      onChange(parseDisplay((name) => data[name]));
    },
    (error) => onError && onError(error)
  );
}

/**
 * Browser side, admins only (the rules refuse everyone else). Writes all
 * four switches every time, which also retires the old single field.
 */
export async function saveDisplayConfig(display) {
  const db = await getDb();
  if (!db) throw Object.assign(new Error("app/not-configured"), { code: "app/not-configured" });
  const { doc, serverTimestamp, setDoc } = await import("firebase/firestore");
  const data = { updatedAt: serverTimestamp() };
  for (const [key, field] of Object.entries(DISPLAY_FIELDS)) {
    data[field] = display[key] === true;
  }
  await setDoc(doc(db, "site_config", "display"), data);
}

/**
 * Browser side: the hidden IPO slugs (site_config/hidden_ipos), live, as an
 * array. Returns an unsubscribe function. See lib/hidden-ipos.js.
 */
export async function watchHiddenIpos(onChange, onError) {
  const db = await getDb();
  if (!db) return () => {};
  const { doc, onSnapshot } = await import("firebase/firestore");
  return onSnapshot(
    doc(db, "site_config", "hidden_ipos"),
    (snap) => {
      const slugs = snap.data()?.slugs;
      onChange(Array.isArray(slugs) ? slugs.filter((s) => typeof s === "string") : []);
    },
    (error) => onError && onError(error)
  );
}

/**
 * Browser side, admins only: hide or show one IPO. arrayUnion/arrayRemove
 * change just that slug, so two admins working at once do not undo each
 * other.
 */
export async function setIpoHidden(slug, hidden) {
  const db = await getDb();
  if (!db) throw Object.assign(new Error("app/not-configured"), { code: "app/not-configured" });
  const { arrayRemove, arrayUnion, doc, serverTimestamp, setDoc } = await import(
    "firebase/firestore"
  );
  await setDoc(
    doc(db, "site_config", "hidden_ipos"),
    {
      slugs: hidden ? arrayUnion(slug) : arrayRemove(slug),
      updatedAt: serverTimestamp(),
    },
    { merge: true }
  );
}
