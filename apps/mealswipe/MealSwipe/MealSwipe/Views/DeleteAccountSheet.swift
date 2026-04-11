import SwiftUI

/// Account deletion confirmation sheet. Apple Guideline 5.1.1(v) compliance.
///
/// Modeled on Instagram's multi-step deletion confirmation pattern: clear
/// warning screen with enumeration of what will be deleted, a typed-text
/// guard ("type DELETE to confirm") in lieu of a password re-entry (since
/// MealSwipe uses anonymous auth and has no password), and a final
/// destructive button. On success, local state is cleared and the app
/// returns to the onboarding flow.
///
/// Calls `SupabaseManager.deleteAccount()` which invokes the
/// `delete_current_user` RPC. The RPC deletes storage photos, the profile
/// (cascading to posts and reactions), and the auth user in a single
/// transaction. On success the user is permanently gone — there is no
/// grace period or recovery.
struct DeleteAccountSheet: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasSetUsername") private var hasSetUsername = false
    @AppStorage("hasAcknowledgedSafety") private var hasAcknowledgedSafety = false

    @State private var step: Step = .warning
    @State private var typedConfirmation: String = ""
    @State private var isDeleting: Bool = false
    @State private var errorMessage: String?

    enum Step { case warning, confirm }

    private var confirmationValid: Bool {
        typedConfirmation.trimmingCharacters(in: .whitespaces).uppercased() == "DELETE"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                switch step {
                case .warning:  warningView
                case .confirm:  confirmView
                }
            }
            .navigationTitle("Delete Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        Haptics.light()
                        dismiss()
                    }
                    .foregroundStyle(Color(hex: 0xFF6B35))
                    .disabled(isDeleting)
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled(isDeleting)
    }

    // MARK: - Step 1: Warning

    private var warningView: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 16)

                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.15))
                        .frame(width: 76, height: 76)
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(.red)
                }

                VStack(spacing: 8) {
                    Text("Delete your account?")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text("This action cannot be undone.")
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.6))
                }

                VStack(alignment: .leading, spacing: 14) {
                    Text("What will be deleted")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(Color(hex: 0x888888))

                    deletionRow(icon: "person.crop.circle", text: "Your profile and username")
                    deletionRow(icon: "photo.on.rectangle", text: "All community posts and photos you uploaded")
                    deletionRow(icon: "heart", text: "All reactions you've given and received")
                    deletionRow(icon: "book.closed", text: "Your saved recipes (Cookbook)")
                    deletionRow(icon: "calendar", text: "Your meal plans")
                    deletionRow(icon: "cart", text: "Your grocery list")
                    deletionRow(icon: "slider.horizontal.3", text: "All of your settings and preferences")
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(hex: 0x1A1A1A))
                )
                .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Subscriptions managed by Apple are not affected. To cancel MealSwipe Plus, go to Settings → [your name] → Subscriptions.", systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(Color(hex: 0x888888))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 16)

                Button {
                    Haptics.medium()
                    withAnimation { step = .confirm }
                } label: {
                    Text("Continue")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.red)
                        )
                }
                .padding(.horizontal, 20)

                Button {
                    Haptics.light()
                    dismiss()
                } label: {
                    Text("Cancel")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color(hex: 0xAAAAAA))
                }
                .padding(.bottom, 8)
            }
        }
        .scrollIndicators(.hidden)
    }

    private func deletionRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.red)
                .frame(width: 22)
            Text(text)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
            Spacer(minLength: 0)
        }
    }

    // MARK: - Step 2: Typed confirmation

    private var confirmView: some View {
        VStack(spacing: 20) {
            Spacer().frame(height: 20)

            Text("Type DELETE to confirm")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)

            Text("This is your last chance to cancel. There is no grace period — account deletion is immediate and permanent.")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 28)

            TextField("", text: $typedConfirmation, prompt: Text("DELETE").foregroundColor(Color(hex: 0x555555)))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled(true)
                .font(.system(size: 20, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: 0x1A1A1A))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(confirmationValid ? Color.red : Color.white.opacity(0.1), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 40)
                .disabled(isDeleting)

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 20)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button {
                Task { await performDeletion() }
            } label: {
                HStack {
                    if isDeleting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "trash.fill")
                    }
                    Text(isDeleting ? "Deleting..." : "Delete My Account")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(confirmationValid ? Color.red : Color(hex: 0x333333))
                )
            }
            .disabled(!confirmationValid || isDeleting)
            .padding(.horizontal, 20)

            Button {
                Haptics.light()
                withAnimation {
                    typedConfirmation = ""
                    errorMessage = nil
                    step = .warning
                }
            } label: {
                Text("Go back")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(hex: 0xAAAAAA))
            }
            .disabled(isDeleting)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Deletion action

    private func performDeletion() async {
        guard confirmationValid, !isDeleting else { return }
        Haptics.medium()
        isDeleting = true
        errorMessage = nil

        do {
            try await SupabaseManager.shared.deleteAccount()
        } catch {
            isDeleting = false
            errorMessage = "Couldn't delete account: \(error.localizedDescription). Please try again or email privacy@mealswiped.com."
            return
        }

        // Clear all local state so the next launch returns to first-run
        // onboarding and a fresh anonymous Supabase session on next bootstrap.
        clearAllLocalState()

        // Dismiss sheet and return the app to the onboarding flow. Setting
        // hasCompletedOnboarding = false unmounts ContentView and its
        // parent fullScreenCover chain.
        await MainActor.run {
            hasCompletedOnboarding = false
            hasSetUsername = false
            hasAcknowledgedSafety = false
            dismiss()
        }
    }

    /// Clears every @AppStorage key the app uses, leaving UserDefaults in
    /// its first-launch state. Keeps the Apple receipt / StoreKit state
    /// because subscription billing is managed by Apple, not by us.
    private func clearAllLocalState() {
        let defaults = UserDefaults.standard
        let keysToClear = [
            // Bootstrap + onboarding flags
            "hasCompletedOnboarding", "hasSetUsername", "hasAcknowledgedSafety",
            // Dietary preferences
            "pref_vegetarian", "pref_vegan", "pref_glutenFree", "pref_dairyFree", "pref_nutFree",
            "dietaryPreferences", "useImperialUnits",
            // Cookbook / meals / grocery — stored as JSON blobs by RecipeStore
            "savedRecipeIDs", "mealPlansByDate", "groceryList", "cookHistory", "swipeCount",
            // Legacy keys (may exist from older versions)
            "savedRecipes", "mealPlan", "pantryInventory",
            // Preference engine
            "preferenceEngineState",
            // Local interactions on bundled seed community content
            // (reactions, comment likes, reposts, shares, replies)
            "seedInteractions",
            // Report/block state
            "locallyHiddenPostIDs",
            // Pantry (canonical + custom)
            "pantryCanonicals", "pantryCustoms",
            // Wrong photo reports
            "reportedWrongPhotos",
        ]
        for key in keysToClear {
            defaults.removeObject(forKey: key)
        }
        // Also clear the recipe cache file
        let cacheURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("recipes.plist")
        try? FileManager.default.removeItem(at: cacheURL)
    }
}
