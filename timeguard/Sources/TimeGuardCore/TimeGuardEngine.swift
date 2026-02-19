import CalendarKit
import CoreModels
import Foundation
import NotesInterop
import RulesEngine

public struct TimeGuardEngine {
    private let onboardingService: OnboardingService
    private let calendarIngestor: CalendarIngestor
    private let calendarClient: CalendarClient?
    private let evaluator: GuardrailsEvaluator
    private let dailyBriefService: DailyBriefService
    private let notesClient: NotesClient

    public init(
        onboardingService: OnboardingService = OnboardingService(),
        calendarIngestor: CalendarIngestor = CalendarIngestor(),
        calendarClient: CalendarClient? = nil,
        evaluator: GuardrailsEvaluator = GuardrailsEvaluator(),
        dailyBriefService: DailyBriefService = DailyBriefService(),
        notesClient: NotesClient
    ) {
        self.onboardingService = onboardingService
        self.calendarIngestor = calendarIngestor
        self.calendarClient = calendarClient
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

    public func ingestAndEvaluate(
        window: DateInterval,
        guardrails: GuardrailsProfile,
        referenceDate: Date,
        calendar: Calendar = .current
    ) async throws -> (timeline: NormalizedTimeline, violations: [GuardrailViolation]) {
        guard let calendarClient else {
            return (NormalizedTimeline(events: [], buffers: []), [])
        }
        let events = try await calendarClient.fetchEvents(in: window)
        return ingestAndEvaluate(
            events: events,
            guardrails: guardrails,
            referenceDate: referenceDate,
            calendar: calendar
        )
    }

    public func buildDailyBrief(
        date: Date,
        timeline: NormalizedTimeline,
        violations: [GuardrailViolation],
        activeProjects: [Project],
        writeToNotes: Bool
    ) async throws -> DailyBrief {
        let brief = dailyBriefService.build(
            date: date,
            timeline: timeline,
            violations: violations,
            activeProjects: activeProjects
        )
        if writeToNotes {
            _ = try await notesClient.createDailyBriefNote(brief)
        }
        return brief
    }

    @discardableResult
    public func createProject(
        _ project: Project,
        milestones: [String] = [],
        links: [String] = []
    ) async throws -> NoteRef {
        try await notesClient.createProjectNote(for: project, milestones: milestones, links: links)
    }

    public func appendProjectDecision(noteRef: NoteRef, update: String) async throws {
        try await notesClient.appendProjectUpdate(noteRef: noteRef, update: update)
    }

    @discardableResult
    public func upsertProtectedCalendarBlock(
        _ draft: CalendarEventDraft,
        matchingExternalID: String? = nil
    ) async throws -> CalendarEvent? {
        guard let calendarClient else { return nil }
        return try await calendarClient.upsertProtectedBlock(draft, matchingExternalID: matchingExternalID)
    }
}
