import CoreModels
import Foundation

public struct DailyBriefService {
    public init() {}

    public func build(
        date: Date,
        timeline: NormalizedTimeline,
        violations: [GuardrailViolation],
        activeProjects: [Project],
        calendar: Calendar = .current
    ) -> DailyBrief {
        let dayStart = calendar.startOfDay(for: date)
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return DailyBrief(date: date, mission: [], protectedBlocks: [], commitments: [], alerts: [], recommendation: nil)
        }

        let todaysBlocks = timeline.events.filter { $0.start >= dayStart && $0.start < nextDay }
        let protected = todaysBlocks.filter { $0.type == .focus || $0.type == .practice || $0.type == .review }
        let commitments = todaysBlocks.filter { $0.type == .commitment }

        let mission = activeProjects.prefix(3).map { project in
            "Advance \(project.name) (\(project.domain))"
        }

        let alerts = violations.map(\.message)
        let recommendation = selectRecommendation(from: violations)

        return DailyBrief(
            date: dayStart,
            mission: mission,
            protectedBlocks: protected,
            commitments: commitments,
            alerts: alerts,
            recommendation: recommendation
        )
    }

    private func selectRecommendation(from violations: [GuardrailViolation]) -> String? {
        let priorityOrder: [ViolationKind] = [
            .missingFocusBlocks,
            .meetingCapExceeded,
            .bedtimeViolation,
            .offTrackPractice,
            .meetingWindowViolation,
            .insufficientFocusMinutes
        ]

        for kind in priorityOrder {
            if let violation = violations.first(where: { $0.kind == kind }) {
                return violation.suggestedAction
            }
        }

        return nil
    }
}
