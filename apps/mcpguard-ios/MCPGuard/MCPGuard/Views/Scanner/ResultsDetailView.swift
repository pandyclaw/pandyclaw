import SwiftUI

struct ResultsDetailView: View {
    @Environment(AuthViewModel.self) private var auth
    let result: ScanResult
    @State private var expandedFinding: UUID?
    @State private var showPaywall = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Score Circle
                ScoreCircleView(score: result.score, grade: result.grade)
                    .padding(.top, 8)

                // Security Checklist
                checklist

                // Findings grouped by severity
                findingsSection

                // Industry Comparison
                industryComparison
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Checklist

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SECURITY CHECKLIST")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.zinc400)
                .tracking(1)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(result.checklist) { item in
                    HStack(spacing: 8) {
                        Image(systemName: item.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(item.passed ? Theme.emerald : Theme.critical)
                            .font(.subheadline)
                            .accessibilityLabel(item.passed ? "Passed" : "Failed")

                        Text(item.name)
                            .font(.subheadline)
                            .foregroundStyle(item.passed ? Theme.zinc300 : Theme.zinc400)

                        Spacer()
                    }
                }
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }

    // MARK: - Findings

    private var freeSeverities: [Severity] {
        [.critical, .high]
    }

    private var visibleSeverities: [Severity] {
        auth.isPro ? Severity.allCases : freeSeverities
    }

    private var hiddenFindingsCount: Int {
        guard !auth.isPro else { return 0 }
        return result.findings.filter { !freeSeverities.contains($0.severity) }.count
    }

    private var findingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FINDINGS (\(result.findings.count))")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.zinc400)
                .tracking(1)

            ForEach(visibleSeverities, id: \.self) { severity in
                let items = result.findings.filter { $0.severity == severity }
                if !items.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        // Severity header
                        HStack(spacing: 8) {
                            SeverityBadge(severity: severity)
                            Text("\(items.count) finding\(items.count != 1 ? "s" : "")")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }

                        // Finding cards
                        ForEach(items) { finding in
                            FindingCard(
                                finding: finding,
                                isExpanded: expandedFinding == finding.id,
                                onTap: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        expandedFinding = expandedFinding == finding.id ? nil : finding.id
                                    }
                                }
                            )
                        }
                    }
                }
            }

            // Pro gate banner for hidden severities
            if !auth.isPro && hiddenFindingsCount > 0 {
                Button {
                    showPaywall = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(Theme.zinc400)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(hiddenFindingsCount) more finding\(hiddenFindingsCount != 1 ? "s" : "") hidden")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)
                            Text("Medium, Low & Info severity — upgrade to Pro to see all findings.")
                                .font(.caption2)
                                .foregroundStyle(Theme.zinc500)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(Theme.zinc600)
                    }
                    .padding(12)
                    .background(Theme.zinc800.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Theme.zinc700, lineWidth: 1)
                    )
                }
                .sheet(isPresented: $showPaywall) { PaywallView() }
            }

            if result.findings.isEmpty {
                HStack {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(Theme.emerald)
                    Text("No findings — excellent security posture!")
                        .foregroundStyle(Theme.zinc300)
                }
                .font(.subheadline)
                .padding()
            }
        }
    }

    // MARK: - Industry Comparison

    private var industryComparison: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("VS. INDUSTRY AVERAGE")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.zinc400)
                .tracking(1)

            ComparisonBar(label: "Your Score", value: result.score, color: Theme.emerald)
            ComparisonBar(label: "Industry Average", value: 54, color: Theme.zinc600)
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }
}

// MARK: - Severity Badge

struct SeverityBadge: View {
    let severity: Severity

    var body: some View {
        Text(severity.label)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(Theme.severityColor(severity))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Theme.severityColor(severity).opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Finding Card

private struct FindingCard: View {
    let finding: Finding
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack {
                    Text(finding.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: isExpanded ? "minus" : "plus")
                        .font(.caption)
                        .foregroundStyle(Theme.zinc500)
                        .accessibilityLabel(isExpanded ? "Collapse finding" : "Expand finding")
                }
                .padding(12)
            }

            if isExpanded {
                Divider()
                    .background(Theme.zinc800)

                VStack(alignment: .leading, spacing: 12) {
                    Text(finding.description)
                        .font(.subheadline)
                        .foregroundStyle(Theme.zinc400)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("REMEDIATION")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Theme.emerald)
                            .tracking(1)

                        Text(finding.remediation)
                            .font(.subheadline)
                            .foregroundStyle(Theme.zinc300)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.zinc800.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .padding(12)
            }
        }
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.severityColor(finding.severity).opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Comparison Bar

private struct ComparisonBar: View {
    let label: String
    let value: Int
    let color: Color

    @State private var animatedWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(Theme.zinc400)
                Spacer()
                Text("\(value)")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.white)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.zinc800)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: animatedWidth, height: 8)
                }
                .onAppear {
                    withAnimation(.easeOut(duration: 0.7)) {
                        animatedWidth = geo.size.width * CGFloat(value) / 100.0
                    }
                }
            }
            .frame(height: 8)
        }
    }
}

#Preview {
    NavigationStack {
        ResultsDetailView(result: MockData.recentScans[1])
    }
    .environment(AuthViewModel())
    .preferredColorScheme(.dark)
}
