import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            Color(hex: 0x0F0F0F).ignoresSafeArea()

            TabView(selection: $currentPage) {
                // Page 1: Welcome
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: 0xFF6B35), Color(hex: 0xFFAA00)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text("Welcome to MealSwipe")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Your personal chef, one swipe away")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(hex: 0x888888))
                    Spacer()
                    nextButton
                }
                .tag(0)

                // Page 2: Moods
                VStack(spacing: 24) {
                    Spacer()
                    Text("Pick Your Mood")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)

                    VStack(spacing: 16) {
                        ForEach(MoodCategory.allCases) { mood in
                            HStack(spacing: 16) {
                                ZStack {
                                    Circle()
                                        .fill(mood.color.opacity(0.2))
                                        .frame(width: 48, height: 48)
                                    Text(mood.emoji)
                                        .font(.system(size: 24))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(mood.rawValue)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Text(mood.subtitle)
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color(hex: 0x888888))
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(hex: 0x1A1A1A))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                    nextButton
                }
                .tag(1)

                // Page 3: Ready
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "hand.thumbsup.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(Color(hex: 0xFF6B35))
                    Text("Ready to Cook?")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Swipe right to save, left to skip.\nBuild your perfect cookbook!")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(hex: 0x888888))
                        .multilineTextAlignment(.center)
                    Spacer()

                    Button {
                        withAnimation {
                            hasCompletedOnboarding = true
                        }
                    } label: {
                        Text("Let's get started")
                            .font(.system(size: 17, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0xFF6B35), Color(hex: 0xFF8F35)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
        }
    }

    private var nextButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentPage += 1
            }
        } label: {
            HStack {
                Text("Next")
                    .font(.system(size: 17, weight: .semibold))
                Image(systemName: "arrow.right")
            }
            .foregroundStyle(Color(hex: 0xFF6B35))
        }
        .padding(.bottom, 40)
    }
}
