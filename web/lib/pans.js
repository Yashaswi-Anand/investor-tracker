/**
 * A signed-in reader's PAN numbers, in Firestore.
 *
 * WHAT CHANGED, AND WHY IT MATTERS. Until now a PAN lived only in the
 * reader's own browser and this site's privacy policy said so in as many
 * words. Storing them server-side is a deliberate reversal: the owner asked
 * for it so a PAN follows them across devices. It makes this project a data
 * fiduciary for a government identifier, so the handling below is stricter
 * than the rest of the codebase, and /privacy says all of it plainly.
 *
 * ONE DOCUMENT PER PAN, AND THE DOCUMENT ID IS THE PAN.
 *   users/{uid}/pans/{PAN}  ->  { value, createdAt, label?, consentAt?,
 *                                 nightly?, nightlyAt? }
 * `label` is the reader's own name for it ("Self", "Mom"). `consentAt` is
 * when they ticked that the PAN is theirs or that its holder agreed to it
 * being saved — a family member's PAN is that person's data under the DPDP
 * Act, so the account holder vouches for their consent. PANs saved before
 * labels existed have neither.
 *
 * `nightly` is a separate yes, per PAN: "check this one for me every night".
 * It is the only thing that lets scraper/allotment_nightly.py send the PAN to
 * a registrar from our side, so it is off unless the reader switches it on,
 * and `nightlyAt` records when they did.
 * Two reasons, both structural rather than stylistic. A duplicate becomes
 * impossible without counting anything. And the security rule can check the
 * FORMAT of every write — rules cannot iterate a list, so an array of PANs
 * could only ever be validated by its length. The rule is the guarantee; the
 * checks in this file are the courtesy that keeps a bad write from leaving
 * the browser at all.
 *
 * NOTHING HERE RUNS WITHOUT A UID. Every function takes one and refuses
 * without it, so there is no path where an unauthenticated reader writes.
 */

import { getFirebaseAuth } from "./firebase";

/** Five letters, four digits, one letter — and the same regex the rule uses. */
export const PAN_SHAPE = /^[A-Z]{5}[0-9]{4}[A-Z]$/;

/**
 * A ceiling, enforced here and nowhere else.
 *
 * A security rule cannot count the documents in a subcollection, so this is
 * a product limit rather than a protection — it stops a slip turning into a
 * hundred rows, and it is honest about being only that. Ten covers a family.
 */
export const MAX_PANS = 10;

/** Long enough for "Mom (HDFC demat)", short enough for a chip. */
export const MAX_LABEL = 24;

/** Quick picks in the add form; any other text is fine too. */
export const LABEL_PRESETS = ["Self", "Spouse", "Mom", "Dad", "Son", "Daughter", "Brother", "Sister"];

export function normaliseLabel(raw) {
  return String(raw || "").replace(/\s+/g, " ").trim().slice(0, MAX_LABEL);
}

/**
 * ABCDE1234F -> ABCDE****F. What the page shows: the letters a reader tells
 * their PANs apart by, without the full number on screen for anyone behind
 * them. The full PAN is still what is copied for a registrar's form.
 */
export function maskPan(pan) {
  const value = String(pan || "");
  return value.length === 10 ? `${value.slice(0, 5)}****${value.slice(9)}` : value;
}

let dbPromise = null;

