import Foundation

public enum EventBlockType: String, Codable, Sendable {
    case meeting
    case focus
    case practice
    case review
    case commitment
    case other
    case buffer
}

public enum ViolationSeverity: String, Codable, Comparable, Sendable {
    case low
    case medium
    case high

    public static func < (lhs: ViolationSeverity, rhs: ViolationSeverity) -> Bool {
        let rank: [ViolationSeverity: Int] = [.low: 0, .medium: 1, .high: 2]
        return rank[lhs, default: 0] < rank[rhs, default: 0]
    }
}

public enum ViolationKind: String, Codable, Sendable {
    case meetingCapExceeded
    case meetingWindowViolation
    case bedtimeViolation
    case missingFocusBlocks
    case insufficientFocusMinutes
    case offTrackPractice
}

public struct DomainPracticeTarget: Codable, Sendable, Equatable {
    public var sessionsPerWeek: Int
    public var minutesPerSession: Int

    public init(sessionsPerWeek: Int, minutesPerSession: Int) {
        self.sessionsPerWeek = sessionsPerWeek
        self.minutesPerSession = minutesPerSession
    }
}

public struct WeeklyTimeRange: Codable, Sendable, Equatable {
    public var weekday: Int
    public var startMinuteOfDay: Int
    public var endMinuteOfDay: Int
    public var label: String

    public init(weekday: Int, startMinuteOfDay: Int, endMinuteOfDay: Int, label: String) {
        self.weekday = weekday
        self.startMinuteOfDay = startMinuteOfDay
        self.endMinuteOfDay = endMinuteOfDay
        self.label = label
    }
}

public struct GuardrailsProfile: Codable, Sendable, Equatable {
    public var bedtimeCutoffHour: Int
    public var maxMeetingsPerDay: Int
    public var meetingWindowStartHour: Int
    public var meetingWindowEndHour: Int
    public var minimumFocusBlocksPerDay: Int
    public var minimumFocusMinutesPerDay: Int
    public var transitionBufferMinutes: Int
    public var travelBufferMinutes: Int
    public var doNotScheduleZones: [WeeklyTimeRange]
    public var domainTargets: [String: DomainPracticeTarget]

    public init(
        bedtimeCutoffHour: Int,
        maxMeetingsPerDay: Int,
        meetingWindowStartHour: Int,
        meetingWindowEndHour: Int,
        minimumFocusBlocksPerDay: Int,
        minimumFocusMinutesPerDay: Int,
        transitionBufferMinutes: Int,
        travelBufferMinutes: Int,
        doNotScheduleZones: [WeeklyTimeRange],
        domainTargets: [String: DomainPracticeTarget]
    ) {
        self.bedtimeCutoffHour = bedtimeCutoffHour
        self.maxMeetingsPerDay = maxMeetingsPerDay
        self.meetingWindowStartHour = meetingWindowStartHour
        self.meetingWindowEndHour = meetingWindowEndHour
        self.minimumFocusBlocksPerDay = minimumFocusBlocksPerDay
        self.minimumFocusMinutesPerDay = minimumFocusMinutesPerDay
        self.transitionBufferMinutes = transitionBufferMinutes
        self.travelBufferMinutes = travelBufferMinutes
        self.doNotScheduleZones = doNotScheduleZones
        self.domainTargets = domainTargets
    }
}

public struct GoalInput: Codable, Sendable, Equatable {
    public var name: String
    public var domain: String
    public var purpose: String
    public var weeklySessionsTarget: Int
    public var sessionMinutes: Int

    public init(name: String, domain: String, purpose: String, weeklySessionsTarget: Int, sessionMinutes: Int) {
        self.name = name
        self.domain = domain
        self.purpose = purpose
        self.weeklySessionsTarget = weeklySessionsTarget
        self.sessionMinutes = sessionMinutes
    }
}

public struct NonNegotiableCommitment: Codable, Sendable, Equatable {
    public var name: String
    public var weekday: Int
    public var startMinuteOfDay: Int
    public var endMinuteOfDay: Int

    public init(name: String, weekday: Int, startMinuteOfDay: Int, endMinuteOfDay: Int) {
        self.name = name
        self.weekday = weekday
        self.startMinuteOfDay = startMinuteOfDay
        self.endMinuteOfDay = endMinuteOfDay
    }
}

public struct OnboardingInterviewInput: Codable, Sendable, Equatable {
    public var goals: [GoalInput]
    public var bedtimeCutoffHour: Int
    public var maxMeetingsPerDay: Int
    public var meetingWindowStartHour: Int
    public var meetingWindowEndHour: Int
    public var minimumFocusBlocksPerDay: Int
    public var minimumFocusMinutesPerDay: Int
    public var transitionBufferMinutes: Int
    public var travelBufferMinutes: Int
    public var preferredPracticeStartHour: Int
    public var nonNegotiables: [NonNegotiableCommitment]

    public init(
        goals: [GoalInput],
        bedtimeCutoffHour: Int,
        maxMeetingsPerDay: Int,
        meetingWindowStartHour: Int,
        meetingWindowEndHour: Int,
        minimumFocusBlocksPerDay: Int,
        minimumFocusMinutesPerDay: Int,
        transitionBufferMinutes: Int,
        travelBufferMinutes: Int,
        preferredPracticeStartHour: Int,
        nonNegotiables: [NonNegotiableCommitment]
    ) {
        self.goals = goals
        self.bedtimeCutoffHour = bedtimeCutoffHour
        self.maxMeetingsPerDay = maxMeetingsPerDay
        self.meetingWindowStartHour = meetingWindowStartHour
        self.meetingWindowEndHour = meetingWindowEndHour
        self.minimumFocusBlocksPerDay = minimumFocusBlocksPerDay
        self.minimumFocusMinutesPerDay = minimumFocusMinutesPerDay
        self.transitionBufferMinutes = transitionBufferMinutes
        self.travelBufferMinutes = travelBufferMinutes
        self.preferredPracticeStartHour = preferredPracticeStartHour
        self.nonNegotiables = nonNegotiables
    }
}

