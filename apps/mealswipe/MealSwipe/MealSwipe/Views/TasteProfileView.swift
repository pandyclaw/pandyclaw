import SwiftUI

/// Full taste profile sheet showing the user's eating preferences
/// derived from swipe history, saves, and meal plans.
struct TasteProfileView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss

    private var engine: PreferenceEngine { store.preferenceEngine }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if !subscriptions.canAccessTasteProfile {
                            proUpsell
                        } else if engine.hasEnoughData {
                            adventurenessCard
                            cuisineChart
                            moodBreakdown
                            statsGrid
                        } else {
                            coldStartMessage
                        }
                        Color.clear.frame(height: 40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Your Taste Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Pro upsell

    private var proUpsell: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(Color(hex: 0xFFB347))
            Text("Taste Profile")
                .font(.title3).bold().foregroundStyle(.white)
            Text("See your top cuisines, mood preferences, adventurousness score, and cooking stats. Upgrade to Pro to unlock your food personality.")
                .font(.subheadline)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
            Button {
                dismiss()
            } label: {
                Text("Upgrade to Pro")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(hex: 0xFF6B35))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 20)
    }

    // MARK: - Cold start

    private var coldStartMessage: some View {
        VStack(spacing: 16) {
            Image(systemName: "wand.and.stars")
                .font(.system(size: 48))
                .foregroundStyle(Color(hex: 0xFF6B35))
            Text("Keep swiping!")
                .font(.title3).bold().foregroundStyle(.white)
            Text("Your taste profile builds as you save and swipe recipes. After about 10 interactions, we'll show your food personality here.")
                .font(.subheadline)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
            Text("\(engine.meaningfulInteractions)/10 interactions")
                .font(.caption).foregroundStyle(Color(hex: 0xFF6B35))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - Adventureness Score

    private var adventurenessCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Adventurousness")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.gray)
                    Text("\(engine.adventurenessScore)/10")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(.white)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color(hex: 0x2A2A2A), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: Double(engine.adventurenessScore) / 10.0)
                        .stroke(Color(hex: 0xFF6B35), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(adventurenessEmoji)
                        .font(.system(size: 28))
                }
                .frame(width: 70, height: 70)
            }
            Text(adventurenessLabel)
                .font(.system(size: 13))
                .foregroundStyle(.gray)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private var adventurenessEmoji: String {
        switch engine.adventurenessScore {
        case 1...3: return "🏠"
        case 4...6: return "🗺️"
        case 7...8: return "✈️"
        default:    return "🌍"
        }
    }

    private var adventurenessLabel: String {
        switch engine.adventurenessScore {
        case 1...3: return "Comfort zone explorer — you know what you like"
        case 4...6: return "Curious eater — you mix favorites with new discoveries"
        case 7...8: return "Globe trotter — you love trying cuisines from around the world"
        default:    return "Fearless foodie — no cuisine is off your radar"
        }
    }

    // MARK: - Cuisine Chart

    private var cuisineChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Cuisines")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)

            if engine.topCuisines.isEmpty {
                Text("Not enough data yet")
                    .font(.caption).foregroundStyle(.gray)
            } else {
                let maxScore = engine.topCuisines.first?.score ?? 1.0
                ForEach(engine.topCuisines, id: \.cuisine) { item in
                    HStack(spacing: 12) {
                        Text(cuisineFlag(item.cuisine))
                            .font(.system(size: 20))
                            .frame(width: 28)
                        Text(item.cuisine)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 100, alignment: .leading)
                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(hex: 0xFF6B35))
                                .frame(width: geo.size.width * (item.score / maxScore))
                        }
                        .frame(height: 8)
                        Text("\(Int(item.score * 100))%")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                            .frame(width: 40, alignment: .trailing)
                    }
                    .frame(height: 28)
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func cuisineFlag(_ cuisine: String) -> String {
        let flags: [String: String] = [
            "Italian": "🇮🇹", "Mexican": "🇲🇽", "Japanese": "🇯🇵",
            "Indian": "🇮🇳", "Thai": "🇹🇭", "Chinese": "🇨🇳",
            "Korean": "🇰🇷", "French": "🇫🇷", "American": "🇺🇸",
            "Mediterranean": "🏺", "Vietnamese": "🇻🇳",
            "Middle Eastern": "🌙", "Greek": "🇬🇷", "Spanish": "🇪🇸",
            "Turkish": "🇹🇷", "British": "🇬🇧", "German": "🇩🇪",
            "Caribbean": "🌴", "Brazilian": "🇧🇷", "Moroccan": "🇲🇦",
            "Ethiopian": "🇪🇹", "Indonesian": "🇮🇩", "Peruvian": "🇵🇪",
        ]
        return flags[cuisine] ?? "🍽️"
    }

    // MARK: - Mood Breakdown

    private var moodBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Preferences")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)

            HStack(spacing: 8) {
                ForEach(engine.moodBreakdown, id: \.mood) { item in
                    VStack(spacing: 6) {
                        Text(moodEmoji(item.mood))
                            .font(.system(size: 24))
                        Text("\(item.pct)%")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                        Text(item.mood)
                            .font(.system(size: 10))
                            .foregroundStyle(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0x1A1A1A)))
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func moodEmoji(_ mood: String) -> String {
        switch mood {
        case "Healthy": return "🥗"
        case "Adventurous": return "🌍"
        case "Comforting": return "🍜"
        case "Quick": return "⚡"
        default: return "🍽️"
        }
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Stats")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                statCard(icon: "hand.thumbsup.fill", value: "\(engine.meaningfulInteractions)", label: "Interactions")
                statCard(icon: "bookmark.fill", value: "\(store.savedCount)", label: "Saved")
                statCard(icon: "clock.fill", value: "\(engine.avgPrepTime) min", label: "Avg Cook Time")
                statCard(icon: "star.fill", value: String(format: "%.1f", engine.avgDifficulty), label: "Avg Difficulty")
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func statCard(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(Color(hex: 0xFF6B35))
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0x1A1A1A)))
    }
}

// MARK: - Compact Taste Card (for Home feed)

struct TasteProfileCard: View {
    @Environment(RecipeStore.self) private var store

    private var engine: PreferenceEngine { store.preferenceEngine }
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color(hex: 0xFF6B35).opacity(0.15))
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 22))
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Your Taste Profile")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                    if engine.hasEnoughData {
                        Text(engine.summaryLine)
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                            .lineLimit(1)
                    } else {
                        Text("\(engine.meaningfulInteractions)/10 swipes to unlock")
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x1A1A1A)))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }
}
