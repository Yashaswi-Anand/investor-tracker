"use client";

/**
 * Add a PAN, in a modal: the number, a name for it, and consent.
 *
 * Shown on the allotment page when a signed-in reader has none saved — once,
 * not on every visit, because the list is read from Firestore before this is
 * allowed to open — and from "+ Add PAN". Dismissing it is permitted and
 * remembered for the session: someone who came to read the timetable should
 * not be asked twice.
 *
 * THE CONSENT BOX IS NOT DECORATION. A family member's PAN is that person's
 * personal data under the DPDP Act, and the account holder is the one asking
 * to store it. Save stays disabled until they confirm the PAN is theirs or
 * that its holder agreed; lib/pans.js refuses without it, and the database
 * rule records when they did (consentAt).
 *
 * Nothing here can run for a signed-out reader. The caller only renders it
 * behind a uid, and lib/pans.js refuses without one anyway.
 */

import { useState } from "react";

import { addPan, LABEL_PRESETS, MAX_LABEL } from "../../lib/pans";
import Modal from "./Modal";

export default function PanModal({ uid, existing, onClose, onAdded }) {
  const [draft, setDraft] = useState("");
  const [label, setLabel] = useState(existing?.length ? "" : "Self");
  const [consent, setConsent] = useState(false);
  const [nightly, setNightly] = useState(false);
  const [error, setError] = useState(null);
  const [busy, setBusy] = useState(false);

  const submit = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError(null);
    const result = await addPan(uid, draft, existing, { label, consent, nightly });
    setBusy(false);
    if (!result.ok) {
      setError(result.reason);
      return;
    }
    setDraft("");
    if (onAdded) onAdded();
    onClose();
  };

  return (
    <Modal title="Add a PAN" onClose={onClose} labelledBy="pan-modal-title">
      <p className="modal-lede">
        Yours or a family member&apos;s. Saved to your account, visible only to
        you, shown masked on screen.
      </p>

      <form onSubmit={submit}>
        <div className="modal-field">
          <input
            className="pan-input modal-input modal-pan"
            value={draft}
            onChange={(e) => {
              setDraft(e.target.value.toUpperCase());
              setError(null);
            }}
            placeholder="ABCDE1234F"
            maxLength={10}
            autoComplete="off"
            autoCapitalize="characters"
            spellCheck={false}
            aria-label="PAN"
            aria-invalid={error ? "true" : undefined}
          />
        </div>

        <div className="modal-field">
          <label className="pan-label-field">
            <span className="pan-label-caption">Whose PAN is this?</span>
            <input
              className="pan-input modal-input"
              value={label}
              onChange={(e) => setLabel(e.target.value.slice(0, MAX_LABEL))}
              placeholder="e.g. Self, Mom, Dad"
              maxLength={MAX_LABEL}
              autoComplete="off"
            />
          </label>
          <div className="pan-label-presets" role="group" aria-label="Quick names">
            {LABEL_PRESETS.map((preset) => (
              <button
                key={preset}
                type="button"
                className="pan-label-chip"
                data-active={label === preset || undefined}
                aria-pressed={label === preset}
                onClick={() => setLabel(preset)}
              >
                {preset}
              </button>
            ))}
          </div>
        </div>

        <label className="pan-consent">
          <input
            type="checkbox"
            checked={consent}
            onChange={(e) => {
              setConsent(e.target.checked);
              setError(null);
            }}
          />
          <span>
            This PAN is mine, or its holder has agreed to me saving it here to
            check their IPO allotment. I can delete it at any time.
          </span>
        </label>

        <label className="pan-consent pan-consent-optional">
          <input
            type="checkbox"
            checked={nightly}
            onChange={(e) => setNightly(e.target.checked)}
          />
          <span>
            <strong>Optional:</strong> check this PAN for me every night. After an
            IPO&apos;s allotment, our server sends this PAN to that IPO&apos;s
            registrar and saves the answer here. You can switch it off any time.
          </span>
        </label>

        <button
          type="submit"
          className="lookup-btn lookup-btn-lg modal-go"
          disabled={busy || !draft.trim() || !consent}
        >
          {busy ? "Saving…" : "Save PAN"}
        </button>
      </form>

      {error ? (
        <p className="auth-error" role="alert">
          {error}
        </p>
      ) : null}

      <button type="button" className="link-btn modal-dismiss" onClick={onClose}>
        Not now
      </button>
    </Modal>
  );
}
