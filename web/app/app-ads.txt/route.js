/**
 * /app-ads.txt — who is authorised to sell the Android app's ad space.
 *
 * AdMob reads it from the developer website named in the Play listing, which
 * is this site. For a subdomain Google asks the subdomain first and the root
 * domain after, so unlike /ads.txt this file is the one that counts:
 * https://support.google.com/admob/answer/9363762
 *
 * 404 without a real AdMob publisher id, for the reason in ads.txt.
 */

import { adsTxtLine, sellersFile } from "../../lib/ads";
import { ADMOB } from "../../lib/config";

export const dynamic = "force-dynamic";

export function GET() {
  return sellersFile(adsTxtLine(ADMOB.publisherId));
}
