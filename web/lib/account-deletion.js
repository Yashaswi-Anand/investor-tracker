/**
 * Deleting a reader's account and everything stored under it.
 *
 * Google Play requires that anyone who can create an account can also delete
 * it themselves, and the privacy policy promises the same. Until now the only
 * route was "ask us"; this is the self-serve one.
 *
 * WHAT GOES, IN THIS ORDER.
 *   users/{uid}/pans/*                  every saved PAN
 *   users/{uid}/allotments/*            allotment history
 *   users/{uid}/settings/notifications  alert choices
 *   users/{uid}                         the profile stamp
 *   the Firebase Auth user itself       the Google or phone identity
 *   PAN traces in this browser's storage
 * Data first, identity last: once the Auth user is gone the security rules
 * no longer recognise the reader, and anything left behind could never be
 * deleted by them again.
 *
 * WHY A FRESH SIGN-IN. Firebase refuses to delete a user whose sign-in is
 * more than a few minutes old. Checking BEFORE touching any data means a
 * refusal can never leave the reader with their PANs gone but the account
 * still there. A Google account re-confirms in a popup; a phone account has
 * no popup equivalent, so the reader is asked to sign in again first.
 */

import { getFirebaseAuth } from "./firebase";
import { clearLocalPanTraces } from "./pans";

/** Comfortably inside Firebase's own window, so the final step cannot fail on age. */
const FRESH_MS = 4 * 60 * 1000;

const NEEDS_FRESH_SIGN_IN = "app/needs-fresh-sign-in";

function codedError(code) {
  return Object.assign(new Error(code), { code });
}

async function ensureRecentSignIn(user) {
  const last = Date.parse(user.metadata?.lastSignInTime || "");
  if (Number.isFinite(last) && Date.now() - last < FRESH_MS) return;

  const providers = (user.providerData || []).map((p) => p?.providerId);
  if (providers.includes("google.com")) {
    const { GoogleAuthProvider, reauthenticateWithPopup } = await import("firebase/auth");
    await reauthenticateWithPopup(user, new GoogleAuthProvider());
    return;
  }
  throw codedError(NEEDS_FRESH_SIGN_IN);
}

/**
 * Deletes the signed-in reader's account and data. Resolves when it is all
 * gone; the auth listener then reports a signed-out reader.
 */
export async function deleteAccount() {
  const auth = await getFirebaseAuth();
  const user = auth?.currentUser;
  if (!user) throw codedError("app/not-signed-in");

  await ensureRecentSignIn(user);

  const uid = user.uid;
  const { collection, deleteDoc, doc, getDocs, getFirestore } = await import(
    "firebase/firestore"
  );
  const db = getFirestore(auth.app);

  for (const sub of ["pans", "allotments"]) {
    let snap;
    try {
      snap = await getDocs(collection(db, "users", uid, sub));
    } catch (error) {
      // Allotment history is stored only where the published rules allow
      // it. Rules that refuse the read refused every write too, so there is
      // nothing of this reader's there to delete.
      if (sub === "allotments" && error?.code === "permission-denied") continue;
      throw error;
    }
    await Promise.all(snap.docs.map((d) => deleteDoc(d.ref)));
  }
  // Deleting a document that does not exist succeeds, so these need no check.
  await deleteDoc(doc(db, "users", uid, "settings", "notifications"));
  await deleteDoc(doc(db, "users", uid));

  clearLocalPanTraces();

  try {
    await user.delete();
  } catch (error) {
    if (error?.code === "auth/requires-recent-login") throw codedError(NEEDS_FRESH_SIGN_IN);
    throw error;
  }
}

/** What to tell the reader when deletion stops; null when they cancelled. */
export function deletionErrorMessage(error) {
  switch (String(error?.code || "")) {
    case NEEDS_FRESH_SIGN_IN:
      return "For your safety, please sign out, sign in again, and then delete your account within a few minutes.";
    case "auth/popup-closed-by-user":
    case "auth/cancelled-popup-request":
      return null;
    case "auth/popup-blocked":
      return "Your browser blocked the Google window. Allow pop-ups for this site and try again.";
    case "auth/user-mismatch":
      return "That was a different Google account. Choose the account you are signed in with.";
    case "auth/network-request-failed":
    case "unavailable":
      return "Could not reach the server. Check your connection and try again.";
    default:
      return "Your account could not be deleted. Please try again, or ask us through the contact page.";
  }
}
