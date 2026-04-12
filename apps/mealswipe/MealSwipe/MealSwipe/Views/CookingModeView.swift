import SwiftUI
import UserNotifications
import AVFoundation

struct CookingModeView: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

    @State private var currentStep = 0
    @State private var showSoundPicker = false
    /// Multiple concurrent timers — user can start dough rising and move to next step
    @State private var activeTimers: [StepTimer] = []
    @State private var timerTick: Timer?

    struct StepTimer: Identifiable {
        let id = UUID()
        let stepNumber: Int
        let label: String
        var remaining: Int  // seconds
        var isRunning: Bool = true
    }

    /// Parse time from step text (e.g., "cook for 8-10 minutes" → 540 seconds).
    /// Falls back to evenly divided cook time if no time found.
    private var defaultStepSeconds: Int {
        let step = currentStep < recipe.steps.count ? recipe.steps[currentStep] : ""
        if let parsed = parseTimeFromStep(step) {
            return parsed
        }
        return max(60, (recipe.cookTime * 60) / max(1, recipe.steps.count))
    }

    /// Extract time in seconds from step text.
    /// Handles: "3 minutes", "8-10 minutes", "1 hour", "30 seconds",
    /// "about 5 min", "for 20 mins", "45 min to 1 hour"
    private func parseTimeFromStep(_ text: String) -> Int? {
        let lower = text.lowercased()

        // Match patterns like "N minutes", "N-M minutes", "N min"
        let patterns: [(String, Int)] = [
            (#"(\d+)\s*-\s*(\d+)\s*min"#, 60),      // "8-10 minutes" → avg
            (#"(\d+)\s*min"#, 60),                     // "5 min" or "5 minutes"
            (#"(\d+)\s*hour"#, 3600),                  // "1 hour"
            (#"(\d+)\s*second"#, 1),                   // "30 seconds"
        ]

        for (pattern, multiplier) in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: lower, range: NSRange(lower.startIndex..., in: lower)) {
                if match.numberOfRanges >= 3, multiplier == 60 {
                    // Range pattern (8-10 minutes) — use the higher number
                    if let r2 = Range(match.range(at: 2), in: lower),
                       let num = Int(lower[r2]) {
                        return num * multiplier
                    }
                }
                if let r1 = Range(match.range(at: 1), in: lower),
                   let num = Int(lower[r1]) {
                    return num * multiplier
                }
            }
        }
        return nil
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
                        timerTick?.invalidate(); timerTick = nil
                        UIApplication.shared.isIdleTimerDisabled = false
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(.white.opacity(0.1)))
                    }

                    // Timer sound picker
                    Button { showSoundPicker = true } label: {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.6))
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

                    // Timer for current step
                    VStack(spacing: 12) {
                        let stepTime = defaultStepSeconds
                        let hasTimer = activeTimers.contains { $0.stepNumber == currentStep + 1 }

                        if !hasTimer && stepTime > 0 {
                            Button {
                                startTimer(step: currentStep + 1, seconds: stepTime,
                                           label: "Step \(currentStep + 1)")
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "timer")
                                    Text("Start Timer (\(formatTime(stepTime)))")
                                }
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(recipe.moodCategory.color.opacity(0.4)))
                            }
                        }

                        // Active timers strip — shows all running timers
                        if !activeTimers.isEmpty {
                            VStack(spacing: 6) {
                                ForEach(activeTimers) { t in
                                    HStack(spacing: 10) {
                                        Circle()
                                            .fill(t.remaining > 0 ? recipe.moodCategory.color : .green)
                                            .frame(width: 8, height: 8)
                                        Text(t.label)
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.7))
                                        Spacer()
                                        Text(t.remaining > 0 ? formatTime(t.remaining) : "Done!")
                                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                                            .foregroundStyle(t.remaining > 0 ? .white : .green)
                                        Button {
                                            activeTimers.removeAll { $0.id == t.id }
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundStyle(.white.opacity(0.3))
                                                .font(.caption)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                    .background(RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.05)))
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }
                .onChange(of: currentStep) { _, _ in
                    // Don't clear timers on step change — they're concurrent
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
                            timerTick?.invalidate(); timerTick = nil
                            UIApplication.shared.isIdleTimerDisabled = false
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
        .onAppear {
            // Keep screen on while cooking
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            timerTick?.invalidate()
            timerTick = nil
        }
        .sheet(isPresented: $showSoundPicker) {
            TimerSoundPicker()
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        if seconds >= 3600 {
            let h = seconds / 3600
            let m = (seconds % 3600) / 60
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }

    private func startTimer(step: Int, seconds: Int, label: String) {
        let timer = StepTimer(stepNumber: step, label: label, remaining: seconds)
        activeTimers.append(timer)
        ensureTickRunning()
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func ensureTickRunning() {
        guard timerTick == nil else { return }
        timerTick = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            var anyRunning = false
            for i in activeTimers.indices {
                if activeTimers[i].remaining > 0 && activeTimers[i].isRunning {
                    activeTimers[i].remaining -= 1
                    anyRunning = true
                    if activeTimers[i].remaining == 0 {
                        playTimerSound()
                        fireDoneNotification(step: activeTimers[i].label)
                    }
                }
            }
            if !anyRunning {
                timerTick?.invalidate()
                timerTick = nil
            }
        }
    }

    private func fireDoneNotification(step: String = "Step") {
        let content = UNMutableNotificationContent()
        content.title = "\(step) timer done!"
        content.body = "Check on your \(recipe.name)."
        content.sound = .default
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false))
        UNUserNotificationCenter.current().add(req, withCompletionHandler: nil)
    }

    // MARK: - Cook Mode Enhancements

    /// Play the selected timer sound when a step timer completes.
    private func playTimerSound() {
        let soundName = UserDefaults.standard.string(forKey: "cookMode_timerSound") ?? "chime"
        let soundMap: [String: SystemSoundID] = [
            "chime": 1025,     // gentle chime
            "bell": 1013,      // bell
            "alert": 1005,     // alert tone
            "ding": 1057,      // ding
            "ping": 1016,      // ping
        ]
        let soundID = soundMap[soundName] ?? 1025
        AudioServicesPlaySystemSound(soundID)
        // Also haptic
        Haptics.heavy()
    }
}

// MARK: - Timer Sound Picker (Pro)

enum TimerSound: String, CaseIterable, Identifiable {
    case chime = "chime"
    case bell = "bell"
    case alert = "alert"
    case ding = "ding"
    case ping = "ping"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chime: return "Gentle Chime"
        case .bell: return "Bell"
        case .alert: return "Alert"
        case .ding: return "Ding"
        case .ping: return "Ping"
        }
    }

    var systemSoundID: SystemSoundID {
        switch self {
        case .chime: return 1025
        case .bell: return 1013
        case .alert: return 1005
        case .ding: return 1057
        case .ping: return 1016
        }
    }
}

struct TimerSoundPicker: View {
    @AppStorage("cookMode_timerSound") private var selected = "chime"
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                List {
                    ForEach(TimerSound.allCases) { sound in
                        Button {
                            selected = sound.rawValue
                            AudioServicesPlaySystemSound(sound.systemSoundID)
                        } label: {
                            HStack {
                                Text(sound.displayName)
                                    .foregroundStyle(.white)
                                Spacer()
                                if selected == sound.rawValue {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color(hex: 0xFF6B35))
                                }
                            }
                        }
                        .listRowBackground(Color(hex: 0x141414))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Timer Sound")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}
