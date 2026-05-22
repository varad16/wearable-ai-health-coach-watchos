import Foundation
import Combine

@MainActor
public final class WorkoutCoachViewModel: ObservableObject {
    @Published public private(set) var state: ReadinessState = .neutral
    @Published public private(set) var recommendations: [CoachRecommendation] = []
    @Published public private(set) var lastAnomaly: AnomalyResult?
    @Published public private(set) var samplingMode: SamplingMode = .balanced

    private let detector = SlidingWindowAnomalyDetector(windowSize: 10)
    private let sampling = AdaptiveSamplingController()
    private let engine = CoachRecommendationEngine()

    public init() {}

    public func ingest(epoch: HealthEpoch, engagementScore: Double) {
        let anomaly = detector.ingest(epoch)
        lastAnomaly = anomaly
        samplingMode = sampling.update(withMotionEnergy: epoch.motionEnergy, engagementScore: engagementScore)
        state = classify(epoch: epoch, anomaly: anomaly)
        recommendations = engine.recommend(state: state)
    }

    private func classify(epoch: HealthEpoch, anomaly: AnomalyResult) -> ReadinessState {
        if anomaly.isAnomalous && anomaly.zScore < -2.0 { return .overtraining }
        if anomaly.isAnomalous && anomaly.zScore < -1.0 { return .fatigue }
        if epoch.heartRateVariability > 65 && epoch.spo2 > 96 { return .recovery }
        return .neutral
    }
}
