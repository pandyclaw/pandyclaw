import Foundation

enum MockData {
    // MARK: - Recent Scans (6 entries matching web app)

    static let recentScans: [ScanResult] = [
        ScanResult(
            url: "https://api.acme.io/mcp",
            score: 82,
            grade: "A",
            findings: [
                Finding(title: "TLS certificate expires soon", severity: .medium,
                        description: "The server's TLS certificate expires within 14 days. If it lapses, clients will refuse to connect.",
                        remediation: "Renew your TLS certificate. Use automated renewal via certbot or your cloud provider's certificate manager."),
                Finding(title: "Missing security header: X-Frame-Options", severity: .low,
                        description: "The server response is missing 1 security header that helps protect against common web attacks.",
                        remediation: "Add X-Frame-Options: DENY to all responses."),
            ],
            checklist: [
                ChecklistItem(name: "Authentication", passed: true),
                ChecklistItem(name: "TLS / HTTPS", passed: true),
                ChecklistItem(name: "Rate Limiting", passed: true),
                ChecklistItem(name: "Input Validation", passed: true),
                ChecklistItem(name: "Capability Restrictions", passed: true),
            ],
            scannedAt: makeDate(day: 25)
        ),
        ScanResult(
            url: "https://mcp.internal.dev",
            score: 54,
            grade: "C",
            findings: [
                Finding(title: "No authentication required", severity: .critical,
                        description: "The MCP server accepts connections without any authentication. Any client can invoke tools and access resources.",
                        remediation: "Implement token-based authentication (Bearer tokens or API keys) on all MCP endpoints. Use OAuth 2.0 for production deployments."),
                Finding(title: "No rate limiting detected", severity: .high,
                        description: "The server does not appear to enforce request rate limits. An attacker could send high-volume requests to exhaust resources.",
                        remediation: "Implement rate limiting middleware. Limit by IP and by authenticated user. Return HTTP 429 when limits are exceeded."),
                Finding(title: "Missing security headers: CSP, HSTS", severity: .medium,
                        description: "The server response is missing 2 security headers that help protect against common web attacks.",
                        remediation: "Add Content-Security-Policy and Strict-Transport-Security headers to all responses."),
            ],
            checklist: [
                ChecklistItem(name: "Authentication", passed: false),
                ChecklistItem(name: "TLS / HTTPS", passed: true),
                ChecklistItem(name: "Rate Limiting", passed: false),
                ChecklistItem(name: "Input Validation", passed: true),
                ChecklistItem(name: "Capability Restrictions", passed: true),
            ],
            scannedAt: makeDate(day: 24)
        ),
        ScanResult(
            url: "https://tools.corp.net/v2",
            score: 71,
            grade: "B",
            findings: [
                Finding(title: "Insufficient input validation", severity: .high,
                        description: "Tool invocations accept arbitrary inputs without schema validation. Malformed or oversized payloads could trigger unexpected server behavior.",
                        remediation: "Define JSON Schema for every tool's input parameters. Validate all inputs server-side before processing."),
                Finding(title: "Broad resource access scope", severity: .medium,
                        description: "The server grants access to a wide filesystem or network scope via resource URIs.",
                        remediation: "Restrict resource URIs to specific directories or prefixes. Implement allowlist-based resource access control."),
                Finding(title: "MCP protocol version outdated", severity: .medium,
                        description: "The server implements an older version of the MCP protocol that lacks security improvements.",
                        remediation: "Update your MCP server SDK to the latest version."),
            ],
            checklist: [
                ChecklistItem(name: "Authentication", passed: true),
                ChecklistItem(name: "TLS / HTTPS", passed: true),
                ChecklistItem(name: "Rate Limiting", passed: true),
                ChecklistItem(name: "Input Validation", passed: false),
                ChecklistItem(name: "Capability Restrictions", passed: true),
            ],
            scannedAt: makeDate(day: 23)
        ),
        ScanResult(
            url: "http://staging-mcp.local:8080",
            score: 28,
            grade: "D",
            findings: [
                Finding(title: "No TLS encryption", severity: .critical,
                        description: "The MCP server is served over plain HTTP. All communication — including authentication tokens and tool outputs — can be intercepted.",
                        remediation: "Configure TLS on your server and redirect all HTTP traffic to HTTPS. Use a certificate from Let's Encrypt or your cloud provider."),
                Finding(title: "No authentication required", severity: .critical,
                        description: "The MCP server accepts connections without any authentication. Any client can invoke tools and access resources.",
                        remediation: "Implement token-based authentication on all MCP endpoints. Use OAuth 2.0 for production deployments."),
                Finding(title: "Unrestricted tool capabilities", severity: .critical,
                        description: "All tools are exposed to every connected client without scoping. A compromised client could invoke privileged operations.",
                        remediation: "Implement capability-based access control. Define which tools each client role can invoke."),
                Finding(title: "No rate limiting detected", severity: .high,
                        description: "The server does not enforce request rate limits.",
                        remediation: "Implement rate limiting middleware (e.g., token bucket or sliding window)."),
                Finding(title: "Missing security headers: CSP, X-Frame-Options, HSTS", severity: .medium,
                        description: "The server response is missing 3 security headers.",
                        remediation: "Add Content-Security-Policy, X-Frame-Options, and Strict-Transport-Security headers."),
                Finding(title: "Verbose error messages expose internals", severity: .low,
                        description: "Error responses include stack traces and internal paths.",
                        remediation: "Configure your server to return generic error messages in production."),
                Finding(title: "Non-standard port in use", severity: .info,
                        description: "The server is running on port 8080. Non-standard ports may complicate firewall rules.",
                        remediation: "Consider running behind a reverse proxy on standard ports."),
            ],
            checklist: [
                ChecklistItem(name: "Authentication", passed: false),
                ChecklistItem(name: "TLS / HTTPS", passed: false),
                ChecklistItem(name: "Rate Limiting", passed: false),
                ChecklistItem(name: "Input Validation", passed: true),
                ChecklistItem(name: "Capability Restrictions", passed: false),
            ],
            scannedAt: makeDate(day: 22)
        ),
        ScanResult(
            url: "https://prod.mcp-server.com",
            score: 91,
            grade: "A",
            findings: [
                Finding(title: "Missing security header: X-Content-Type-Options", severity: .low,
                        description: "The server response is missing the X-Content-Type-Options header.",
                        remediation: "Add X-Content-Type-Options: nosniff to all responses."),
            ],
            checklist: [
                ChecklistItem(name: "Authentication", passed: true),
                ChecklistItem(name: "TLS / HTTPS", passed: true),
                ChecklistItem(name: "Rate Limiting", passed: true),
                ChecklistItem(name: "Input Validation", passed: true),
                ChecklistItem(name: "Capability Restrictions", passed: true),
            ],
            scannedAt: makeDate(day: 21)
        ),
        ScanResult(
            url: "https://beta.mcp-tools.io",
            score: 63,
            grade: "B",
            findings: [
                Finding(title: "No rate limiting detected", severity: .high,
                        description: "The server does not enforce request rate limits. An attacker could exhaust resources.",
                        remediation: "Implement rate limiting middleware. Return HTTP 429 when limits are exceeded."),
                Finding(title: "Insufficient input validation", severity: .high,
                        description: "Tool invocations accept arbitrary inputs without schema validation.",
                        remediation: "Define JSON Schema for every tool's input parameters. Validate all inputs server-side."),
                Finding(title: "Basic Auth over cleartext", severity: .low,
                        description: "The server uses HTTP Basic Authentication, which transmits credentials in base64. This is only safe over TLS.",
                        remediation: "Switch to Bearer token authentication."),
            ],
            checklist: [
                ChecklistItem(name: "Authentication", passed: true),
                ChecklistItem(name: "TLS / HTTPS", passed: true),
                ChecklistItem(name: "Rate Limiting", passed: false),
                ChecklistItem(name: "Input Validation", passed: false),
                ChecklistItem(name: "Capability Restrictions", passed: true),
            ],
            scannedAt: makeDate(day: 20)
        ),
    ]

    // MARK: - Trend Data

    static let trendData: [TrendPoint] = [
        TrendPoint(date: "Mar 13", score: 42),
        TrendPoint(date: "Mar 15", score: 48),
        TrendPoint(date: "Mar 17", score: 55),
        TrendPoint(date: "Mar 19", score: 61),
        TrendPoint(date: "Mar 21", score: 67),
        TrendPoint(date: "Mar 23", score: 71),
        TrendPoint(date: "Mar 25", score: 78),
    ]

    // MARK: - Helpers

    private static func makeDate(day: Int) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 3
        components.day = day
        return Calendar.current.date(from: components) ?? Date()
    }
}
