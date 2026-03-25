import SwiftUI

struct SettingsView: View {
    @AppStorage("autoScanHTTPS") private var autoScanHTTPS = true
    @AppStorage("includeInfoFindings") private var includeInfoFindings = true
    @AppStorage("notifyOnCritical") private var notifyOnCritical = true
    @AppStorage("notifyOnComplete") private var notifyOnComplete = false
    @AppStorage("weeklyDigest") private var weeklyDigest = false
    @AppStorage("scanDepth") private var scanDepth = 1 // 0=Quick, 1=Standard, 2=Deep

    private let scanDepthLabels = ["Quick", "Standard", "Deep"]

    var body: some View {
        NavigationStack {
            List {
                // Scan Preferences
                Section {
                    Toggle("Default to HTTPS", isOn: $autoScanHTTPS)
                    Toggle("Include Info-level findings", isOn: $includeInfoFindings)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Scan Depth")
                            .foregroundStyle(.white)
                        Picker("Scan Depth", selection: $scanDepth) {
                            ForEach(0..<scanDepthLabels.count, id: \.self) { i in
                                Text(scanDepthLabels[i]).tag(i)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Scan Preferences")
                } footer: {
                    Text("Quick scans check TLS and auth only. Standard runs all 5 checks. Deep includes header analysis and protocol version checks.")
                }

                // Notifications
                Section {
                    Toggle("Critical findings alert", isOn: $notifyOnCritical)
                    Toggle("Scan complete notification", isOn: $notifyOnComplete)
                    Toggle("Weekly security digest", isOn: $weeklyDigest)
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Get notified about important security events.")
                }

                // About
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(Theme.zinc400)
                    }
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1")
                            .foregroundStyle(Theme.zinc400)
                    }

                    Link(destination: URL(string: "https://mcpguard.com")!) {
                        HStack {
                            Text("MCPGuard Website")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc400)
                        }
                    }

                    Link(destination: URL(string: "https://mcpguard.com/privacy")!) {
                        HStack {
                            Text("Privacy Policy")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc400)
                        }
                    }
                } header: {
                    Text("About")
                }

                // Data
                Section {
                    Button(role: .destructive) {
                        // Would clear scan history
                    } label: {
                        Text("Clear Scan History")
                    }
                } header: {
                    Text("Data")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .tint(Theme.emerald)
        }
    }
}

#Preview {
    SettingsView()
        .preferredColorScheme(.dark)
}
