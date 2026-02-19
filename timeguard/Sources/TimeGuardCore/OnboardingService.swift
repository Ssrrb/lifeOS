import CoreModels
import Foundation

public struct OnboardingService {
    public init() {}

    public func build(from interview: OnboardingInterviewInput) -> OnboardingOutput {
        var domainTargets: [String: DomainPracticeTarget] = [:]
        for goal in interview.goals {
            domainTargets[goal.domain] = DomainPracticeTarget(
                sessionsPerWeek: max(goal.weeklySessionsTarget, 0),
                minutesPerSession: max(goal.sessionMinutes, 15)
            )
        }

        let guardrails = GuardrailsProfile(
            bedtimeCutoffHour: interview.bedtimeCutoffHour,
            maxMeetingsPerDay: interview.maxMeetingsPerDay,
            meetingWindowStartHour: interview.meetingWindowStartHour,
            meetingWindowEndHour: interview.meetingWindowEndHour,
            minimumFocusBlocksPerDay: interview.minimumFocusBlocksPerDay,
            minimumFocusMinutesPerDay: interview.minimumFocusMinutesPerDay,
            transitionBufferMinutes: interview.transitionBufferMinutes,
            travelBufferMinutes: interview.travelBufferMinutes,
            doNotScheduleZones: interview.nonNegotiables.map {
                WeeklyTimeRange(
                    weekday: $0.weekday,
                    startMinuteOfDay: $0.startMinuteOfDay,
                    endMinuteOfDay: $0.endMinuteOfDay,
                    label: "COMMITMENT — \($0.name)"
                )
            },
            domainTargets: domainTargets
        )

        let weeklyPlan = buildWeeklyPlan(interview: interview)
        let seedProjects = interview.goals.prefix(3).map {
            Project(
                name: $0.name,
                domain: $0.domain,
                purpose: $0.purpose,
                definitionOfDone: "Defined measurable outcome for \($0.name)",
                nextActions: [
                    "Clarify immediate next milestone",
                    "Schedule first focus block",
                    "Prepare required resources"
                ],
                cadence: "Weekly review Friday 16:00"
            )
        }

        return OnboardingOutput(guardrails: guardrails, weeklyPlan: weeklyPlan, seedProjects: seedProjects)
    }

    private func buildWeeklyPlan(interview: OnboardingInterviewInput) -> [WeeklyPlanBlock] {
        var blocks: [WeeklyPlanBlock] = []

        let focusBlockDuration = max(45, interview.minimumFocusMinutesPerDay / max(1, interview.minimumFocusBlocksPerDay))
        for weekday in 2...6 {
            for index in 0..<interview.minimumFocusBlocksPerDay {
                let start = 9 * 60 + (index * (focusBlockDuration + 15))
                blocks.append(WeeklyPlanBlock(
                    type: .focus,
                    title: "FOCUS — Deep Work",
                    weekday: weekday,
                    startMinuteOfDay: start,
                    endMinuteOfDay: start + focusBlockDuration,
                    recurring: true
                ))
            }
        }

        var practiceCursor = 2
        for goal in interview.goals where goal.weeklySessionsTarget > 0 {
            for _ in 0..<goal.weeklySessionsTarget {
                let start = interview.preferredPracticeStartHour * 60
                blocks.append(WeeklyPlanBlock(
                    type: .practice,
                    title: "PRACTICE — \(goal.domain) — \(goal.name)",
                    weekday: practiceCursor,
                    startMinuteOfDay: start,
                    endMinuteOfDay: start + max(goal.sessionMinutes, 30),
                    recurring: true
                ))
                practiceCursor += 1
                if practiceCursor > 7 { practiceCursor = 2 }
            }
        }

        for commitment in interview.nonNegotiables {
            blocks.append(WeeklyPlanBlock(
                type: .commitment,
                title: "COMMITMENT — \(commitment.name)",
                weekday: commitment.weekday,
                startMinuteOfDay: commitment.startMinuteOfDay,
                endMinuteOfDay: commitment.endMinuteOfDay,
                recurring: true
            ))
        }

        blocks.append(WeeklyPlanBlock(
            type: .review,
            title: "REVIEW — Weekly Projects",
            weekday: 6,
            startMinuteOfDay: 16 * 60,
            endMinuteOfDay: 17 * 60,
            recurring: true
        ))

        return blocks.sorted {
            if $0.weekday == $1.weekday {
                return $0.startMinuteOfDay < $1.startMinuteOfDay
            }
            return $0.weekday < $1.weekday
        }
    }
}
