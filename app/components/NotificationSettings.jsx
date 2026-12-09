"use client";

/**
 * Notification settings: the master switch, one switch per alert type,
 * the browser's permission state, and a test.
 *
 * WHAT A SIGNED-OUT READER GETS. Notifications do not need an account: the
 * choices live in this browser and on its push registration. Signing in
 * moves them to the account, so they follow the reader to every device.
 *
 * THE MASTER SWITCH DOES NOT ERASE ANYTHING. Turning it off greys out the
 * six switches and stops alerts; their positions are kept, so turning it
 * back on restores exactly what was chosen.
 */

import Link from "next/link";
import { useCallback, useEffect, useRef, useState } from "react";
import { useAuth } from "./AuthProvider";
import {
  NOTIFICATION_TYPES,
  deviceId,
  enable,
  loadAccountSettings,
  normalise,
  permissionState,
  pushSupport,
  readLocalSettings,
  showTestNotification,
  update,
  writeLocalSettings,
} from "../../lib/notifications";

const SUPPORT_TEXT = {
  "not-configured": "Notifications are not set up on this site yet.",
  unsupported: "This browser cannot receive notifications from websites.",
  "ios-install":
    "On iPhone and iPad, add this site to your Home Screen (Share → Add to Home Screen), then open it from there to turn on notifications.",
};

function Switch({ checked, disabled, onChange, label, id }) {
  return (
    <button
      type="button"
      role="switch"
      id={id}
      aria-checked={checked}
      aria-label={label}
      disabled={disabled}
      className="switch"
      data-on={checked}
      onClick={() => onChange(!checked)}
    >
      <span className="switch-knob" aria-hidden="true" />
    </button>
  );
}

export default function NotificationSettings() {
  const { user, loading } = useAuth();
  const uid = user?.uid || null;

  const [settings, setSettings] = useState(null); // null until read
  const [support, setSupport] = useState(null);
  const [permission, setPermission] = useState("default");
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState(null); // {tone: "ok"|"error", text}
  const [device, setDevice] = useState(null);
  const loadedFor = useRef(undefined);

  useEffect(() => {
    // This browser's choices draw at once; the account copy, if there is
    // one, replaces them when sign-in has settled (below).
    setSettings((current) => current || readLocalSettings());
    pushSupport().then(setSupport);
    setPermission(permissionState());
    setDevice(deviceId());
  }, []);

  // Read the settings once auth has settled, and again if the reader signs
  // in or out on this page. The account copy wins; with none, this
  // browser's choices become the account's on the next save.
  useEffect(() => {
    if (loading || loadedFor.current === uid) return;
    loadedFor.current = uid;
    const local = readLocalSettings();
    if (!uid) {
      setSettings(local);
      return;
    }
    loadAccountSettings(uid)
      .then((account) => {
        const chosen = account || local;
        setSettings(chosen);
        writeLocalSettings(chosen);
        // Stamp this browser's registration with the account (or clear it)
        // so the scheduler applies the right settings to it.
        if (permissionState() === "granted" && chosen.enabled) {
          return update(chosen, uid);
        }
        return null;
      })
      .catch(() => setSettings(local));
  }, [uid, loading]);

  const say = (tone, text) => setNotice({ tone, text });

  const save = useCallback(
    async (next) => {
      const previous = settings;
      setSettings(next); // optimistic: the switch moves at once
      setBusy(true);
      try {
        await update(next, uid);
        say("ok", "Saved.");
      } catch {
        setSettings(previous);
        say("error", "Could not save. Check your connection and try again.");
      } finally {
        setBusy(false);
      }
    },
    [settings, uid]
  );

  async function onMaster(on) {
    setNotice(null);
    if (!on) {
      await save({ ...settings, enabled: false });
      return;
    }
    setBusy(true);
    try {
      const result = await enable(settings, uid);
      setPermission(permissionState());
      if (result === "granted") {
        setSettings(normalise({ ...settings, enabled: true }));
        say("ok", "Notifications are on.");
      } else if (result === "denied") {
        say("error", "Notifications are blocked for this site. See below to allow them.");
      } else {
        say("error", "Permission was not given, so notifications stay off.");
      }
    } catch {
      say("error", "Could not turn notifications on. Check your connection and try again.");
    } finally {
      setBusy(false);
    }
  }

  async function onTest() {
    setNotice(null);
    try {
      await showTestNotification();
      say("ok", "Test sent — it should appear now.");
    } catch {
      say("error", "This browser would not show a notification.");
    }
  }

  if (settings === null || support === null) {
    return <div className="card notif-card notif-skeleton" aria-busy="true" />;
  }

  const blocked = permission === "denied";
  const usable = support.ok && !blocked;
  const masterOn = settings.enabled && permission === "granted";
  const masterDisabled = busy || !usable;

  return (
    <section className="card notif-card" aria-labelledby="notif-heading">
      <div className="notif-master">
        <div className="notif-master-text">
          <h2 id="notif-heading" className="notif-title">IPO alerts</h2>
          <p className="notif-sub">
            {masterOn
              ? "On for this device."
              : "Get an alert on the days that matter, without opening the site."}
          </p>
        </div>
        <Switch
          id="notif-master"
          label="Notifications"
          checked={masterOn}
          disabled={masterDisabled}
          onChange={onMaster}
        />
      </div>

      {!support.ok && <p className="notif-note">{SUPPORT_TEXT[support.reason] || SUPPORT_TEXT.unsupported}</p>}

      {support.ok && blocked && (
        <div className="notif-note notif-note-warn" role="status">
          <strong>Notifications are blocked for this site.</strong> Click the lock or
          settings icon beside the address bar, set Notifications to Allow, then reload
          this page. On Android, also check Settings → Apps → your browser → Notifications.
        </div>
      )}

      {support.ok && !blocked && permission !== "granted" && !settings.enabled && (
        <p className="notif-note">
          Your browser will ask for permission when you turn this on.
        </p>
      )}

      <ul className="notif-list" aria-label="Alert types">
        {NOTIFICATION_TYPES.map((type) => {
          const id = `notif-${type.key}`;
          return (
            <li key={type.key} className="notif-row" data-dim={!masterOn}>
              <label htmlFor={id} className="notif-row-text">
                <span className="notif-row-label">{type.label}</span>
                <span className="notif-row-hint">{type.hint}</span>
              </label>
              <Switch
                id={id}
                label={type.label}
                checked={settings.prefs[type.key]}
                disabled={!masterOn || busy}
                onChange={(value) =>
                  save({ ...settings, prefs: { ...settings.prefs, [type.key]: value } })
                }
              />
            </li>
          );
        })}
      </ul>

      <div className="notif-foot">
        <button
          type="button"
          className="ghost-btn"
          onClick={onTest}
          disabled={!masterOn || busy}
        >
          Send a test notification
        </button>
        <span className="notif-scope">
          {uid ? (
            "Saved to your account — applies on every device you sign in on."
          ) : (
            <>
              Saved in this browser.{" "}
              <Link href="/login?next=/settings/notifications">Sign in</Link> to use the same
              choices on all your devices.
            </>
          )}
        </span>
      </div>

      <p className="notif-status" role="status" aria-live="polite" data-tone={notice?.tone}>
        {notice?.text || ""}
      </p>

      {device && (
        <details className="notif-device">
          <summary>Device ID (for support)</summary>
          <code>{device}</code>
        </details>
      )}
    </section>
  );
}
