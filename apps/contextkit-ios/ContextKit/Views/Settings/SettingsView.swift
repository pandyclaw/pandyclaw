import SwiftUI

struct SettingsView: View {
    @AppStorage("defaultStrategy") private var defaultStrategy = "smart-pack"
    @AppStorage("defaultTokenBudget") private var defaultTokenBudget = 128_000
    @AppStorage("outputFormat") private var outputFormat = "xml"

    private let strategies = ["full", "summary", "smart-pack"]
    private let formats = ["text", "xml", "markdown"]
    private let budgetPresets = [
        ("32K", 32_000), ("64K", 64_000), ("100K", 100_000),
        ("128K", 128_000), ("200K", 200_000),
    ]

    var body: some View {
        NavigationStack {
            List {
                // Defaults
                Section {
                    Picker("Default Strategy", selection: $defaultStrategy) {
                        ForEach(strategies, id: \.self) { s in
                            Text(s).tag(s)
                        }
                    }
                    .foregroundStyle(Theme.zinc100)

                    Picker("Token Budget", selection: $defaultTokenBudget) {
                        ForEach(budgetPresets, id: \.1) { preset in
                            Text(preset.0).tag(preset.1)
                        }
                    }
                    .foregroundStyle(Theme.zinc100)

                    Picker("Output Format", selection: $outputFormat) {
                        ForEach(formats, id: \.self) { f in
                            Text(f).tag(f)
                        }
                    }
                    .foregroundStyle(Theme.zinc100)
                } header: {
                    Text("Defaults")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                // Token budget quick-set
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Quick Set Budget")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.zinc200)
                        LazyVGrid(columns: [
                            GridItem(.flexible()), GridItem(.flexible()),
                            GridItem(.flexible()), GridItem(.flexible()),
                        ], spacing: 8) {
                            ForEach(budgetPresets, id: \.1) { preset in
                                Button {
                                    defaultTokenBudget = preset.1
                                } label: {
                                    Text(preset.0)
                                        .font(.caption.weight(.medium))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(defaultTokenBudget == preset.1 ? Theme.emerald : Theme.zinc800)
                                        .foregroundStyle(defaultTokenBudget == preset.1 ? Theme.zinc950 : Theme.zinc300)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Token Budget")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                // About
                Section {
                    row(label: "Version", value: "1.0.0")
                    row(label: "Build", value: "1")
                    row(label: "Platform", value: "iOS 17+")
                    row(label: "Engine", value: "chars/4 approx")

                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Image(systemName: "hammer.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.emerald)
                            Text("ContextKit")
                                .font(.headline)
                                .foregroundStyle(Theme.zinc100)
                            Text("PandyClaw - AI Agent Platform")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }
                        .padding(.vertical, 8)
                        Spacer()
                    }
                } header: {
                    Text("About")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
        }
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(Theme.zinc300)
            Spacer()
            Text(value)
                .foregroundStyle(Theme.zinc500)
        }
    }
}
