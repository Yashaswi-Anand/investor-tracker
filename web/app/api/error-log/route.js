/**
 * Browser error reports on their way to the admin error log.
 *
 * lib/error-log-gate.js says what is let through and lib/error-log.js scrubs
 * and writes it. The answer never says why a report was refused.
 */
import { sendErrorLog } from "../../../lib/error-log";
import { cleanReport, createLimiter, MAX_BODY, sameOrigin } from "../../../lib/error-log-gate";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

const allow = createLimiter();
const answer = (status) => new Response(null, { status, headers: { "Cache-Control": "no-store" } });

export async function POST(request) {
  const headers = request.headers;
  const host = headers.get("x-forwarded-host") || headers.get("host");
  if (!sameOrigin(headers.get("origin"), host)) return answer(403);
  if (Number(headers.get("content-length") || 0) > MAX_BODY) return answer(413);

  const address = (headers.get("x-forwarded-for") || "").split(",")[0].trim() || "unknown";
  if (!allow(address)) return answer(429);

  let report = null;
  try {
    const text = await request.text();
    if (text.length > MAX_BODY) return answer(413);
    report = cleanReport(JSON.parse(text));
  } catch {
    // Not JSON: refused below.
  }
  if (!report) return answer(400);
  await sendErrorLog(report);
  return answer(204);
}
