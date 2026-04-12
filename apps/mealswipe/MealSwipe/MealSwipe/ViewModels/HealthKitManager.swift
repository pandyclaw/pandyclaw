import Foundation
import HealthKit

/// Reads step count and active calories from Apple Health,
/// and writes nutrition data from meal plans.
@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()

    private let store = HKHealthStore()
    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }
    var isAuthorized = false

    // Read types
    private let stepType = HKQuantityType(.stepCount)
    private let activeCalType = HKQuantityType(.activeEnergyBurned)

    // Write types
    private let dietaryCalType = HKQuantityType(.dietaryEnergyConsumed)
    private let dietaryProteinType = HKQuantityType(.dietaryProtein)
    private let dietaryCarbsType = HKQuantityType(.dietaryCarbohydrates)
    private let dietaryFatType = HKQuantityType(.dietaryFatTotal)

    private init() {}

    /// Request authorization. Call once (e.g., when user enables HealthKit in settings).
    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }

        let readTypes: Set<HKObjectType> = [stepType, activeCalType]
        let writeTypes: Set<HKSampleType> = [dietaryCalType, dietaryProteinType, dietaryCarbsType, dietaryFatType]

        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
            isAuthorized = true
            return true
        } catch {
            return false
        }
    }

    /// Today's step count.
    func todaySteps() async -> Int {
        guard isAvailable else { return 0 }
        let start = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                let steps = result?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                continuation.resume(returning: Int(steps))
            }
            store.execute(query)
        }
    }

    /// Today's active calories burned.
    func todayActiveCalories() async -> Int {
        guard isAvailable else { return 0 }
        let start = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: activeCalType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                let cal = result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
                continuation.resume(returning: Int(cal))
            }
            store.execute(query)
        }
    }

    /// Log a meal's nutrition to Apple Health.
    func logMealNutrition(calories: Int, protein: Int, carbs: Int, fat: Int, date: Date = Date()) async {
        guard isAvailable, isAuthorized else { return }

        let samples: [(HKQuantityType, Double, HKUnit)] = [
            (dietaryCalType, Double(calories), .kilocalorie()),
            (dietaryProteinType, Double(protein), .gram()),
            (dietaryCarbsType, Double(carbs), .gram()),
            (dietaryFatType, Double(fat), .gram()),
        ]

        for (type, value, unit) in samples {
            let quantity = HKQuantity(unit: unit, doubleValue: value)
            let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)
            try? await store.save(sample)
        }
    }
}
