import Foundation

/// Deterministic scan engine that mirrors the web app's simulated scan logic.
/// Does NOT probe external servers — all results are locally generated.
@MainActor
final class ScanEngine: ObservableObject {
    @Published var isScanning = false
    @Published var currentStep = 0
    @Published var result: ScanResult?
    @Published var error: String?
    @Published var scanHistory: [ScanResult] = MockData.recentScans

    private var stepTimer: Timer?

    // MARK: - Scan

    func scan(urlString: String) {
        error = nil
        result = nil

        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            error = "Please enter a URL."
            return
        }
        guard trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") else {
            error = "URL must start with http:// or https://"
            return
        }
        guard URL(string: trimmed) != nil else {
            error = "Please enter a valid URL."
            return
        }

        isScanning = true
        currentStep = 0

        // Animate through 5 scan steps
        stepTimer?.invalidate()
        stepTimer = Timer.scheduledTimer(withTimeInterval: 0.7, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else { timer.invalidate(); return }
                if self.currentStep < ScanStep.allCases.count - 1 {
                    self.currentStep += 1
                } else {
                    timer.invalidate()
                }
            }
        }

        // Simulate network delay, then generate results
        Task {
            try? await Task.sleep(for: .seconds(3.5))
            stepTimer?.invalidate()
            let scanResult = Self.generateFindings(for: trimmed)
            self.result = scanResult
            self.scanHistory.insert(scanResult, at: 0)
            self.isScanning = false
        }
    }

    // MARK: - Deterministic hash (matches web app)

    private static func hashURL(_ url: String) -> Int {
        var hash: Int32 = 0
        for char in url.unicodeScalars {
            hash = (hash &* 31 &+ Int32(char.value))
        }
        return Int(abs(hash))
    }

    private static func getGrade(_ score: Int) -> String {
        if score >= 80 { return "A" }
        if score >= 60 { return "B" }
        if score >= 40 { return "C" }
        if score >= 20 { return "D" }
        return "F"
    }

    // MARK: - Generate findings (mirrors route.ts logic)

    static func generateFindings(for urlString: String) -> ScanResult {
        guard let parsed = URL(string: urlString) else {
            return ScanResult(url: urlString, score: 0, grade: "F",
                              findings: [], checklist: [], scannedAt: Date())
        }

        let isHTTPS = parsed.scheme == "https"
        let hostname = parsed.host ?? ""
        let hash = hashURL(urlString)

        var findings: [Finding] = []
        var score = 100

        // ── TLS ──
        let tlsOk = isHTTPS
        if !tlsOk {
            findings.append(Finding(
                title: "No TLS encryption",
                severity: .critical,
                description: "The MCP server is served over plain HTTP. All communication — including authentication tokens and tool outputs — can be intercepted by a network observer.",
                remediation: "Configure TLS on your server and redirect all HTTP traffic to HTTPS. Use a certificate from Let's Encrypt or your cloud provider."
            ))
            score -= 25
        } else if hash % 7 == 0 {
            findings.append(Finding(
                title: "TLS certificate expires soon",
                severity: .medium,
                description: "The server's TLS certificate expires within 14 days. If it lapses, clients will refuse to connect.",
                remediation: "Renew your TLS certificate. Use automated renewal via certbot or your cloud provider's certificate manager."
            ))
            score -= 5
        }

        // ── Authentication ──
        let hasAuth = hash % 3 != 0
        if !hasAuth {
            findings.append(Finding(
                title: "No authentication required",
                severity: .critical,
                description: "The MCP server accepts connections without any authentication. Any client can invoke tools and access resources.",
                remediation: "Implement token-based authentication (Bearer tokens or API keys) on all MCP endpoints. Use OAuth 2.0 for production deployments."
            ))
            score -= 30
        } else if hash % 5 == 0 {
            findings.append(Finding(
                title: "Basic Auth over cleartext",
                severity: isHTTPS ? .low : .high,
                description: "The server uses HTTP Basic Authentication, which transmits credentials in base64 (not encrypted). This is only safe over TLS.",
                remediation: "Switch to Bearer token authentication. If you must use Basic Auth, ensure it is only available over HTTPS."
            ))
            score -= isHTTPS ? 3 : 15
        }

        // ── Rate Limiting ──
        let hasRateLimit = hash % 4 != 0
        if !hasRateLimit {
            findings.append(Finding(
                title: "No rate limiting detected",
                severity: .high,
                description: "The server does not appear to enforce request rate limits. An attacker could send high-volume requests to exhaust resources or abuse tool capabilities.",
                remediation: "Implement rate limiting middleware (e.g., token bucket or sliding window). Limit by IP and by authenticated user. Return HTTP 429 when limits are exceeded."
            ))
            score -= 12
        }

        // ── Input Validation ──
        let hasInputVal = hash % 5 != 2
        if !hasInputVal {
            findings.append(Finding(
                title: "Insufficient input validation",
                severity: .high,
                description: "Tool invocations accept arbitrary inputs without schema validation. Malformed or oversized payloads could trigger unexpected server behavior.",
                remediation: "Define JSON Schema for every tool's input parameters. Validate all inputs server-side before processing. Enforce maximum payload sizes."
            ))
            score -= 12
        }

        // ── Capability Restrictions ──
        let hasCapRestrictions = hash % 6 != 0
        if !hasCapRestrictions {
            findings.append(Finding(
                title: "Unrestricted tool capabilities",
                severity: .critical,
                description: "All tools are exposed to every connected client without scoping. A compromised or malicious client could invoke privileged operations.",
                remediation: "Implement capability-based access control. Define which tools each client role can invoke. Use the MCP capability negotiation protocol."
            ))
            score -= 20
        } else if hash % 8 == 0 {
            findings.append(Finding(
                title: "Broad resource access scope",
                severity: .medium,
                description: "The server grants access to a wide filesystem or network scope via resource URIs. Clients may read data outside the intended boundary.",
                remediation: "Restrict resource URIs to specific directories or prefixes. Implement allowlist-based resource access control."
            ))
            score -= 7
        }

        // ── Security Headers ──
        var missingHeaders: [String] = []
        if hash % 3 == 1 { missingHeaders.append("Content-Security-Policy") }
        if hash % 4 == 2 { missingHeaders.append("X-Frame-Options") }
        if hash % 5 == 3 { missingHeaders.append("X-Content-Type-Options") }
        if !isHTTPS || hash % 6 == 4 { missingHeaders.append("Strict-Transport-Security") }

        if !missingHeaders.isEmpty {
            let plural = missingHeaders.count > 1
            findings.append(Finding(
                title: "Missing security header\(plural ? "s" : ""): \(missingHeaders.joined(separator: ", "))",
                severity: missingHeaders.count >= 3 ? .medium : .low,
                description: "The server response is missing \(missingHeaders.count) security header\(plural ? "s" : "") that help protect against common web attacks.",
                remediation: "Add the following headers to all responses: \(missingHeaders.joined(separator: ", "))."
            ))
            score -= missingHeaders.count * 3
        }

        // ── Protocol version ──
        if hash % 9 == 0 {
            findings.append(Finding(
                title: "MCP protocol version outdated",
                severity: .medium,
                description: "The server appears to implement an older version of the MCP protocol that lacks security improvements introduced in recent revisions.",
                remediation: "Update your MCP server SDK to the latest version. Review the MCP changelog for security-relevant changes."
            ))
            score -= 5
        }

        // ── Verbose errors ──
        if hash % 11 == 0 {
            findings.append(Finding(
                title: "Verbose error messages expose internals",
                severity: .low,
                description: "Error responses include stack traces and internal paths that could help an attacker understand the server architecture.",
                remediation: "Configure your server to return generic error messages in production. Log detailed errors server-side only."
            ))
            score -= 3
        }

        // ── Localhost ──
        if hostname.contains("localhost") || hostname == "127.0.0.1" {
            findings.append(Finding(
                title: "Server bound to localhost only",
                severity: .info,
                description: "The server is only accessible on localhost, which limits exposure but prevents legitimate remote clients from connecting.",
                remediation: "This is fine for development. For production, bind to 0.0.0.0 behind a reverse proxy with TLS."
            ))
        }

        // ── Non-standard port ──
        if let port = parsed.port, port != 443 && port != 80 {
            findings.append(Finding(
                title: "Non-standard port in use",
                severity: .info,
                description: "The server is running on port \(port). Non-standard ports may complicate firewall rules and monitoring.",
                remediation: "Consider running behind a reverse proxy on standard ports (443 for HTTPS, 80 for HTTP redirect)."
            ))
        }

        // Clamp score
        score = max(0, min(100, score))

        // Sort by severity
        findings.sort { $0.severity < $1.severity }

        // Checklist
        let checklist = [
            ChecklistItem(name: "Authentication", passed: hasAuth),
            ChecklistItem(name: "TLS / HTTPS", passed: tlsOk),
            ChecklistItem(name: "Rate Limiting", passed: hasRateLimit),
            ChecklistItem(name: "Input Validation", passed: hasInputVal),
            ChecklistItem(name: "Capability Restrictions", passed: hasCapRestrictions),
        ]

        return ScanResult(
            url: urlString,
            score: score,
            grade: getGrade(score),
            findings: findings,
            checklist: checklist,
            scannedAt: Date()
        )
    }
}
