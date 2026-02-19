import CalendarKit
import CoreModels
import Foundation
import NotesInterop
import RulesEngine

public struct TimeGuardEngine {
    private let onboardingService: OnboardingService
    private let calendarIngestor: CalendarIngestor
    private let evaluator: GuardrailsEvaluator
    private let dailyBriefService: DailyBriefService
    private let notesClient: NotesClient

    public init(
        onboardingService: OnboardingService = OnboardingService(),
        calendarIngestor: CalendarIngestor = CalendarIngestor(),
        evaluator: GuardrailsEvaluator = GuardrailsEvaluator(),
        dailyBriefService: DailyBriefService = DailyBriefService(),
        notesClient: NotesClient
    ) {
        self.onboardingService = onboardingService
        self.calendarIngestor = calendarIngestor
        self.evaluator = evaluator
        self.dailyBriefService = dailyBriefService
        self.notesClient = notesClient
    }

    public func runOnboarding(_ interview: OnboardingInterviewInput) -> OnboardingOutput {
        onboardingService.build(from: interview)
    }

    public func ingestAndEvaluate(
        events: [CalendarEvent],
        guardrails: GuardrailsProfile,
        referenceDate: Date,
        calendar: Calendar = .current
    ) -> (timeline: NormalizedTimeline, violations: [GuardrailViolation]) {
        let timeline = calendarIngestor.normalize(events: events, guardrails: guardrails)
        let violations = evaluator.evaluate(
            timeline: timeline,
            guardrails: guardrails,
            referenceDate: referenceDate,
            calendar: calendar
        )
        return (timeline, violations)
    }

    public func buildDailyBrief(
        date: Date,
        timeline: NormalizedTimeline,
        violations: [GuardrailViolation],
        activeProjects: [Project],
        writeToNotes: Bool
    ) throws -> DailyBrief {
        let brief = dailyBriefService.build(
            date: date,
            timeline: timeline,
            violations: violations,
            activeProjects: activeProjects
        )
        if writeToNotes {
            try notesClient.createDailyBriefNote(brief)
        }
        return brief
    }

    @discardableResult
    public func createProject(
        _ project: Project,
        milestones: [String] = [],
        links: [String] = []
    ) throws -> String {
        try notesClient.createProjectNote(for: project, milestones: milestones, links: links)
    }

    public func appendProjectDecision(projectName: String, update: String) throws {
        try notesClient.appendProjectUpdate(projectName: projectName, update: update)
    }
}
