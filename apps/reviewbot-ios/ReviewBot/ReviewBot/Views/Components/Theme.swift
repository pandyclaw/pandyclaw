import SwiftUI

enum Theme {
    // Zinc palette
    static let zinc50  = Color(red: 0.98, green: 0.98, blue: 0.98)
    static let zinc100 = Color(red: 0.96, green: 0.96, blue: 0.96)
    static let zinc200 = Color(red: 0.90, green: 0.90, blue: 0.91)
    static let zinc300 = Color(red: 0.83, green: 0.83, blue: 0.85)
    static let zinc400 = Color(red: 0.63, green: 0.63, blue: 0.67)
    static let zinc500 = Color(red: 0.44, green: 0.44, blue: 0.48)
    static let zinc600 = Color(red: 0.33, green: 0.33, blue: 0.37)
    static let zinc700 = Color(red: 0.25, green: 0.25, blue: 0.29)
    static let zinc800 = Color(red: 0.15, green: 0.15, blue: 0.17)
    static let zinc900 = Color(red: 0.09, green: 0.09, blue: 0.11)
    static let zinc950 = Color(red: 0.05, green: 0.05, blue: 0.07)

    // Emerald palette
    static let emerald    = Color(red: 0.06, green: 0.73, blue: 0.51)
    static let emerald400 = Color(red: 0.20, green: 0.83, blue: 0.60)
    static let emerald500 = Color(red: 0.06, green: 0.73, blue: 0.51)
    static let emerald600 = Color(red: 0.02, green: 0.59, blue: 0.42)

    // Backgrounds
    static let background = zinc950
    static let cardBackground = zinc900.opacity(0.5)
    static let cardBorder = zinc800

    // Layout
    static let cardPadding: CGFloat = 16
    static let cardCornerRadius: CGFloat = 12
    static let buttonCornerRadius: CGFloat = 12

    // Semantic
    static let error   = Color(red: 0.94, green: 0.27, blue: 0.27)  // #ef4444
    static let warning = Color(red: 0.96, green: 0.62, blue: 0.04)  // #f59e0b

    // Text
    static let textPrimary = zinc50
    static let textSecondary = zinc400

    // Accent
    static let accent = emerald500

    // Section
    static let sectionCornerRadius: CGFloat = 16
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(Theme.cardPadding)
            .background(Theme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

struct PrimaryButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Theme.emerald500)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

extension View {
    func primaryButtonStyle() -> some View {
        modifier(PrimaryButtonStyle())
    }
}
