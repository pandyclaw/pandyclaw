import SwiftUI

struct SettingsView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss

    @AppStorage("pref_vegetarian") private var vegetarian = false
    @AppStorage("pref_vegan") private var vegan = false
    @AppStorage("pref_glutenFree") private var glutenFree = false
    @AppStorage("pref_dairyFree") private var dairyFree = false
    @AppStorage("pref_nutFree") private var nutFree = false

    private func syncDietaryToStore() {
        store.prefVegetarian = vegetarian
        store.prefVegan = vegan
        store.prefGlutenFree = glutenFree
        store.prefDairyFree = dairyFree
        store.prefNutFree = nutFree
    }
    @AppStorage("useImperialUnits") private var useImperialUnits = false

    @State private var showPaywall = false
    @State private var showResetRecipesAlert = false
    @State private var showResetMealsAlert = false
    @State private var showUsernameSheet = false
    @State private var showDeleteAccountSheet = false
    @State private var showFamilyProfiles = false
    @State private var showTimerSounds = false
    @State private var showReferral = false
    @State private var isExporting = false
    @State private var exportShareItem: ExportShareItem?
    private var supabase = SupabaseManager.shared

    private var tierLabel: String {
        switch subscriptions.currentTier {
        case .free: return "Free"
        case .plus: return "Plus"
        case .pro: return "Pro"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // Account
                // Referral — prominent placement above Account
                Section {
                    Button {
                        showReferral = true
                    } label: {
                        HStack(spacing: 12) {
                            Text("🎁")
                                .font(.system(size: 22))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Invite Friends, Earn Pro")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("100 referrals = Lifetime Pro free")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(hex: 0xFF6B35))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.3))
                        }
                    }
                    .listRowBackground(Color(hex: 0xFF6B35).opacity(0.1))
                }

                Section("Account") {
                    Button {
                        showUsernameSheet = true
                    } label: {
                        HStack {
                            Text("Username")
                                .foregroundStyle(.white)
                            Spacer()
                            Text(supabase.currentUser?.username ?? "Set a name")
                                .foregroundStyle(Color(hex: 0x888888))
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    HStack {
                        Text("Subscription")
                        Spacer()
                        Text(tierLabel)
                            .foregroundStyle(subscriptions.currentTier == .free ? Color(hex: 0x888888) : Color(hex: 0xFF6B35))
                            .fontWeight(.semibold)
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Text("Manage Subscription")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    // GDPR Art. 20 / CPRA § 1798.130 — right to data
                    // portability. Builds a JSON export of profile, posts,
                    // reactions, recipes, reports, and blocks, then hands
                    // off to the system share sheet so the user can save
                    // or email it.
                    Button {
                        Task { await exportData() }
                    } label: {
                        HStack {
                            if isExporting {
                                ProgressView()
                                    .tint(Color(hex: 0xFF6B35))
                                Text("Preparing your data…")
                                    .foregroundStyle(.white)
                            } else {
                                Label("Download My Data", systemImage: "square.and.arrow.down")
                                    .foregroundStyle(.white)
                            }
                            Spacer()
                            if !isExporting {
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: 0x444444))
                            }
                        }
                    }
                    .disabled(isExporting)
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    // Apple Guideline 5.1.1(v): in-app account deletion is
                    // mandatory for any app that supports account creation.
                    Button(role: .destructive) {
                        showDeleteAccountSheet = true
                    } label: {
                        HStack {
                            Label("Delete Account", systemImage: "trash")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // Preferences
                Section("Dietary Preferences") {
                    Toggle("Vegetarian", isOn: $vegetarian)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Vegan", isOn: $vegan)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Gluten-Free", isOn: $glutenFree)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Dairy-Free", isOn: $dairyFree)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Nut-Free", isOn: $nutFree)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                }

                Section("Measurement Units") {
                    Picker("Units", selection: $useImperialUnits) {
                        Text("Metric").tag(false)
                        Text("Imperial").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // Pro Features
                Section("Pro Features") {
                    if subscriptions.canShareFamily {
                        Button {
                            showFamilyProfiles = true
                        } label: {
                            HStack {
                                Label("Family Profiles", systemImage: "person.2")
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                        }
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    }

                    Button {
                        showTimerSounds = true
                    } label: {
                        HStack {
                            Label("Timer Sound", systemImage: "speaker.wave.2")
                                .foregroundStyle(.white)
                            Spacer()
                            Text(UserDefaults.standard.string(forKey: "cookMode_timerSound")?.capitalized ?? "Chime")
                                .font(.caption)
                                .foregroundStyle(.gray)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.3))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    if !subscriptions.canShareFamily {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                Label("Upgrade to Pro", systemImage: "sparkles")
                                    .foregroundStyle(Color(hex: 0xFF6B35))
                                Spacer()
                                Text("Family, Nutrition, Smart Plans")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                        }
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    }
                }

                // App
                Section("App") {
                    Link(destination: URL(string: "https://apps.apple.com/app/mealswipe")!) {
                        HStack {
                            Label("Rate on App Store", systemImage: "star")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Button {
                        shareApp()
                    } label: {
                        Label("Share MealSwipe", systemImage: "square.and.arrow.up")
                            .foregroundStyle(.white)
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Link(destination: URL(string: "https://mealswiped.com/privacy-policy.html")!) {
                        HStack {
                            Label("Privacy Policy", systemImage: "hand.raised")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Link(destination: URL(string: "https://mealswiped.com/terms-of-service.html")!) {
                        HStack {
                            Label("Terms of Service", systemImage: "doc.text")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Link(destination: URL(string: "https://mealswiped.com/community-guidelines.html")!) {
                        HStack {
                            Label("Community Guidelines", systemImage: "person.2")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Link(destination: URL(string: "https://mealswiped.com/dmca-policy.html")!) {
                        HStack {
                            Label("DMCA Copyright Policy", systemImage: "doc.badge.gearshape")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // Data
                Section("Data") {
                    Button(role: .destructive) {
                        showResetRecipesAlert = true
                    } label: {
                        Label("Reset Saved Recipes", systemImage: "heart.slash")
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Button(role: .destructive) {
                        showResetMealsAlert = true
                    } label: {
                        Label("Reset Meal Plans", systemImage: "calendar.badge.minus")
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }


                // Allergy disclaimer
                Section {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color(hex: 0xFFB347))
                            .font(.subheadline)
                            .padding(.top, 1)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Allergy & Dietary Notice")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                            Text("Dietary tags are provided for guidance only. Always review the full ingredient list before preparing any recipe. MealSwipe is not responsible for adverse reactions. Users are solely responsible for determining whether a recipe is suitable for their dietary needs, restrictions, or allergies.")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x888888))
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.vertical, 4)
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                                // About
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Text("MealSwipe v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x888888))
                            Text("Made with \u{2665} by MealSwipe")
                                .font(.caption2)
                                .foregroundStyle(Color(hex: 0x666666))
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(hex: 0x0F0F0F))
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .tint(Color(hex: 0xFF6B35))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onChange(of: vegetarian) { _, _ in syncDietaryToStore() }
            .onChange(of: vegan) { _, _ in syncDietaryToStore() }
            .onChange(of: glutenFree) { _, _ in syncDietaryToStore() }
            .onChange(of: dairyFree) { _, _ in syncDietaryToStore() }
            .onChange(of: nutFree) { _, _ in syncDietaryToStore() }
            .onAppear { syncDietaryToStore() }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environment(store)
                    .environment(subscriptions)
            }
            .sheet(isPresented: $showUsernameSheet) {
                UsernameEditSheet(initial: supabase.currentUser?.username ?? "")
                    .environment(store)
                    .environment(subscriptions)
            }
            .sheet(isPresented: $showDeleteAccountSheet) {
                DeleteAccountSheet()
                    .environment(store)
                    .environment(subscriptions)
            }
            .sheet(isPresented: $showReferral) {
                ReferralView()
                    .environment(store)
            }
            .sheet(isPresented: $showFamilyProfiles) {
                FamilyProfilesView()
                    .environment(store)
            }
            .sheet(isPresented: $showTimerSounds) {
                TimerSoundPicker()
            }
            .sheet(item: $exportShareItem) { item in
                ShareSheet(items: [item.url])
                    .environment(store)
                    .environment(subscriptions)
            }
            .alert("Reset Saved Recipes?", isPresented: $showResetRecipesAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetSavedRecipes()
                }
            } message: {
                Text("This will remove all recipes from your cookbook. This cannot be undone.")
            }
            .alert("Reset Meal Plans?", isPresented: $showResetMealsAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetMealPlans()
                }
            } message: {
                Text("This will clear your entire weekly meal plan. This cannot be undone.")
            }
        }
    }

    private func shareApp() {
        let url = URL(string: "https://apps.apple.com/app/mealswipe")!
        let activity = UIActivityViewController(activityItems: ["Check out MealSwipe - your personal chef, one swipe away!", url], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = windowScene.windows.first?.rootViewController {
            root.present(activity, animated: true)
        }
    }

    /// GDPR Art. 20 / CPRA § 1798.130 data-portability export.
    /// Asks SupabaseManager to assemble the user's data as JSON, writes
    /// it to a temp file with a dated filename, and presents the system
    /// share sheet so the user can save, email, or airdrop it.
    private func exportData() async {
        isExporting = true
        defer { isExporting = false }
        guard let data = await SupabaseManager.shared.exportMyData() else {
            // Fail silently — the user will see the spinner stop. If
            // we wanted a toast we'd add one, but this is a rare path
            // and the privacy policy still offers the email fallback.
            return
        }
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd"
        let filename = "mealswipe-export-\(df.string(from: Date())).json"
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try data.write(to: tmp, options: [.atomic])
            exportShareItem = ExportShareItem(url: tmp)
        } catch {
            return
        }
    }
}

/// Identifiable wrapper so the JSON file URL can drive a .sheet(item:)
/// on the export share sheet.
private struct ExportShareItem: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

struct UsernameEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionManager.self) private var subscriptions
    @State private var name: String
    @State private var saving = false
    @State private var errorMessage: String?
    @AppStorage("hasSetUsername") private var hasSetUsername = false

    init(initial: String) {
        _name = State(initialValue: initial)
    }

    private var trimmed: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isValid: Bool {
        let n = trimmed.count
        return n >= 2 && n <= 24
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                VStack(alignment: .leading, spacing: 16) {
                    Text("Pick a username")
                        .font(.title2)
                        .bold()
                        .foregroundStyle(.white)
                    Text("This is how other cooks will see you in the community.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))

                    TextField("", text: $name, prompt: Text("username").foregroundStyle(.white.opacity(0.3)))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .foregroundStyle(.white)
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: 0x141414))
                        )

                    Text("2–24 characters. Letters, numbers, periods, and underscores only. No links, slurs, or spam.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                        .fixedSize(horizontal: false, vertical: true)

                    if let errorMessage {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.red)
                                .font(.caption)
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.red.opacity(0.12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .strokeBorder(Color.red.opacity(0.35), lineWidth: 1)
                                )
                        )
                    }

                    Spacer()

                    Button {
                        Task { await save() }
                    } label: {
                        Text(saving ? "Saving…" : "Save")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(isValid ? Color(hex: 0xFF6B35) : Color(hex: 0x333333))
                            )
                    }
                    .disabled(!isValid || saving)
                }
                .padding(20)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func save() async {
        guard isValid else { return }
        saving = true
        errorMessage = nil
        do {
            try await SupabaseManager.shared.setUsername(trimmed)
            hasSetUsername = true
            // DEBUG-only: re-apply subscription dev override in case the
            // new username is a test account that should get Pro tier.
            subscriptions.applyDevOverrideIfNeeded()
            saving = false
            dismiss()
        } catch let usernameError as SupabaseManager.UsernameError {
            saving = false
            errorMessage = usernameError.errorDescription
        } catch {
            saving = false
            errorMessage = "Couldn't save your username. Please check your connection and try again."
        }
    }
}
