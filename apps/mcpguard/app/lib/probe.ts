/**
 * Real URL prober — fetches target and analyzes security headers + TLS.
 */

export interface ProbeResult {
  reachable: boolean;
  statusCode: number | null;
  responseTimeMs: number;
  headers: Record<string, string>;
  isHTTPS: boolean;
  securityHeaders: {
    hasCSP: boolean;
    hasHSTS: boolean;
    hasXFrame: boolean;
    hasXContent: boolean;
    hasCORS: boolean;
    corsValue: string | null;
    serverHeader: string | null;
  };
  authRequired: boolean;
  error: string | null;
}

export async function probeURL(url: string): Promise<ProbeResult> {
  const start = Date.now();
  const result: ProbeResult = {
    reachable: false, statusCode: null, responseTimeMs: 0,
    headers: {}, isHTTPS: url.startsWith("https"),
    securityHeaders: {
      hasCSP: false, hasHSTS: false, hasXFrame: false,
      hasXContent: false, hasCORS: false, corsValue: null, serverHeader: null,
    },
    authRequired: false, error: null,
  };

  try {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 10_000);
    const res = await fetch(url, {
      method: "HEAD",
      signal: controller.signal,
      redirect: "follow",
      headers: { "User-Agent": "MCPGuard-Scanner/1.0" },
    });
    clearTimeout(timeout);

    result.reachable = true;
    result.statusCode = res.status;
    result.responseTimeMs = Date.now() - start;

    // Collect all headers
    res.headers.forEach((v, k) => { result.headers[k.toLowerCase()] = v; });

    const h = result.headers;
    const sh = result.securityHeaders;
    sh.hasCSP = !!h["content-security-policy"];
    sh.hasHSTS = !!h["strict-transport-security"];
    sh.hasXFrame = !!h["x-frame-options"];
    sh.hasXContent = !!h["x-content-type-options"];
    sh.hasCORS = !!h["access-control-allow-origin"];
    sh.corsValue = h["access-control-allow-origin"] || null;
    sh.serverHeader = h["server"] || null;

    result.authRequired = res.status === 401 || res.status === 403;

  } catch (err) {
    result.responseTimeMs = Date.now() - start;
    result.error = err instanceof Error ? err.message : String(err);
    if (result.error.includes("abort")) result.error = "Timeout (10s)";
  }

  return result;
}
