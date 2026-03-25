import SwiftUI

struct LearnView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Hero
                    VStack(spacing: 8) {
                        Text("MCP Security Guide")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(.white)

                        Text("Everything you need to know about securing Model Context Protocol servers.")
                            .font(.subheadline)
                            .foregroundStyle(Theme.zinc400)
                            .multilineTextAlignment(.center)
                    }

                    // Common Vulnerabilities
                    vulnerabilitiesSection

                    // Best Practices
                    bestPracticesSection

                    // Setup Guides
                    setupGuidesSection
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Learn")
        }
    }

    // MARK: - Vulnerabilities

    private var vulnerabilitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Common Vulnerabilities")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            ForEach(LearnData.vulnerabilities, id: \.title) { vuln in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        SeverityTextBadge(severity: vuln.severity)
                        Text(vuln.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                    }

                    Text(vuln.description)
                        .font(.caption)
                        .foregroundStyle(Theme.zinc400)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("FIX")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Theme.emerald)
                            .tracking(1)
                        Text(vuln.fix)
                            .font(.caption)
                            .foregroundStyle(Theme.zinc300)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.zinc800.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .padding()
                .background(Theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.cardBorder, lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Best Practices

    private var bestPracticesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Security Best Practices")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(LearnData.bestPractices, id: \.title) { bp in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(bp.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(bp.items, id: \.self) { item in
                                HStack(alignment: .top, spacing: 6) {
                                    Circle()
                                        .fill(Theme.emerald)
                                        .frame(width: 5, height: 5)
                                        .padding(.top, 5)
                                    Text(item)
                                        .font(.caption2)
                                        .foregroundStyle(Theme.zinc400)
                                }
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Theme.cardBorder, lineWidth: 1)
                    )
                }
            }
        }
    }

    // MARK: - Setup Guides

    private var setupGuidesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Setup Guides")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            ForEach(LearnData.setupGuides, id: \.title) { guide in
                VStack(alignment: .leading, spacing: 10) {
                    Text(guide.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)

                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(guide.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1)")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(Theme.emerald)
                                    .frame(width: 22, height: 22)
                                    .background(Theme.emerald.opacity(0.2))
                                    .clipShape(Circle())

                                Text(step)
                                    .font(.caption)
                                    .foregroundStyle(Theme.zinc300)
                            }
                        }
                    }
                }
                .padding()
                .background(Theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.cardBorder, lineWidth: 1)
                )
            }
        }
    }
}

// MARK: - Severity Text Badge

private struct SeverityTextBadge: View {
    let severity: String

    private var color: Color {
        switch severity {
        case "Critical": return Theme.critical
        case "High": return Theme.high
        case "Medium": return Theme.medium
        case "Low": return Theme.low
        default: return Theme.info
        }
    }

