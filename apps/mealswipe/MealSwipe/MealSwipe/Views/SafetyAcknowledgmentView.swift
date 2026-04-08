import SwiftUI
import SafariServices

/// First-launch cooking-safety acknowledgment screen. Shown once, persisted
/// via `@AppStorage("hasAcknowledgedSafety")`. Modeled on the patterns used
/// by Apple Fitness+, Strava, Nike Training Club, and Calm: full-screen
/// (not a dismissible sheet), icon + title + bulleted risk summary,
/// "by tapping X you agree to Y" incorporation language, single primary
/// CTA, and no close button — users must explicitly accept.
///
/// This screen is the single strongest piece of evidence in a cooking
/// injury lawsuit: it proves the user actively acknowledged the risks
/// before using the app. Without it, plaintiffs can argue the disclaimer
/// language buried in the 700-line ToS was not "reasonably conspicuous".
struct SafetyAcknowledgmentView: View {
    var onAccept: () -> Void

    @State private var showingLegal: LegalDoc?

    enum LegalDoc: Identifiable {
        case terms, privacy, community
        var id: Int { hashValue }
        var url: URL {
            switch self {
            case .terms:     return URL(string: "https://mealswiped.com/terms-of-service.html")!
            case .privacy:   return URL(string: "https://mealswiped.com/privacy-policy.html")!
            case .community: return URL(string: "https://mealswiped.com/community-guidelines.html")!
            }
        }
    }

    var body: some View {
        ZStack {
            Color(hex: 0x0A0A0A).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 24)

                    // Icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xFF6B35), Color(hex: 0xFFB347)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 84, height: 84)
                        Image(systemName: "flame.fill")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(.white)
                    }

                    VStack(spacing: 10) {
                        Text("Before you cook")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(.white)
                        Text("A few important things to know")
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.6))
                    }

                    // Risk bullets — extracted from the Cooking Safety
                    // Disclaimer in Terms of Service Section 18. If the ToS
                    // changes, update this copy to match.
                    VStack(alignment: .leading, spacing: 16) {
                        riskBullet(
                            icon: "flame.fill",
                            title: "Cooking involves real risks",
                            body: "Burns, cuts, fire, and food-borne illness are possible whenever you cook. You are responsible for your own kitchen safety."
                        )
                        riskBullet(
                            icon: "thermometer.sun.fill",
                            title: "Temperatures matter",
                            body: "Use a food thermometer to verify meat, poultry, seafood, and eggs reach USDA-safe internal temperatures. Cook times are estimates."
                        )
                        riskBullet(
                            icon: "leaf.fill",
                            title: "Check every ingredient",
                            body: "You are responsible for reviewing ingredient lists against your own allergies, sensitivities, and dietary needs. Lists may be incomplete."
                        )
                        riskBullet(
                            icon: "person.2.fill",
                            title: "Community recipes are not tested",
                            body: "Recipes posted by other users are not reviewed or verified by MealSwipe. Use your judgment."
                        )
                        riskBullet(
                            icon: "stethoscope",
                            title: "Not medical advice",
                            body: "MealSwipe is not a substitute for medical, nutritional, or food-safety advice. Consult a professional if you have specific health needs."
                        )
                    }
                    .padding(.horizontal, 20)

                    // Legal incorporation language + doc links
                    VStack(spacing: 14) {
                        Text("By tapping \"I Understand\" below, you agree that you have read and accept our:")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)

                        HStack(spacing: 8) {
                            legalLink("Terms of Service", doc: .terms)
                            Text("·").foregroundStyle(.white.opacity(0.3))
                            legalLink("Privacy Policy", doc: .privacy)
                            Text("·").foregroundStyle(.white.opacity(0.3))
                            legalLink("Guidelines", doc: .community)
                        }
                    }
                    .padding(.top, 6)

                    // Primary accept button
                    Button {
                        Haptics.medium()
                        onAccept()
                    } label: {
                        Text("I Understand")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(hex: 0xFF6B35))
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                    Text("You must accept to continue using MealSwipe.")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.4))

                    Spacer(minLength: 32)
                }
            }
            .scrollIndicators(.hidden)
        }
        .sheet(item: $showingLegal) { doc in
            SafariView(url: doc.url)
                .ignoresSafeArea()
        }
    }

    private func riskBullet(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Color(hex: 0xFF6B35))
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color(hex: 0x1A1A1A)))
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(body)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    private func legalLink(_ label: String, doc: LegalDoc) -> some View {
        Button {
            showingLegal = doc
        } label: {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(hex: 0xFF6B35))
        }
    }
}

/// Minimal SFSafariViewController wrapper so in-app legal document links
/// open inside the app without leaving it. Used by the acknowledgment
/// screen above and can be reused from Settings.
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