async function getDb() {
  // Auth is resolved first so this module cannot initialise Firestore on a
  // page that has no Firebase config at all.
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

export function normalisePan(raw) {
  return String(raw || "").trim().toUpperCase().replace(/\s+/g, "");
}

/**
 * Live list of this user's PANs.
 *
 * A subscription rather than a fetch, so a PAN added on a phone shows up on
 * the desktop that is already open — which is the whole reason these moved
 * off the device. Returns its own unsubscribe.
 */
export async function watchPans(uid, onChange, onError) {
  if (!uid) return () => {};
  const db = await getDb();
  if (!db) return () => {};
  const { collection, onSnapshot, orderBy, query } = await import(
    "firebase/firestore"
  );
  const ref = query(
    collection(db, "users", uid, "pans"),
    orderBy("createdAt", "asc")
  );
  return onSnapshot(
    ref,
    (snap) => {
      const values = [];
      const labels = {};
      const nightly = {};
      for (const d of snap.docs) {
        const data = d.data() || {};
        if (!data.value) continue;
        values.push(data.value);
        if (data.label) labels[data.value] = data.label;
        if (data.nightly === true) nightly[data.value] = true;
      }
      onChange(values, { labels, nightly });
    },
    (error) => {
      if (onError) onError(error);
    }
  );
}

/**
 * @param {{label?: string, consent?: boolean, nightly?: boolean}} options —
 *   consent must be true: the reader has ticked that the PAN is theirs or its
 *   holder agreed. nightly is the separate yes to the overnight check.
 * @returns {{ok: true} | {ok: false, reason: string}} — a message fit to show,
 * never a Firebase code.
 */
export async function addPan(
  uid,
  raw,
  existing = [],
  { label = "", consent = false, nightly = false } = {}
) {
  const value = normalisePan(raw);
  if (!uid) return { ok: false, reason: "You need to be signed in to save a PAN." };
  if (!value) return { ok: false, reason: "Enter a PAN." };
  if (!PAN_SHAPE.test(value)) {
    return {
      ok: false,
      reason: "That is not a PAN. The shape is five letters, four digits, one letter.",
    };
  }
  if (existing.includes(value)) {
    return { ok: false, reason: "That PAN is already saved." };
  }
  if (existing.length >= MAX_PANS) {
    return { ok: false, reason: `You can save up to ${MAX_PANS} PANs.` };
  }
  if (!consent) {
    return { ok: false, reason: "Tick the consent box to save this PAN." };
  }
  const name = normaliseLabel(label);

  try {
    const db = await getDb();
    if (!db) return { ok: false, reason: "Saving is unavailable right now." };
    const { doc, serverTimestamp, setDoc } = await import("firebase/firestore");
    const ref = doc(db, "users", uid, "pans", value);
    const base = {
      value,
      // The server's clock, not the device's — the rule requires a timestamp
      // and a device clock is not one we should trust or need.
      createdAt: serverTimestamp(),
    };
    // One write, with the consent stamp, or none. There used to be a retry
    // here that saved the PAN WITHOUT consentAt when the first write was
    // refused — a leftover from before the security rules knew the field.
    // The rules have accepted it for months, so the only thing the retry
    // could still do was store a government identifier with no record that
    // its holder agreed.
    await setDoc(ref, {
      ...base,
      ...(name ? { label: name } : {}),
      consentAt: serverTimestamp(),
      ...(nightly ? { nightly: true, nightlyAt: serverTimestamp() } : {}),
    });
    return { ok: true };
  } catch (error) {
    return { ok: false, reason: storeErrorMessage(error) };
  }
}

/**
 * Switches the overnight check on or off for one PAN. Off removes both
 * fields, so the job's "is it on" question has one answer: the field exists.
 */
export async function setNightly(uid, raw, on) {
  const value = normalisePan(raw);
  if (!uid || !PAN_SHAPE.test(value)) return { ok: false, reason: "Nothing to change." };
  try {
    const db = await getDb();
    if (!db) return { ok: false, reason: "Saving is unavailable right now." };
    const { deleteField, doc, serverTimestamp, updateDoc } = await import("firebase/firestore");
    await updateDoc(
      doc(db, "users", uid, "pans", value),
      on
        ? { nightly: true, nightlyAt: serverTimestamp() }
        : { nightly: deleteField(), nightlyAt: deleteField() }
    );
    return { ok: true };
  } catch (error) {
    if (String(error?.code || "") === "permission-denied") {
      return { ok: false, reason: "The nightly check is not switched on yet. Please try again later." };
    }
    return { ok: false, reason: storeErrorMessage(error) };
  }
}

/** A new name for a saved PAN; an empty one removes the name. */
export async function renamePan(uid, raw, label) {
  const value = normalisePan(raw);
  if (!uid || !PAN_SHAPE.test(value)) return { ok: false, reason: "Nothing to rename." };
  const name = normaliseLabel(label);
  try {
    const db = await getDb();
    if (!db) return { ok: false, reason: "Saving is unavailable right now." };
    const { deleteField, doc, updateDoc } = await import("firebase/firestore");
    await updateDoc(doc(db, "users", uid, "pans", value), { label: name || deleteField() });
    return { ok: true };
  } catch (error) {
    if (String(error?.code || "") === "permission-denied") {
      return { ok: false, reason: "Names for PANs are not switched on yet. Please try again later." };
    }
    return { ok: false, reason: storeErrorMessage(error) };
  }
}

/** Removes it from Firestore. There is no soft delete and no tombstone. */
export async function removePan(uid, raw) {
  const value = normalisePan(raw);
  if (!uid || !value) return { ok: false, reason: "Nothing to remove." };
  try {
    const db = await getDb();
    if (!db) return { ok: false, reason: "Removing is unavailable right now." };
    const { deleteDoc, doc } = await import("firebase/firestore");
    await deleteDoc(doc(db, "users", uid, "pans", value));
    return { ok: true };
  } catch (error) {
    return { ok: false, reason: storeErrorMessage(error) };
  }
}

/** Every PAN this user has saved, gone. Used by "Erase everything". */
export async function removeAllPans(uid, values = []) {
  if (!uid || !values.length) return { ok: true };
  try {
    const db = await getDb();
    if (!db) return { ok: false, reason: "Removing is unavailable right now." };
    const { deleteDoc, doc } = await import("firebase/firestore");
    // Sequential rather than batched: ten documents at most, and a partial
    // failure then leaves a clear state rather than an ambiguous one.
    for (const value of values) {
      await deleteDoc(doc(db, "users", uid, "pans", value));
    }
    return { ok: true };
  } catch (error) {
    return { ok: false, reason: storeErrorMessage(error) };
  }
}

/**
 * Every PAN-shaped trace this device holds, gone.
 *
 * The allotment page keeps two local notes — which rows the reader marked,
 * and what KFin answered — and BOTH are keyed by `slug|PAN`, so the keys
 * themselves carry a PAN. They are written only while signed in, but that is
 * not enough on its own: a reader who signs out from the account page would
 * otherwise leave them sitting in a signed-out browser. So this runs on
 * sign-out, wherever sign-out happens, rather than only where the notes are
 * written.
 */
export function clearLocalPanTraces() {
  const PREFIXES = ["ipo-allotment-marks", "ipo-allotment-results"];
  const EXACT = ["ipo-pans", "ipo-allotment-picks"];
  try {
    for (const key of Object.keys(localStorage)) {
      if (EXACT.includes(key) || PREFIXES.some((p) => key === p || key.startsWith(`${p}:`))) {
        localStorage.removeItem(key);
      }
    }
  } catch {
    /* storage unavailable — nothing to clear */
  }
}

function storeErrorMessage(error) {
  const code = String(error?.code || "");
  if (code === "permission-denied") {
    // Reached only if the rules and the client disagree — worth saying
    // plainly rather than dressing up as a network blip.
    return "That save was refused. Please sign in again and retry.";
  }
  if (code === "unavailable" || code === "failed-precondition") {
    return "Could not reach the database. Check your connection and try again.";
  }
  return "Could not save that. Please try again.";
}
