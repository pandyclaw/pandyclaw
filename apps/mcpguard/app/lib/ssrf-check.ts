import dns from "node:dns";

const dnsPromises = dns.promises;

/**
 * Check whether a URL targets a private/internal IP address (SSRF prevention).
 * Resolves the hostname via DNS and validates the resolved IP against known
 * private ranges before any outbound request is made.
 */
export async function checkForSSRF(
  url: string
): Promise<{ safe: boolean; reason?: string }> {
  let parsed: URL;
  try {
    parsed = new URL(url);
  } catch {
    return { safe: false, reason: "Invalid URL" };
  }

  const hostname = parsed.hostname;

  // If the hostname is already an IP literal, check it directly
  if (isPrivateIP(hostname)) {
    return {
      safe: false,
      reason: "Scanning private/internal addresses is not allowed",
    };
  }

  // Resolve DNS and check all returned IPs
  try {
    const ipv4Addresses = await dnsPromises.resolve4(hostname);
    for (const ip of ipv4Addresses) {
      if (isPrivateIP(ip)) {
        return {
          safe: false,
          reason: "Scanning private/internal addresses is not allowed",
        };
      }
    }
  } catch {
    // DNS resolution failed — will be caught later during the actual scan
    // Not an SSRF concern per se, so we allow it through
  }

  // Also check IPv6
  try {
    const ipv6Addresses = await dnsPromises.resolve6(hostname);
    for (const ip of ipv6Addresses) {
      if (isPrivateIP(ip)) {
        return {
          safe: false,
          reason: "Scanning private/internal addresses is not allowed",
        };
      }
    }
  } catch {
    // No AAAA records — fine
  }

  return { safe: true };
}

function isPrivateIP(ip: string): boolean {
  // IPv6 loopback
  if (ip === "::1") return true;

  // IPv6 private ranges: fc00::/7 (fc00-fdff), fe80::/10 (link-local)
  const lowerIp = ip.toLowerCase();
  if (lowerIp.startsWith("fc") || lowerIp.startsWith("fd")) return true;
  if (lowerIp.startsWith("fe80")) return true;

  // IPv4 checks
  const parts = ip.split(".").map(Number);
  if (parts.length !== 4 || parts.some((p) => isNaN(p))) {
    // Not a valid IPv4 — might be an IPv6 we didn't catch, allow through
    return false;
  }

  const [a, b] = parts;

  // 127.0.0.0/8 — loopback
  if (a === 127) return true;
  // 10.0.0.0/8 — private
  if (a === 10) return true;
  // 172.16.0.0/12 — private (172.16-172.31)
  if (a === 172 && b >= 16 && b <= 31) return true;
  // 192.168.0.0/16 — private
  if (a === 192 && b === 168) return true;
  // 169.254.0.0/16 — link-local
  if (a === 169 && b === 254) return true;

  return false;
}
