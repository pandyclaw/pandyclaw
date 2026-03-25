import Foundation
import SwiftUI

@Observable
final class WatchlistStore {
    private(set) var watchedIds: Set<String> = []
    private(set) var alertConfigs: [String: AlertConfig] = [:]

    init() {
        if let data = UserDefaults.standard.data(forKey: "watchedIds"),
           let ids = try? JSONDecoder().decode(Set<String>.self, from: data) {
            watchedIds = ids
        }
        if let data = UserDefaults.standard.data(forKey: "alertConfigs"),
           let configs = try? JSONDecoder().decode([String: AlertConfig].self, from: data) {
            alertConfigs = configs
        }
    }

    func toggle(_ signalId: String) {
        if watchedIds.contains(signalId) {
            watchedIds.remove(signalId)
            alertConfigs.removeValue(forKey: signalId)
        } else {
            watchedIds.insert(signalId)
            alertConfigs[signalId] = AlertConfig(signalId: signalId)
        }
        save()
    }

    func isWatched(_ signalId: String) -> Bool {
        watchedIds.contains(signalId)
    }

    func updateAlert(for signalId: String, config: AlertConfig) {
        alertConfigs[signalId] = config
        save()
    }

    func watchedSignals(from signals: [Signal]) -> [Signal] {
        signals.filter { watchedIds.contains($0.id) }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(watchedIds) {
            UserDefaults.standard.set(data, forKey: "watchedIds")
        }
        if let data = try? JSONEncoder().encode(alertConfigs) {
            UserDefaults.standard.set(data, forKey: "alertConfigs")
        }
    }
}

struct AlertConfig: Codable, Identifiable {
    var id: String { signalId }
    let signalId: String
    var convergenceAlert: Bool = true
    var priceThreshold: Double? = nil
    var oddsThreshold: Int? = nil
    var enabled: Bool = true
}
