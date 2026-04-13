import SwiftUI

/// Referral system — users share a code, earn rewards toward lifetime Pro.
struct ReferralView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @AppStorage("myReferralCode") private var myCode: String = ""
    @State private var referralCount = 0
    @State private var currentTier = "Newcomer"
    @State private var currentReward = "None yet"
    @State private var nextTierAt = 1
    @State private var loaded = false
    @State private var showShareSheet = false
    @State private var showCelebration = false

    private var shareText: String {
        "I've been using MealSwipe to discover amazing recipes — 10K+ dishes with smart meal planning! Join me: https://mealswipe.app/r/?ref=\(myCode)"
    }

    private var shareURL: URL {
        URL(string: "https://mealswipe.app/r/?ref=\(myCode)")!
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("🎁")
                                .font(.system(size: 48))
                            Text("Invite Friends, Earn Pro")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Share MealSwipe with friends. When they join and cook, you both win.")
                                .font(.system(size: 14))
                                .foregroundStyle(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)

                        // Referral code card
                        VStack(spacing: 12) {
                            Text("Your code")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.gray)
                            Text(myCode.isEmpty ? "Loading..." : myCode)
                                .font(.system(size: 28, weight: .bold, design: .monospaced))
                                .foregroundStyle(Color(hex: 0xFF6B35))
                                .onTapGesture {
                                    UIPasteboard.general.string = myCode
                                    Haptics.medium()
                                }
                            Text("Tap to copy")
                                .font(.system(size: 11))
                                .foregroundStyle(.gray)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
                        .padding(.horizontal, 16)

                        // Share button
                        Button {
                            showShareSheet = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share with Friends")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color(hex: 0xFF6B35))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(.horizontal, 16)

                        // Progress
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(currentTier)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text(currentReward)
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color(hex: 0xFF6B35))
                                }
                                Spacer()
                                Text("\(referralCount)")
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundStyle(.white)
                                Text("referrals")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.gray)
                            }

                            if let next = nextTierAt as Int?, next > 0 {
                                let progress = min(Double(referralCount) / Double(next), 1.0)
                                VStack(alignment: .leading, spacing: 4) {
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(Color(hex: 0x2A2A2A))
                                            RoundedRectangle(cornerRadius: 4)
                                                .fill(Color(hex: 0xFF6B35))
                                                .frame(width: geo.size.width * progress)
                                        }
                                    }
                                    .frame(height: 8)
                                    Text("\(next - referralCount) more to next reward")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.gray)
                                }
                            }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
                        .padding(.horizontal, 16)

                        // Tier list
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Rewards")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)

                            tierRow("🤝", "First Share", "1 referral", "You + friend get 2 weeks Plus", referralCount >= 1)
                            tierRow("🍳", "Home Cook", "5 referrals", "1 month Plus", referralCount >= 5)
                            tierRow("⭐", "Head Chef", "10 referrals", "1 month Pro", referralCount >= 10)
                            tierRow("🏆", "Executive Chef", "25 referrals", "3 months Pro", referralCount >= 25)
                            tierRow("🎓", "Certified Chef", "50 referrals", "6 months Pro", referralCount >= 50)
                            tierRow("👑", "Michelin Star", "100 referrals", "Lifetime Pro", referralCount >= 100)

                        Text("Both you and your friend get 2 weeks Plus free! Friends must save 3+ recipes AND generate a meal plan or post to community within 14 days to count toward higher tiers.")
                            .font(.system(size: 11))
                            .foregroundStyle(.gray)
                            .padding(.top, 4)
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
                        .padding(.horizontal, 16)

                        Color.clear.frame(height: 40)
                    }
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Invite Friends")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [shareText, shareURL])
            }
            .fullScreenCover(isPresented: $showCelebration) {
                ZStack {
                    Color.black.ignoresSafeArea()
                    VStack(spacing: 24) {
                        Text("👑")
                            .font(.system(size: 80))
                        Text("MICHELIN STAR")
                            .font(.system(size: 32, weight: .black))
                            .foregroundStyle(
                                LinearGradient(colors: [Color(hex: 0xFFD700), Color(hex: 0xFF6B35)],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                        Text("Lifetime Pro — Unlocked Forever")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("100 friends joined MealSwipe because of you.\nYou'll never pay for Pro. Ever.")
                            .font(.system(size: 15))
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.center)

                        if !SubscriptionManager().purchasedProductIDs.isEmpty {
                            Text("💡 You have an active subscription — you can cancel it now.\nYour Lifetime Pro is permanent.")
                                .font(.system(size: 13))
                                .foregroundStyle(Color(hex: 0xFFB347))
                                .multilineTextAlignment(.center)
                                .padding(.top, 8)
                        }

                        Button {
                            showCelebration = false
                        } label: {
                            Text("Claim My Crown")
                                .font(.system(size: 17, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(colors: [Color(hex: 0xFFD700), Color(hex: 0xFF6B35)],
                                                   startPoint: .leading, endPoint: .trailing)
                                )
                                .foregroundStyle(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 16)
                    }
                    .padding(32)
                }
            }
            .task {
                if !loaded {
                    await loadReferralData()
                    loaded = true
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func tierRow(_ emoji: String, _ name: String, _ req: String, _ reward: String, _ achieved: Bool) -> some View {
        HStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 22))
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(achieved ? .white : .white.opacity(0.4))
                Text(req)
                    .font(.system(size: 11))
                    .foregroundStyle(.gray)
            }
            Spacer()
            Text(reward)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(achieved ? Color(hex: 0xFF6B35) : .gray)
            if achieved {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.system(size: 14))
            }
        }
        .padding(.vertical, 4)
    }

    /// Convert referral count to actual subscription reward.
    /// Apple can't auto-cancel subscriptions — we can only suggest.
    /// When referral reward expires, user falls back to their paid tier
    /// (Plus/Pro) or free if no subscription.
    private func applyReward(count: Int) {
        let defaults = UserDefaults.standard
        let cal = Calendar.current

        let (tier, months, weeks): (String, Int, Int) = {
            switch count {
            case 100...: return ("lifetime_pro", 0, 0)
            case 50...:  return ("pro", 6, 0)
            case 25...:  return ("pro", 3, 0)
            case 10...:  return ("pro", 1, 0)
            case 5...:   return ("plus", 1, 0)
            case 1...:   return ("plus", 0, 2)  // 2 weeks — both referrer and friend
            default:     return ("", 0, 0)
            }
        }()

        guard !tier.isEmpty else { return }

        // Each tier milestone only triggers once — highest tier wins
        let milestoneKey: String = {
            switch count {
            case 100...: return "referralClaimed_100"
            case 50...:  return "referralClaimed_50"
            case 25...:  return "referralClaimed_25"
            case 10...:  return "referralClaimed_10"
            case 5...:   return "referralClaimed_5"
            case 1...:   return "referralClaimed_1"
            default:     return ""
            }
        }()
        guard !milestoneKey.isEmpty else { return }
        if UserDefaults.standard.bool(forKey: milestoneKey) { return }
        UserDefaults.standard.set(true, forKey: milestoneKey)

        if tier == "lifetime_pro" {
            defaults.set("lifetime_pro", forKey: "referralRewardTier")
            defaults.set(Date.distantFuture, forKey: "referralRewardExpiry")
        } else {
            let expiry: Date
            if weeks > 0 {
                expiry = cal.date(byAdding: .weekOfYear, value: weeks, to: Date()) ?? Date()
            } else {
                expiry = cal.date(byAdding: .month, value: months, to: Date()) ?? Date()
            }
            defaults.set(tier, forKey: "referralRewardTier")
            defaults.set(expiry, forKey: "referralRewardExpiry")
        }
    }

    private func loadReferralData() async {
        // Generate code on first use if needed
        if myCode.isEmpty {
            let username = SupabaseManager.shared.currentUser?.username ?? "user"
            // Simple code: first 4 of username + 4 random chars
            let chars = "abcdefghjkmnpqrstuvwxyz23456789"
            let random = String((0..<4).map { _ in chars.randomElement()! })
            myCode = String(username.prefix(4).lowercased()) + random
        }

        // Fetch stats from Supabase
        do {
            let result = try await SupabaseManager.shared.client
                .rpc("get_referral_stats", params: ["user_code": myCode])
                .execute()

            if let data = try? JSONSerialization.jsonObject(with: result.data) as? [String: Any] {
                referralCount = data["referral_count"] as? Int ?? 0
                currentTier = data["tier_name"] as? String ?? "Newcomer"
                currentReward = data["reward"] as? String ?? "None yet"
                nextTierAt = data["next_tier_at"] as? Int ?? 1

                // Apply reward to subscription if earned
                applyReward(count: referralCount)
                if referralCount >= 100 && !UserDefaults.standard.bool(forKey: "celebratedLifetimePro") {
                    showCelebration = true
                    UserDefaults.standard.set(true, forKey: "celebratedLifetimePro")
                }
            }
        } catch {
            // If Supabase call fails (no waitlist entry), just show defaults
        }
    }
}

/// Native share sheet wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
