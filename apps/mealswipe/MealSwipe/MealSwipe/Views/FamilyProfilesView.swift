import SwiftUI

/// Pro feature: manage multiple taste profiles for household members.
/// Each profile has its own dietary prefs, taste scores, and saved recipes.
/// Stored locally in UserDefaults — no server sync for v1.
struct FamilyProfilesView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @AppStorage("familyProfiles") private var profilesData: Data = Data()
    @AppStorage("activeProfileID") private var activeProfileID: String = "default"
    @State private var showAddProfile = false
    @State private var newProfileName = ""
    @State private var profiles: [FamilyProfile] = []

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Switch between profiles to get personalized recommendations for each household member.")
                            .font(.system(size: 13))
                            .foregroundStyle(.gray)
                            .padding(.horizontal, 16)

                        ForEach(profiles) { profile in
                            profileRow(profile)
                        }

                        Button {
                            showAddProfile = true
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(Color(hex: 0xFF6B35))
                                Text("Add Profile")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                Spacer()
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x141414)))
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 16)

                        Color.clear.frame(height: 40)
                    }
                    .padding(.top, 12)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Family Profiles")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("New Profile", isPresented: $showAddProfile) {
                TextField("Name", text: $newProfileName)
                Button("Cancel", role: .cancel) { newProfileName = "" }
                Button("Add") {
                    guard !newProfileName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    let profile = FamilyProfile(
                        id: UUID().uuidString,
                        name: newProfileName.trimmingCharacters(in: .whitespaces),
                        emoji: ["👨‍🍳", "👩‍🍳", "🧑‍🍳", "👶", "🧒", "👦", "👧"].randomElement() ?? "🧑‍🍳"
                    )
                    profiles.append(profile)
                    saveProfiles()
                    newProfileName = ""
                }
            }
            .onAppear { loadProfiles() }
        }
        .preferredColorScheme(.dark)
    }

    private func profileRow(_ profile: FamilyProfile) -> some View {
        let isActive = activeProfileID == profile.id

        return Button {
            activeProfileID = profile.id
            // Load this profile's dietary prefs into the store
            let defaults = UserDefaults.standard
            store.prefVegetarian = defaults.bool(forKey: "\(profile.id)_pref_vegetarian")
            store.prefVegan = defaults.bool(forKey: "\(profile.id)_pref_vegan")
            store.prefGlutenFree = defaults.bool(forKey: "\(profile.id)_pref_glutenFree")
            store.prefDairyFree = defaults.bool(forKey: "\(profile.id)_pref_dairyFree")
            store.prefNutFree = defaults.bool(forKey: "\(profile.id)_pref_nutFree")
        } label: {
            HStack(spacing: 14) {
                Text(profile.emoji)
                    .font(.system(size: 28))
                    .frame(width: 48, height: 48)
                    .background(Circle().fill(Color(hex: 0x2A2A2A)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(profile.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                    if isActive {
                        Text("Active")
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                }

                Spacer()

                if isActive {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }

                if profile.id != "default" {
                    Button {
                        profiles.removeAll { $0.id == profile.id }
                        if activeProfileID == profile.id {
                            activeProfileID = "default"
                        }
                        saveProfiles()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                            .foregroundStyle(.red.opacity(0.7))
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isActive ? Color(hex: 0xFF6B35).opacity(0.1) : Color(hex: 0x141414))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(isActive ? Color(hex: 0xFF6B35) : .clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    private func loadProfiles() {
        if let decoded = try? JSONDecoder().decode([FamilyProfile].self, from: profilesData) {
            profiles = decoded
        }
        // Always ensure default profile exists
        if !profiles.contains(where: { $0.id == "default" }) {
            let defaultProfile = FamilyProfile(id: "default", name: "Me", emoji: "👨‍🍳")
            profiles.insert(defaultProfile, at: 0)
            saveProfiles()
        }
    }

    private func saveProfiles() {
        if let data = try? JSONEncoder().encode(profiles) {
            profilesData = data
        }
    }
}

struct FamilyProfile: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let emoji: String
}
