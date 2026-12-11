"use client";

/**
 * Whether the signed-in user is a site admin (has an admins/{uid} entry in
 * Firestore). Resolves to false for everyone else, and while signed out.
 * `checking` is true until the answer is known, so a page can avoid
 * flashing "not allowed" at an admin.
 */

import { useEffect, useState } from "react";

import { isAdmin } from "../../lib/site-config";
import { useAuth } from "./AuthProvider";

export default function useIsAdmin() {
  const { user, loading } = useAuth();
  const uid = user?.uid || null;
  const [state, setState] = useState({ uid: null, admin: false });

  useEffect(() => {
    if (!uid) return undefined;
    let alive = true;
    isAdmin(uid).then((admin) => {
      if (alive) setState({ uid, admin });
    });
    return () => {
      alive = false;
    };
  }, [uid]);

  const known = !loading && (!uid || state.uid === uid);
  return { admin: Boolean(uid && state.uid === uid && state.admin), checking: !known };
}
