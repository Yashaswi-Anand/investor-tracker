import Link from "next/link";

/** The gear in the header: notification settings. */
export default function SettingsLink() {
  return (
    <Link
      href="/settings/notifications"
      className="theme-toggle"
      aria-label="Notification settings"
      title="Notification settings"
    >
      <svg viewBox="0 0 24 24" fill="none" aria-hidden="true">
        <path
          d="M12 15.2a3.2 3.2 0 1 0 0-6.4 3.2 3.2 0 0 0 0 6.4Z"
          stroke="currentColor"
          strokeWidth="1.8"
        />
        <path
          d="M19.4 13.5c.04-.49.04-.99 0-1.48l1.9-1.48-1.8-3.12-2.27.92a7.4 7.4 0 0 0-1.28-.74L15.6 5.2h-3.6l-.35 2.4c-.45.2-.88.44-1.28.74L8.1 7.42 6.3 10.54l1.9 1.48c-.05.49-.05.99 0 1.48L6.3 14.98l1.8 3.12 2.27-.92c.4.3.83.54 1.28.74l.35 2.4h3.6l.35-2.4c.45-.2.88-.44 1.28-.74l2.27.92 1.8-3.12-1.9-1.48Z"
          stroke="currentColor"
          strokeWidth="1.8"
          strokeLinejoin="round"
        />
      </svg>
    </Link>
  );
}
