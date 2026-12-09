import { getNotificationFeed } from "../../../lib/data";
import NotificationHistory from "../../components/NotificationHistory";
import NotificationSettings from "../../components/NotificationSettings";

// The recent-alerts list must be current, like every page on this site.
export const dynamic = "force-dynamic";

// A settings page: nothing for a search engine, and its content depends on
// the browser looking at it.
export const metadata = {
  title: "Notification settings",
  description: "Choose which IPO alerts you get.",
  alternates: { canonical: "/settings/notifications" },
  robots: { index: false, follow: false },
};

export default async function NotificationSettingsPage() {
  const feed = await getNotificationFeed();
  return (
    <div className="container page-pad">
      <div className="notif-wrap">
        <h1 className="notif-h1">Notifications</h1>
        <NotificationSettings />
        <NotificationHistory items={feed} />
      </div>
    </div>
  );
}
