# Wearable AI Health Coach (watchOS)

On-device wellness assistant built with Swift, Core ML, and HealthKit.

## What is included
- Sliding-window anomaly detection over 30-second biometric epochs
- Fatigue / recovery / overtraining classification
- Adaptive sampling based on motion state
- Recommendation engine with per-user engagement weighting

## Architecture
```mermaid
flowchart LR
  A[HealthKit Streams] --> B[Epoch Builder]
  C[Accelerometer / Motion] --> B
  B --> D[Z-Score Anomaly Pipeline]
  D --> E[Core ML Classifier]
  E --> F[Coach Recommendation Engine]
  F --> G[SwiftUI Watch UI]
  C --> H[Adaptive Sampling Controller]
  H --> A
```

## UI mockup
```mermaid
flowchart TB
  A[Today Ring Summary] --> B[Recovery Score Card]
  B --> C[Fatigue Trend]
  C --> D[Coach Prompt]
  D --> E[Action Buttons: Breathe / Hydrate / Rest]
```

## Files
- `Sources/HealthMetrics.swift`
- `Sources/SlidingWindowAnomalyDetector.swift`
- `Sources/AdaptiveSamplingController.swift`
- `Sources/CoachRecommendationEngine.swift`
- `Sources/WorkoutCoachViewModel.swift`

## Implementation notes
- The code uses protocol boundaries so the Core ML model can be swapped in later.
- HealthKit access requires a watchOS app target and proper entitlements.
- Motion sampling is intentionally abstracted to keep the code testable.
