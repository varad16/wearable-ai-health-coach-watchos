import Foundation

public struct HealthEpoch: Codable, Hashable {
    public let startDate: Date
    public let endDate: Date
    public let heartRateVariability: Double
    public let spo2: Double
    public let motionEnergy: Double
    public let activityCount: Double

    public init(startDate: Date,
                endDate: Date,
                heartRateVariability: Double,
                spo2: Double,
                motionEnergy: Double,
                activityCount: Double) {
        self.startDate = startDate
        self.endDate = endDate
        self.heartRateVariability = heartRateVariability
        self.spo2 = spo2
        self.motionEnergy = motionEnergy
        self.activityCount = activityCount
    }

    public var durationSeconds: TimeInterval { endDate.timeIntervalSince(startDate) }
}

public enum ReadinessState: String, Codable {
    case recovery
    case neutral
    case fatigue
    case overtraining
}

public struct CoachRecommendation: Identifiable, Codable, Hashable {
    public let id = UUID()
    public let title: String
    public let message: String
    public let category: RecommendationCategory
    public let confidence: Double

    public init(title: String, message: String, category: RecommendationCategory, confidence: Double) {
        self.title = title
        self.message = message
        self.category = category
        self.confidence = confidence
    }
}

public enum RecommendationCategory: String, Codable, CaseIterable {
    case rest
    case hydrate
    case breathwork
    case lightWalk
    case sleep
    case trainingLoad
}
