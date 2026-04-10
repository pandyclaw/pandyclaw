import SwiftUI

/// Content report sheet for community posts (Apple Guideline 1.2).
///
/// Modeled on the standard two-step pattern used by Instagram, Pinterest,
/// Reddit, and Discord: category picker on the first screen, optional
/// details field + submit on the second. Categories are the same 10
/// categories documented in community-guidelines.html so the in-app
/// UI and the legal doc match exactly.
///
/// On submit the report is written to the `reports` table via
/// SupabaseManager.reportPost(). The post is then locally hidden from
/// the user's own feed via the hiddenPostIDs @AppStorage JSON blob so
/// they don't have to see the same content again while admins review.
struct ReportPostSheet: View {
    let postID: String
    /// Called after a successful report submission. Parent should hide
    /// the post from the current feed view.
    let onReported: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: ReportCategory?
    @State private var details: String = ""
    @State private var isSubmitting: Bool = false
    @State private var errorMessage: String?
    @State private var submitted: Bool = false

    enum ReportCategory: String, CaseIterable, Identifiable {
        case harassment        = "harassment"
        case unsafeRecipe      = "unsafe_recipe"
        case allergenMissing   = "allergen_missing"
        case spam              = "spam"
        case sexualContent     = "sexual_content"
        case impersonation     = "impersonation"
        case privacyViolation  = "privacy_violation"
        case copyright         = "copyright"
        case misinformation    = "misinformation"
        case other             = "other"

        var id: String { rawValue }

        var title: String {
            switch self {
            case .harassment:       return "Harassment, bullying, or hate speech"
            case .unsafeRecipe:     return "Unsafe recipe or food safety concern"
            case .allergenMissing:  return "Missing or incorrect allergen info"
            case .spam:             return "Spam or scam"
            case .sexualContent:    return "Sexual content, nudity, or content involving minors"
            case .impersonation:    return "Impersonation"
            case .privacyViolation: return "Privacy violation"
            case .copyright:        return "Copyright infringement"
            case .misinformation:   return "Medical or health misinformation"
            case .other:            return "Something else"
            }
        }

        var systemImage: String {
            switch self {
            case .harassment:       return "exclamationmark.bubble"
            case .unsafeRecipe:     return "flame"
            case .allergenMissing:  return "leaf"
            case .spam:             return "envelope.badge"
            case .sexualContent:    return "eye.slash"
            case .impersonation:    return "person.fill.questionmark"
            case .privacyViolation: return "lock.shield"
            case .copyright:        return "doc.badge.gearshape"
            case .misinformation:   return "stethoscope"
            case .other:            return "ellipsis.circle"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                if submitted {
                    successView
                } else if let cat = selectedCategory {
                    detailView(category: cat)
                } else {
                    categoryPickerView
                }
            }
            .navigationTitle(submitted ? "Thank you" : "Report post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(submitted ? "Done" : "Cancel") {
                        Haptics.light()
                        dismiss()
                    }
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Step 1: category picker

    private var categoryPickerView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Why are you reporting this post?")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Your report is confidential. We review every report within 24 hours.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.bottom, 8)

                ForEach(ReportCategory.allCases) { cat in
                    Button {
                        Haptics.light()
                        withAnimation { selectedCategory = cat }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: cat.systemImage)
                                .font(.system(size: 15))
                                .foregroundStyle(Color(hex: 0xFF6B35))
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(Color(hex: 0x1A1A1A)))
                            Text(cat.title)
                                .font(.system(size: 15))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: 0x141414))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Step 2: details + submit

    private func detailView(category: ReportCategory) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Reporting as")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(0.5)
                    .foregroundStyle(Color(hex: 0x888888))
                HStack(spacing: 12) {
                    Image(systemName: category.systemImage)
                        .foregroundStyle(Color(hex: 0xFF6B35))
                    Text(category.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button("Change") {
                        Haptics.light()
                        withAnimation { selectedCategory = nil }
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: 0x141414))
                )
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Additional details (optional)")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(0.5)
                    .foregroundStyle(Color(hex: 0x888888))

                TextEditor(text: $details)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(.white)
                    .frame(minHeight: 120)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: 0x141414))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                            )
                    )
                    .overlay(alignment: .topLeading) {
                        if details.isEmpty {
                            Text("Tell us more, if it helps")
                                .font(.system(size: 14))
                                .foregroundStyle(Color(hex: 0x555555))
                                .padding(.top, 18)
                                .padding(.leading, 16)
                                .allowsHitTesting(false)
                        }
                    }
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Spacer()

            Button {
                Task { await submit(category: category) }
            } label: {
                HStack {
                    if isSubmitting {
                        ProgressView().tint(.white)
                    }
                    Text(isSubmitting ? "Submitting..." : "Submit report")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(hex: 0xFF6B35))
                )
            }
            .disabled(isSubmitting)
        }
        .padding(20)
    }

    // MARK: - Step 3: success

    private var successView: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 84, height: 84)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.green)
            }
            Text("Thanks for letting us know")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
            Text("We'll review your report within 24 hours. In the meantime, this post has been hidden from your feed.")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)
            Spacer()
            Button {
                Haptics.medium()
                dismiss()
            } label: {
                Text("Done")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(hex: 0xFF6B35))
                    )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Submission

    private func submit(category: ReportCategory) async {
        guard !isSubmitting else { return }
        isSubmitting = true
        errorMessage = nil
        Haptics.medium()

        do {
            try await SupabaseManager.shared.reportPost(
                postID: postID,
                category: category.rawValue,
                details: details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : details
            )
        } catch {
            isSubmitting = false
            errorMessage = "Couldn't submit report: \(error.localizedDescription). Try again?"
            return
        }

        // Local hidden-posts set — remember that the user reported this
        // post so we can hide it from their feed immediately without
        // waiting for admin moderation.
        LocalModeration.hidePost(id: postID)

        await MainActor.run {
            isSubmitting = false
            submitted = true
            onReported()
        }
    }
}

// MARK: - LocalModeration store

/// Tiny helper for tracking post IDs the current user has reported or
/// that otherwise shouldn't appear in their feed. Stored as a JSON array
/// in @AppStorage so the hidden state survives app restarts without a
/// server round trip.
enum LocalModeration {
    private static let hiddenKey = "locallyHiddenPostIDs"

    static var hiddenPostIDs: Set<String> {
        let defaults = UserDefaults.standard
        guard let data = defaults.data(forKey: hiddenKey),
              let arr = try? JSONDecoder().decode([String].self, from: data)
        else { return [] }
        return Set(arr)
    }

    static func hidePost(id: String) {
        var set = hiddenPostIDs
        set.insert(id)
        let arr = Array(set)
        if let data = try? JSONEncoder().encode(arr) {
            UserDefaults.standard.set(data, forKey: hiddenKey)
        }
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: hiddenKey)
    }
}
