/**
 * Next.js calls onRequestError when a page, a layout or an API route throws
 * on this site's server. Each one goes to the admin error log
 * (lib/error-log.js) as source "server", with the digest Next shows the
 * reader, so a browser report and its server cause can be matched up.
 */

export async function onRequestError(error, request, context) {
  try {
    const { sendErrorLog } = await import("./lib/error-log");
    const path = String(request?.path || "").split("?")[0];
    await sendErrorLog({
      source: "server",
      level: "error",
      message: `${error?.name && error.name !== "Error" ? `${error.name}: ` : ""}${error?.message || String(error)}`,
      where: path || context?.routePath || "",
      detail: [
        `${request?.method || "GET"} ${path}`,
        context?.routePath ? `Route: ${context.routePath} (${context.routeType || "?"})` : "",
        error?.digest ? `Digest: ${error.digest}` : "",
        error?.stack || "",
      ]
        .filter(Boolean)
        .join("\n"),
      version: process.env.NEXT_PUBLIC_BUILD_ID || "",
    });
  } catch {
    // Reporting must never add a second failure to the first.
  }
}