public struct WeeklyPlanBlock: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var type: EventBlockType
    public var title: String
    public var weekday: Int
    public var startMinuteOfDay: Int
    public var endMinuteOfDay: Int
    public var recurring: Bool

    public init(
        id: UUID = UUID(),
        type: EventBlockType,
        title: String,
        weekday: Int,
        startMinuteOfDay: Int,
        endMinuteOfDay: Int,
        recurring: Bool = true
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.weekday = weekday
        self.startMinuteOfDay = startMinuteOfDay
        self.endMinuteOfDay = endMinuteOfDay
        self.recurring = recurring
    }
}

public struct Project: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var name: String
    public var domain: String
    public var purpose: String
    public var definitionOfDone: String
    public var nextActions: [String]
    public var cadence: String

    public init(
        id: UUID = UUID(),
        name: String,
        domain: String,
        purpose: String,
        definitionOfDone: String,
        nextActions: [String],
        cadence: String
    ) {
        self.id = id
        self.name = name
        self.domain = domain
        self.purpose = purpose
        self.definitionOfDone = definitionOfDone
        self.nextActions = nextActions
        self.cadence = cadence
    }
}

public struct NoteRef: Codable, Sendable, Equatable, Hashable {
    public var id: String
    public var title: String

    public init(id: String, title: String) {
        self.id = id
        self.title = title
    }
}

public struct NoteRecord: Codable, Sendable, Equatable {
    public var ref: NoteRef
    public var body: String

    public init(ref: NoteRef, body: String) {
        self.ref = ref
        self.body = body
    }
}

public struct CalendarEventDraft: Codable, Sendable, Equatable {
    public var title: String
    public var start: Date
    public var end: Date
    public var isAllDay: Bool
    public var location: String?
    public var notes: String?

    public init(
        title: String,
        start: Date,
        end: Date,
        isAllDay: Bool = false,
        location: String? = nil,
        notes: String? = nil
    ) {
        self.title = title
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
        self.location = location
        self.notes = notes
    }
}

public struct CalendarEvent: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var externalID: String?
    public var title: String
    public var start: Date
    public var end: Date
    public var isAllDay: Bool
    public var location: String?

    public init(
        id: UUID = UUID(),
        externalID: String? = nil,
        title: String,
        start: Date,
        end: Date,
        isAllDay: Bool = false,
        location: String? = nil
    ) {
        self.id = id
        self.externalID = externalID
        self.title = title
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
        self.location = location
    }
}

public struct NormalizedEvent: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var title: String
    public var start: Date
    public var end: Date
    public var type: EventBlockType
    public var blocksScheduling: Bool
    public var practiceDomain: String?

    public init(
        id: UUID,
        title: String,
        start: Date,
        end: Date,
        type: EventBlockType,
        blocksScheduling: Bool,
        practiceDomain: String? = nil
    ) {
        self.id = id
        self.title = title
        self.start = start
        self.end = end
        self.type = type
        self.blocksScheduling = blocksScheduling
        self.practiceDomain = practiceDomain
    }
}

public struct NormalizedTimeline: Codable, Sendable, Equatable {
    public var events: [NormalizedEvent]
    public var buffers: [NormalizedEvent]

    public init(events: [NormalizedEvent], buffers: [NormalizedEvent]) {
        self.events = events
        self.buffers = buffers
    }

    public var allBlocks: [NormalizedEvent] {
        (events + buffers).sorted { $0.start < $1.start }
    }
}

public struct GuardrailViolation: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var kind: ViolationKind
    public var severity: ViolationSeverity
    public var message: String
    public var suggestedAction: String

    public init(
        id: UUID = UUID(),
        kind: ViolationKind,
        severity: ViolationSeverity,
        message: String,
        suggestedAction: String
    ) {
        self.id = id
        self.kind = kind
        self.severity = severity
        self.message = message
        self.suggestedAction = suggestedAction
    }
}

public struct DailyBrief: Codable, Sendable, Equatable {
    public var date: Date
    public var mission: [String]
    public var protectedBlocks: [NormalizedEvent]
    public var commitments: [NormalizedEvent]
    public var alerts: [String]
    public var recommendation: String?

    public init(
        date: Date,
        mission: [String],
        protectedBlocks: [NormalizedEvent],
        commitments: [NormalizedEvent],
        alerts: [String],
        recommendation: String?
    ) {
        self.date = date
        self.mission = mission
        self.protectedBlocks = protectedBlocks
        self.commitments = commitments
        self.alerts = alerts
        self.recommendation = recommendation
    }
}

public struct OnboardingOutput: Codable, Sendable, Equatable {
    public var guardrails: GuardrailsProfile
    public var weeklyPlan: [WeeklyPlanBlock]
    public var seedProjects: [Project]

    public init(guardrails: GuardrailsProfile, weeklyPlan: [WeeklyPlanBlock], seedProjects: [Project]) {
        self.guardrails = guardrails
        self.weeklyPlan = weeklyPlan
        self.seedProjects = seedProjects
    }
}
