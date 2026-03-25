import Foundation

// MARK: - Severity

enum Severity: String, Codable, CaseIterable, Comparable {
    case critical, high, medium, low, info

    var label: String { rawValue.capitalized }

    var rank: Int {
        switch self {
        case .critical: return 0
        case .high: return 1
        case .medium: return 2
        case .low: return 3
        case .info: return 4
        }
    }

    static func < (lhs: Severity, rhs: Severity) -> Bool {
        lhs.rank < rhs.rank
    }
}

// MARK: - Finding

struct Finding: Identifiable, Codable {
    var id = UUID()
    let title: String
    let severity: Severity
    let description: String
    let remediation: String

    enum CodingKeys: String, CodingKey {
        case title, severity, description, remediation
    }
}

// MARK: - ChecklistItem

struct ChecklistItem: Identifiable, Codable {
    var id = UUID()
    let name: String
    let passed: Bool

    enum CodingKeys: String, CodingKey {
        case name, passed
    }
}

// MARK: - ScanResult

struct ScanResult: Identifiable, Codable {
    var id = UUID()
    let url: String
    let score: Int
    let grade: String
    let findings: [Finding]
    let checklist: [ChecklistItem]
    let scannedAt: Date

    enum CodingKeys: String, CodingKey {
        case url, score, grade, findings, checklist, scannedAt
    }

    var criticalCount: Int { findings.filter { $0.severity == .critical }.count }
    var highCount: Int { findings.filter { $0.severity == .high }.count }
    var mediumCount: Int { findings.filter { $0.severity == .medium }.count }
    var lowCount: Int { findings.filter { $0.severity == .low }.count }
}

// MARK: - Scan Step

enum ScanStep: String, CaseIterable {
    case dnsResolve = "DNS Resolve"
    case portCheck = "Port Check"
    case protocolHandshake = "Protocol Handshake"
    case authProbe = "Auth Probe"
    case capabilityAudit = "Capability Audit"
}

// MARK: - Trend Data Point

struct TrendPoint: Identifiable {
    let id = UUID()
    let date: String
    let score: Int
}
