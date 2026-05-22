import Foundation

public enum SamplingMode: String, Codable {
    case active
    case balanced
    case lowPower
}

public final class AdaptiveSamplingController {
    public private(set) var mode: SamplingMode = .balanced

    public init() {}

    public func update(withMotionEnergy motionEnergy: Double, engagementScore: Double) -> SamplingMode {
        switch (motionEnergy, engagementScore) {
        case let (m, e) where m > 0.8 && e > 0.7:
            mode = .active
        case let (m, _) where m < 0.25:
            mode = .lowPower
        default:
            mode = .balanced
        }
        return mode
    }

    public func recommendedIntervalSeconds() -> TimeInterval {
        switch mode {
        case .active: return 5
        case .balanced: return 15
        case .lowPower: return 30
        }
    }
}
