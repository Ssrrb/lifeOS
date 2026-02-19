import CoreModels
import Foundation

public struct GuardrailsEvaluator {
    public init() {}

    public func evaluate(
        timeline: NormalizedTimeline,
        guardrails: GuardrailsProfile,
        referenceDate: Date,
        calendar: Calendar = .current
    ) -> [GuardrailViolation] {
        let events = timeline.events
        let groupedByDay = Dictionary(grouping: events) { calendar.startOfDay(for: $0.start) }
        let horizonDays = (0..<8).map { calendar.startOfDay(for: calendar.date(byAdding: .day, value: $0, to: referenceDate) ?? referenceDate) }

        var violations: [GuardrailViolation] = []

        for day in horizonDays {
            let dayEvents = groupedByDay[day, default: []]
            let meetings = dayEvents.filter { $0.type == .meeting }
            let focus = dayEvents.filter { $0.type == .focus }

            if meetings.count > guardrails.maxMeetingsPerDay {
                violations.append(.init(
                    kind: .meetingCapExceeded,
                    severity: .high,
                    message: "\(meetings.count) meetings exceed daily cap of \(guardrails.maxMeetingsPerDay).",
                    suggestedAction: "Decline or move at least \(meetings.count - guardrails.maxMeetingsPerDay) meetings."
                ))
            }

            for meeting in meetings {
                let startHour = calendar.component(.hour, from: meeting.start)
                let endHour = calendar.component(.hour, from: meeting.end)
                if startHour < guardrails.meetingWindowStartHour || endHour > guardrails.meetingWindowEndHour {
                    violations.append(.init(
                        kind: .meetingWindowViolation,
                        severity: .medium,
                        message: "Meeting '\(meeting.title)' falls outside \(guardrails.meetingWindowStartHour):00-\(guardrails.meetingWindowEndHour):00.",
                        suggestedAction: "Move meeting into your meeting-hours window."
                    ))
                }
                if endHour >= guardrails.bedtimeCutoffHour {
                    violations.append(.init(
                        kind: .bedtimeViolation,
                        severity: .high,
                        message: "Meeting '\(meeting.title)' ends near or after bedtime cutoff (\(guardrails.bedtimeCutoffHour):00).",
                        suggestedAction: "Move this meeting earlier or shorten it."
                    ))
                }
            }

            let focusMinutes = focus.reduce(0) { total, block in
                total + Int(block.end.timeIntervalSince(block.start) / 60)
            }
            if focus.count < guardrails.minimumFocusBlocksPerDay {
                violations.append(.init(
                    kind: .missingFocusBlocks,
                    severity: .high,
                    message: "Only \(focus.count) focus blocks; target is \(guardrails.minimumFocusBlocksPerDay).",
                    suggestedAction: "Protect another focus block today."
                ))
            }
            if focusMinutes < guardrails.minimumFocusMinutesPerDay {
                violations.append(.init(
                    kind: .insufficientFocusMinutes,
                    severity: .medium,
                    message: "\(focusMinutes) focus minutes; target is \(guardrails.minimumFocusMinutesPerDay).",
                    suggestedAction: "Extend or add focus time to close the gap."
                ))
            }
        }

        let practiceEvents = events.filter { $0.type == .practice }
        let sessionsByDomain = Dictionary(grouping: practiceEvents.compactMap { $0.practiceDomain }) { $0 }
            .mapValues { $0.count }

        for (domain, target) in guardrails.domainTargets {
            let current = sessionsByDomain[domain, default: 0]
            if current < target.sessionsPerWeek {
                violations.append(.init(
                    kind: .offTrackPractice,
                    severity: .medium,
                    message: "\(domain) has \(current)/\(target.sessionsPerWeek) practice sessions scheduled.",
                    suggestedAction: "Schedule \(target.sessionsPerWeek - current) additional \(domain) practice block(s)."
                ))
            }
        }

        return violations
    }
}
