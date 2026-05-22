import Foundation

public final class CoachRecommendationEngine {
    private var engagementWeights: [RecommendationCategory: Double]

    public init(initialWeights: [RecommendationCategory: Double] = [:]) {
        var defaults: [RecommendationCategory: Double] = [:]
        for category in RecommendationCategory.allCases {
            defaults[category] = 1.0
        }
        self.engagementWeights = defaults.merging(initialWeights, uniquingKeysWith: { $1 })
    }

    public func updateEngagement(for category: RecommendationCategory, clicked: Bool, dismissed: Bool) {
        let current = engagementWeights[category] ?? 1.0
        if clicked {
            engagementWeights[category] = min(current + 0.15, 2.0)
        } else if dismissed {
            engagementWeights[category] = max(current - 0.10, 0.25)
        }
    }

    public func recommend(state: ReadinessState) -> [CoachRecommendation] {
        let base: [(RecommendationCategory, String, String)] = {
            switch state {
            case .recovery:
                return [
                    (.trainingLoad, "Green Light", "Today looks good for a normal session."),
                    (.hydrate, "Hydrate", "Top up fluids before the next block."),
                    (.breathwork, "Warm Up", "Add 3 minutes of breathing and mobility.")
                ]
            case .neutral:
                return [
                    (.lightWalk, "Light Movement", "A short walk can keep momentum steady."),
                    (.sleep, "Sleep Debt Check", "Try to preserve your bedtime tonight."),
                    (.breathwork, "Reset", "Do a brief recovery breathing set.")
                ]
            case .fatigue:
                return [
                    (.rest, "Downshift", "Your recovery signals are lagging. Reduce load."),
                    (.sleep, "Sleep Priority", "Aim for an earlier wind-down tonight."),
                    (.hydrate, "Hydrate", "Low recovery often tracks with dehydration.")
                ]
            case .overtraining:
                return [
                    (.rest, "Rest Day", "The model suggests full recovery today."),
                    (.sleep, "Protect Sleep", "Sleep and nutrition are the priority."),
                    (.lightWalk, "Easy Walk", "Keep movement gentle and short.")
                ]
            }
        }()

        return base.map { category, title, message in
            let weight = engagementWeights[category] ?? 1.0
            let confidence = min(0.95, max(0.30, weight / 2.0))
            return CoachRecommendation(title: title, message: message, category: category, confidence: confidence)
        }
        .sorted { $0.confidence > $1.confidence }
    }
}
