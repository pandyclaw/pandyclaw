import SwiftUI

struct PlatformBadge: View {
    let platform: Platform
    var compact: Bool = false

    private var badgeColor: Color {
        switch platform {
        case .google: return .blue
        case .yelp: return .red
        case .tripAdvisor: return .green
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: platform.icon)
                .font(.system(size: compact ? 10 : 12))
            if !compact {
                Text(platform.rawValue)
                    .font(.caption2)
                    .fontWeight(.medium)
            }
        }
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, 3)
        .background(badgeColor.opacity(0.15))
        .foregroundStyle(badgeColor)
        .clipShape(Capsule())
    }
}

#Preview {
    VStack(spacing: 8) {
        ForEach(Platform.allCases) { platform in
            HStack {
                PlatformBadge(platform: platform)
                PlatformBadge(platform: platform, compact: true)
            }
        }
    }
    .padding()
    .preferredColorScheme(.dark)
}
