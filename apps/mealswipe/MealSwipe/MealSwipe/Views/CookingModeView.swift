import SwiftUI
import UserNotifications

struct CookingModeView: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

    @State private var currentStep = 0
    @State private var timerSeconds: Int = 0
    @State private var timerRunning = false
    @State private var timerSet = false
    @State private var timer: Timer?

    private var defaultStepSeconds: Int {
        max(60, (recipe.cookTime * 60) / max(1, recipe.steps.count))
    }

    private var isLastStep: Bool {
        currentStep >= recipe.steps.count - 1
    }

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.04)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        timer?.invalidate()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(.white.opacity(0.1)))
                    }

                    Spacer()

                    Text(recipe.name)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Spacer()

                    // Step indicator
                    Text("\(currentStep + 1)/\(recipe.steps.count)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(recipe.moodCategory.color)
                        .frame(width: 36, height: 36)
                }
                .padding()

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(.white.opacity(0.1))
                            .frame(height: 4)

                        Rectangle()
                            .fill(recipe.moodCategory.color)
                            .frame(
                                width: geo.size.width * CGFloat(currentStep + 1) / CGFloat(recipe.steps.count),
                                height: 4
                            )
                            .animation(.spring(response: 0.4), value: currentStep)
                    }
                }
                .frame(height: 4)

                Spacer()

                // Step content
                VStack(spacing: 24) {
                    // Step number
                    Text("Step \(currentStep + 1)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(recipe.moodCategory.color)

                    // Step text — large and readable
                    Text(recipe.steps[currentStep])
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24)
                        .id(currentStep)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))

                    // Timer
                    VStack(spacing: 12) {
                        if !timerSet {
                            Button {
                                setStepTimer()
                            } label: {
                                Text("Set Timer")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 10)
                                    .background(Capsule().fill(recipe.moodCategory.color.opacity(0.4)))
                            }
                        } else {
                        Text(timerFormatted)
                            .font(.system(size: 48, weight: .light, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.7))

                        HStack(spacing: 20) {
                            Button {
                                toggleTimer()
                            } label: {
                                Image(systemName: timerRunning ? "pause.fill" : "play.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                                    .frame(width: 50, height: 50)
                                    .background(Circle().fill(recipe.moodCategory.color.opacity(0.3)))
                            }

                            Button {
                                resetTimer()
                            } label: {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                                    .frame(width: 50, height: 50)
                                    .background(Circle().fill(.white.opacity(0.1)))
                            }
                        }
                        }
                    }
                }
                .onChange(of: currentStep) { _, _ in
                    timer?.invalidate()
                    timerRunning = false
                    timerSet = false
                    timerSeconds = 0
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentStep)

                Spacer()

                // Navigation buttons
                HStack(spacing: 16) {
                    if currentStep > 0 {
                        Button {
                            withAnimation {
                                currentStep -= 1
                            }
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Previous")
                            }
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.white.opacity(0.1))
                            )
                        }
                    }

                    Button {
                        if isLastStep {
                            timer?.invalidate()
                            dismiss()
                        } else {
                            withAnimation {
                                currentStep += 1
                            }
                        }
                    } label: {
                        HStack {
                            Text(isLastStep ? "Done!" : "Next")
                            if !isLastStep {
                                Image(systemName: "chevron.right")
                            } else {
                                Image(systemName: "checkmark")
                            }
                        }
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: recipe.moodCategory.gradientColors,
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }

    private var timerFormatted: String {
        let m = timerSeconds / 60
        let s = timerSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func setStepTimer() {
        timerSeconds = defaultStepSeconds
        timerSet = true
        requestNotificationPermission()
    }

    private func toggleTimer() {
        if timerRunning {
            timer?.invalidate()
            timerRunning = false
        } else {
            timerRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if timerSeconds > 0 {
                    timerSeconds -= 1
                    if timerSeconds == 0 {
                        timer?.invalidate()
                        timerRunning = false
                        fireDoneNotification()
                    }
                }
            }
        }
    }

    private func resetTimer() {
        timer?.invalidate()
        timerRunning = false
        timerSeconds = defaultStepSeconds
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func fireDoneNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Step done!"
        content.body = "Move to the next step."
        content.sound = .default
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false))
        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
    }
}
