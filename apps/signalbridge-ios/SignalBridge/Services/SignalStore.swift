import Foundation

@Observable
final class SignalStore {
    private(set) var signals: [Signal] = MockData.signals

    var filterType: SignalType? = nil
    var filterSector: String? = nil
    var filterDirection: SignalDirection? = nil

    var filteredSignals: [Signal] {
        signals.filter { s in
            if let t = filterType, s.type != t { return false }
            if let sec = filterSector, s.sector != sec { return false }
            if let d = filterDirection, s.direction != d { return false }
            return true
        }
    }

    var convergenceSignals: [Signal] {
        signals.filter { $0.type == .convergence && $0.strength > 65 }
    }

    var predictionSignals: [Signal] {
        filteredSignals.filter { $0.type == .prediction || $0.type == .convergence }
    }

    var stockSignals: [Signal] {
        filteredSignals.sorted { $0.strength > $1.strength }
    }

    func signal(for id: String) -> Signal? {
        signals.first { $0.id == id }
    }

    func relatedSignals(for signal: Signal) -> [Signal] {
        signals.filter { signal.relatedSignalIds.contains($0.id) }
    }

    func clearFilters() {
        filterType = nil
        filterSector = nil
        filterDirection = nil
    }
}
