import SwiftUI

enum Theme {
    static let background    = Color(red: 9/255,   green: 9/255,   blue: 11/255)
    static let card          = Color(red: 24/255,  green: 24/255,  blue: 27/255)
    static let border        = Color(red: 39/255,  green: 39/255,  blue: 42/255)
    static let textPrimary   = Color(red: 250/255, green: 250/255, blue: 250/255)
    static let textSecondary = Color(red: 161/255, green: 161/255, blue: 170/255)
    static let accent        = Color(red: 16/255,  green: 185/255, blue: 129/255)
    static let error         = Color(red: 239/255, green: 68/255,  blue: 68/255)

    static let zinc50  = textPrimary
    static let zinc100 = Color(red: 0.96, green: 0.96, blue: 0.96)
    static let zinc200 = Color(red: 0.90, green: 0.90, blue: 0.91)
    static let zinc300 = Color(red: 0.83, green: 0.83, blue: 0.85)
    static let zinc400 = textSecondary
    static let zinc500 = Color(red: 0.44, green: 0.44, blue: 0.48)
    static let zinc600 = Color(red: 0.33, green: 0.33, blue: 0.37)
    static let zinc700 = Color(red: 0.25, green: 0.25, blue: 0.29)
    static let zinc800 = border
    static let zinc900 = card
    static let zinc950 = background

    static let emerald    = accent
    static let emerald400 = Color(red: 52/255,  green: 211/255, blue: 153/255)
    static let emerald500 = accent
    static let emerald600 = Color(red: 5/255,   green: 150/255, blue: 105/255)

    static let critical  = error
    static let high      = Color(red: 249/255, green: 115/255, blue: 22/255)
    static let medium    = Color(red: 234/255, green: 179/255, blue: 8/255)
    static let low       = Color(red: 59/255,  green: 130/255, blue: 246/255)

    static let cardBackground = card
    static let cardBorder     = border
    static let danger         = error

    static let cardPadding:         CGFloat = 16
    static let cardCornerRadius:    CGFloat = 16
    static let buttonCornerRadius:  CGFloat = 12
    static let sectionCornerRadius: CGFloat = 16

    static func directionColor(_ direction: SignalDirection) -> Color {
        switch direction {
        case .bullish: emerald
        case .bearish: error
        case .neutral: zinc400
        }
    }

    static func actionColor(_ action: StockAction) -> Color {
        switch action {
        case .buy:  emerald
        case .sell: error
        case .hold: medium
        }
    }

    static func trendColor(_ trend: OddsTrend) -> Color {
        switch trend {
        case .up:   emerald
        case .down: error
        case .flat: zinc400
        }
    }

    static func impactColor(_ impact: CatalystImpact) -> Color {
        switch impact {
        case .high:   error
        case .medium: medium
        case .low:    low
        }
    }

    static func scoreColor(_ score: Int) -> Color {
        if score >= 80 { return emerald }
        if score >= 60 { return low }
        if score >= 40 { return medium }
        if score >= 20 { return high }
        return error
    }

    static func strengthColor(_ strength: Int) -> Color {
        scoreColor(strength)
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(Theme.cardPadding)
            .background(Theme.card)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .stroke(Theme.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }
}

struct PrimaryButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Theme.accent)
            .clipShape(RoundedRectangle(cornerRadius: Theme.buttonCornerRadius))
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
    func primaryButtonStyle() -> some View { modifier(PrimaryButtonStyle()) }
}
