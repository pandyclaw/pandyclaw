import Foundation

/// UserDefaults wrapper for persisting user preferences
final class PreferencesService: ObservableObject {
    static let shared = PreferencesService()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let onboarded = "pulse-onboarded"
        static let topics = "pulse-topics"
        static let savedCards = "pulse-saved"
        static let ttsSpeed = "pulse-tts-speed"
    }

    // MARK: - Onboarding

    var hasOnboarded: Bool {
        get { defaults.bool(forKey: Keys.onboarded) }
        set { defaults.set(newValue, forKey: Keys.onboarded) }
    }

    // MARK: - Topics

    @Published var selectedTopics: [String] = [] {
        didSet {
            if let data = try? JSONEncoder().encode(selectedTopics) {
                defaults.set(data, forKey: Keys.topics)
            }
        }
    }

    func loadTopics() {
        guard let data = defaults.data(forKey: Keys.topics),
              let topics = try? JSONDecoder().decode([String].self, from: data) else { return }
        selectedTopics = topics
    }

    // MARK: - Saved Cards

    @Published var savedCardIds: [Int] = [] {
        didSet {
            if let data = try? JSONEncoder().encode(savedCardIds) {
                defaults.set(data, forKey: Keys.savedCards)
            }
        }
    }

    func loadSavedCards() {
        guard let data = defaults.data(forKey: Keys.savedCards),
              let ids = try? JSONDecoder().decode([Int].self, from: data) else { return }
        savedCardIds = ids
    }

    func saveCard(_ id: Int) {
        if !savedCardIds.contains(id) {
            savedCardIds.append(id)
        }
    }

    func unsaveCard(_ id: Int) {
        savedCardIds.removeAll { $0 == id }
    }

    func isCardSaved(_ id: Int) -> Bool {
        savedCardIds.contains(id)
    }

    // MARK: - TTS Speed

    @Published var ttsSpeed: Double = 1.0 {
        didSet {
            defaults.set(ttsSpeed, forKey: Keys.ttsSpeed)
        }
    }

    func loadTTSSpeed() {
        let speed = defaults.double(forKey: Keys.ttsSpeed)
        ttsSpeed = speed > 0 ? speed : 1.0
    }

    // MARK: - Init

    private init() {
        loadTopics()
        loadSavedCards()
        loadTTSSpeed()
    }
}
