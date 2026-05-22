import Foundation

public struct AnomalyResult: Codable, Hashable {
    public let zScore: Double
    public let isAnomalous: Bool
    public let contributingSignals: [String]
}

public final class SlidingWindowAnomalyDetector {
    private let windowSize: Int
    private var history: [HealthEpoch] = []

    public init(windowSize: Int = 10) {
        self.windowSize = max(3, windowSize)
    }

    public func ingest(_ epoch: HealthEpoch) -> AnomalyResult {
        history.append(epoch)
        if history.count > windowSize {
            history.removeFirst(history.count - windowSize)
        }

        let hrvValues = history.map(\.heartRateVariability)
        let spo2Values = history.map(\.spo2)
        let motionValues = history.map(\.motionEnergy)

        let score = weightedZScore(
            current: epoch.heartRateVariability,
            values: hrvValues,
            lowerIsWorse: true
        ) * 0.45 +
        weightedZScore(current: epoch.spo2, values: spo2Values, lowerIsWorse: true) * 0.35 +
        weightedZScore(current: epoch.motionEnergy, values: motionValues, lowerIsWorse: false) * 0.20

        let contributing = contributions(epoch: epoch)
        return AnomalyResult(zScore: score, isAnomalous: abs(score) > 1.25, contributingSignals: contributing)
    }

    private func weightedZScore(current: Double, values: [Double], lowerIsWorse: Bool) -> Double {
        guard values.count >= 2 else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let variance = values.reduce(0) { $0 + pow($1 - mean, 2) } / Double(max(values.count - 1, 1))
        let std = max(sqrt(variance), 0.0001)
        let z = (current - mean) / std
        return lowerIsWorse ? -z : z
    }

    private func contributions(epoch: HealthEpoch) -> [String] {
        var items: [(String, Double)] = [
            ("HRV", epoch.heartRateVariability),
            ("SpO2", epoch.spo2),
            ("Motion", epoch.motionEnergy)
        ]
        items.sort { $0.1 < $1.1 }
        return items.prefix(2).map { $0.0 }
    }
}
