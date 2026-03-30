import SwiftUI

struct ScannerView: View {
    @Environment(AuthViewModel.self) private var auth
    @StateObject private var engine = ScanEngine()
    @State private var urlText = ""
    @State private var showLimitAlert = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("MCP")
                            .foregroundStyle(Theme.emerald) +
                        Text("Guard Scanner")
                            .foregroundStyle(.white)
                    }
                    .font(.largeTitle.weight(.bold))

                    Text("Check your MCP server's security posture in seconds.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.zinc400)

                    // Usage indicator
                    UsageIndicator(feature: "scan", limit: 2, isPro: auth.isPro, icon: "shield.fill")

                    // URL Input
                    HStack(spacing: 12) {
                        TextField("https://your-mcp-server.com", text: $urlText)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Theme.zinc900)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Theme.zinc700, lineWidth: 1)
                            )
                            .foregroundStyle(.white)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.go)
                            .onSubmit { performScan() }

                        Button {
                            performScan()
                        } label: {
                            Text(engine.isScanning ? "Scanning..." : "Scan")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Theme.emerald)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .shadow(color: Theme.emerald.opacity(0.3), radius: 8, y: 4)
                        }
                        .disabled(engine.isScanning)
                        .opacity(engine.isScanning ? 0.5 : 1)
                        .accessibilityLabel("Start security scan")
                    }

                    // Error
                    if let error = engine.error {
                        Text(error)
                            .font(.subheadline)
                            .foregroundStyle(Theme.critical)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.critical.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Theme.critical.opacity(0.3), lineWidth: 1)
                            )
                    }

                    // Scan Progress
                    if engine.isScanning {
                        scanProgress
                    }

                    // Results
                    if let result = engine.result, !engine.isScanning {
                        ResultsDetailView(result: result)
                    }
                }
                .padding()
            }
            .dismissKeyboardOnTap()
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .navigationTitle("Scanner")
            .refreshable {
                if !urlText.isEmpty {
                    performScan()
                }
            }
            .onChange(of: engine.isScanning) { wasScanning, isNowScanning in
                if wasScanning && !isNowScanning && engine.result != nil {
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                }
            }
            .alert("Daily Limit Reached", isPresented: $showLimitAlert) {
                Button("Upgrade to Pro") { showPaywall = true }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Free plan allows 2 scans per day.")
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }

    // MARK: - Perform Scan with Usage Gate

    private func performScan() {
        guard UsageLimits.shared.canUse("scan", limit: 2, isPro: auth.isPro) else {
            showLimitAlert = true
            return
        }
        engine.scan(urlString: urlText)
        UsageLimits.shared.increment("scan")
    }

    // MARK: - Scan Progress

    private var scanProgress: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Scanning...")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Theme.zinc400)

            ForEach(Array(ScanStep.allCases.enumerated()), id: \.element) { index, step in
                HStack(spacing: 12) {
                    Circle()
                        .fill(stepColor(index: index))
                        .frame(width: 10, height: 10)
                        .scaleEffect(index == engine.currentStep ? 1.3 : 1.0)
                        .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true),
                                   value: index == engine.currentStep)

                    Text(step.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(index <= engine.currentStep ? .white : Theme.zinc600)

                    Spacer()

                    if index < engine.currentStep {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Theme.emerald)
                    } else if index == engine.currentStep {
                        ProgressView()
                            .controlSize(.small)
                            .tint(Theme.emerald)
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
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.easeInOut, value: engine.isScanning)
    }

    private func stepColor(index: Int) -> Color {
        if index < engine.currentStep { return Theme.emerald }
        if index == engine.currentStep { return Theme.emerald }
        return Theme.zinc700
    }
}

#Preview {
    ScannerView()
        .environment(AuthViewModel())
        .preferredColorScheme(.dark)
}