    var body: some View {
        Text(severity)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Learn Data

private enum LearnData {
    struct Vulnerability {
        let title: String
        let severity: String
        let description: String
        let fix: String
    }

    struct BestPractice {
        let title: String
        let items: [String]
    }

    struct SetupGuide {
        let title: String
        let steps: [String]
    }

    static let vulnerabilities: [Vulnerability] = [
        Vulnerability(
            title: "Unauthenticated Access",
            severity: "Critical",
            description: "Many MCP servers ship with no authentication, allowing any client to invoke tools and read resources. This is the #1 vulnerability in production deployments.",
            fix: "Implement Bearer token or OAuth 2.0 authentication on every endpoint. Reject all unauthenticated requests with HTTP 401."
        ),
        Vulnerability(
            title: "Missing TLS Encryption",
            severity: "Critical",
            description: "MCP servers running over plain HTTP expose all traffic — including API keys, prompts, and tool outputs — to network interception.",
            fix: "Always serve over HTTPS. Use Let's Encrypt for free certificates. Configure HSTS headers to prevent protocol downgrade attacks."
        ),
        Vulnerability(
            title: "Unrestricted Tool Capabilities",
            severity: "High",
            description: "Servers that expose all tools to all clients allow privilege escalation. A compromised client can invoke admin-level operations.",
            fix: "Use MCP's capability negotiation to scope tool access by client role. Apply the principle of least privilege."
        ),
        Vulnerability(
            title: "No Rate Limiting",
            severity: "High",
            description: "Without rate limiting, a single client can exhaust server resources or make thousands of tool calls per second.",
            fix: "Implement per-IP and per-token rate limits. Use a token bucket algorithm. Return HTTP 429 with Retry-After headers."
        ),
        Vulnerability(
            title: "Input Validation Gaps",
            severity: "High",
            description: "Tools that accept free-form string inputs without validation are vulnerable to injection attacks — including prompt injection and path traversal.",
            fix: "Define JSON Schema for every tool input. Validate server-side. Reject inputs that exceed size limits."
        ),
        Vulnerability(
            title: "Verbose Error Messages",
            severity: "Medium",
            description: "Stack traces and internal paths in error responses reveal server architecture and dependency versions to potential attackers.",
            fix: "Return generic error messages in production. Log detailed errors server-side only."
        ),
        Vulnerability(
            title: "Missing Security Headers",
            severity: "Medium",
            description: "Absence of headers like CSP, X-Frame-Options, and HSTS reduces defense-in-depth.",
            fix: "Add Content-Security-Policy, X-Frame-Options: DENY, X-Content-Type-Options: nosniff, and Strict-Transport-Security headers."
        ),
        Vulnerability(
            title: "Stale Protocol Version",
            severity: "Low",
            description: "Running an outdated MCP protocol version means missing security patches and improvements.",
            fix: "Keep your MCP SDK up to date. Subscribe to MCP specification release notes."
        ),
    ]

    static let bestPractices: [BestPractice] = [
        BestPractice(title: "Authentication & Authorization", items: [
            "Use OAuth 2.0 or API key auth on all endpoints",
            "Rotate credentials every 90 days",
            "Implement RBAC for tool permissions",
            "Never embed credentials in client code",
            "Use short-lived tokens with refresh rotation",
        ]),
        BestPractice(title: "Transport Security", items: [
            "Always use HTTPS with TLS 1.2+",
            "Enable HSTS with min 1 year max-age",
            "Use strong cipher suites (ECDHE + AES-GCM)",
            "Redirect HTTP to HTTPS automatically",
            "Pin certificates in high-security envs",
        ]),
        BestPractice(title: "Input & Output Safety", items: [
            "Validate all tool inputs with JSON Schema",
            "Sanitize tool outputs before returning",
            "Enforce max payload sizes (1MB recommended)",
            "Reject unexpected content types",
            "Log suspicious input patterns",
        ]),
        BestPractice(title: "Operational Security", items: [
            "Monitor access logs for anomalies",
            "Alert on authentication failures",
            "Run security scans weekly",
            "Keep all dependencies up to date",
            "Conduct periodic security reviews",
        ]),
    ]

    static let setupGuides: [SetupGuide] = [
        SetupGuide(title: "Adding Authentication", steps: [
            "Install an auth middleware compatible with your MCP SDK",
            "Generate API keys or configure OAuth 2.0 client credentials",
            "Add the middleware before your MCP route handlers",
            "Return HTTP 401 for missing/invalid tokens",
            "Test with MCPGuard to verify authentication is enforced",
        ]),
        SetupGuide(title: "Enabling TLS / HTTPS", steps: [
            "Obtain a TLS certificate (Let's Encrypt is free)",
            "Configure your server or reverse proxy with the certificate",
            "Redirect all HTTP traffic to HTTPS",
            "Add HSTS header: max-age=31536000; includeSubDomains",
            "Verify with MCPGuard that TLS is detected",
        ]),
        SetupGuide(title: "Implementing Rate Limiting", steps: [
            "Choose a strategy: token bucket or sliding window",
            "Set limits per IP (60 req/min) and per API key (1000 req/min)",
            "Return HTTP 429 with a Retry-After header",
            "Consider Redis for distributed rate limiting",
            "Monitor rate limit hits to detect abuse patterns",
        ]),
        SetupGuide(title: "Scoping Tool Capabilities", steps: [
            "Define roles (admin, user, readonly) with tool access lists",
            "Use MCP's capability negotiation during handshake",
            "Implement server-side enforcement",
            "Log all tool invocations with caller identity",
            "Periodically review tool permissions",
        ]),
    ]
}

#Preview {
    LearnView()
        .preferredColorScheme(.dark)
}
