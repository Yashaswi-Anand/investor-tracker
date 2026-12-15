/**
 * Browser side, admins only: read and tidy the error log (lib/error-log.js
 * explains what is in it). The rules refuse all of this to anyone else.
 */

import { LOG_COLLECTION } from "./error-log";
import { getDb } from "./site-config";

/** How many entries the Errors tab shows, newest first. */
export const LOG_LIMIT = 300;

function notConfigured() {
  return Object.assign(new Error("app/not-configured"), { code: "app/not-configured" });
}

/** Live list, newest first. Returns an unsubscribe function. */
export async function watchErrorLogs(onChange, onError) {
  const db = await getDb();
  if (!db) return () => {};
  const { collection, limit, onSnapshot, orderBy, query } = await import("firebase/firestore");
  return onSnapshot(
    query(collection(db, LOG_COLLECTION), orderBy("lastAt", "desc"), limit(LOG_LIMIT)),
    (snap) =>
      onChange(
        snap.docs.map((d) => {
          const data = d.data();
          return {
            id: d.id,
            source: String(data.source || "?"),
            level: data.level === "warning" ? "warning" : "error",
            message: String(data.message || ""),
            where: String(data.where || ""),
            detail: String(data.detail || ""),
            version: String(data.version || ""),
            count: Number(data.count) || 1,
            lastAt: data.lastAt?.toDate ? data.lastAt.toDate() : null,
            resolved: data.resolved === true,
          };
        })
      ),
    (error) => onError && onError(error)
  );
}

/** Mark an entry fixed (or open again). It reopens by itself if it recurs. */
export async function setLogResolved(id, resolved) {
  const db = await getDb();
  if (!db) throw notConfigured();
  const { doc, updateDoc } = await import("firebase/firestore");
  await updateDoc(doc(db, LOG_COLLECTION, id), { resolved: resolved === true });
}

/** Delete entries outright, in batches Firestore accepts. */
export async function deleteLogs(ids) {
  const db = await getDb();
  if (!db) throw notConfigured();
  const { doc, writeBatch } = await import("firebase/firestore");
  for (let i = 0; i < ids.length; i += 400) {
    const batch = writeBatch(db);
    for (const id of ids.slice(i, i + 400)) batch.delete(doc(db, LOG_COLLECTION, id));
    await batch.commit();
  }
}
