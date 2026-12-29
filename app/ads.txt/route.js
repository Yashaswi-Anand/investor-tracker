/**
 * /ads.txt — who is authorised to sell this site's inventory.
 *
 * Generated rather than checked in as a static file, for the same reason the
 * contact address is: a file shipped with "pub-0000000000000000" in it is a
 * lie that sits in production until someone remembers. With no publisher id
 * configured this 404s, which is exactly what a site with no ads should do.
 *
 * WHERE GOOGLE ACTUALLY LOOKS. This site is a subdomain. AdSense lists sites
 * by root domain and its crawler reads https://socialriser.com/ads.txt, not
 * this file, unless that root file points here with a `subdomain=` line.
 * The root domain is a separate project (see ADSENSE.md); this route exists
 * so the subdomain answers correctly too and so the line is defined in one
 * tested place (lib/ads.js).
 *
 * The line itself is the one AdSense asks every publisher for. DIRECT means
 * the account is the seller of record; f08c47fec0942fa0 is Google's own
 * certification id and is the same for everyone.
 */

import { adsTxtLine, sellersFile } from "../../lib/ads";
import { ADS } from "../../lib/config";

export const dynamic = "force-dynamic";

export function GET() {
  return sellersFile(adsTxtLine(ADS.publisherId));
}
