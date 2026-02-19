import CoreModels
import Foundation

public protocol CalendarClient: Sendable {
    func fetchEvents(in window: DateInterval) async throws -> [CalendarEvent]
    func upsertProtectedBlock(_ draft: CalendarEventDraft, matchingExternalID: String?) async throws -> CalendarEvent
    func deleteEvent(externalID: String) async throws
}

public actor InMemoryCalendarClient: CalendarClient {
    private var storage: [String: CalendarEvent]

    public init(seed: [CalendarEvent] = []) {
        var map: [String: CalendarEvent] = [:]
        for event in seed {
            let key = event.externalID ?? event.id.uuidString
            // Ensure the stored event has the externalID set so it can be deleted later
            var storedEvent = event
            if storedEvent.externalID == nil {
                storedEvent = CalendarEvent(
                    id: event.id,
                    externalID: key,
                    title: event.title,
                    start: event.start,
                    end: event.end,
                    isAllDay: event.isAllDay,
                    location: event.location
                )
            }
            map[key] = storedEvent
        }
        self.storage = map
    }

    public func fetchEvents(in window: DateInterval) async throws -> [CalendarEvent] {
        return storage.values
            .filter { $0.start < window.end && $0.end > window.start }
            .sorted { $0.start < $1.start }
    }

    public func upsertProtectedBlock(_ draft: CalendarEventDraft, matchingExternalID: String?) async throws -> CalendarEvent {
        let externalID = matchingExternalID ?? UUID().uuidString
        let event = CalendarEvent(
            externalID: externalID,
            title: draft.title,
            start: draft.start,
            end: draft.end,
            isAllDay: draft.isAllDay,
            location: draft.location
        )
        storage[externalID] = event
        return event
    }

    public func deleteEvent(externalID: String) async throws {
        storage.removeValue(forKey: externalID)
    }
}

#if canImport(EventKit)
import EventKit

public enum EventKitCalendarClientError: Error, Sendable {
    case permissionDenied
    case calendarUnavailable
}

public actor EventKitCalendarClient: CalendarClient {
    private let store: EKEventStore
    private let targetCalendarIdentifier: String?

    public init(store: EKEventStore = EKEventStore(), targetCalendarIdentifier: String? = nil) {
        self.store = store
        self.targetCalendarIdentifier = targetCalendarIdentifier
    }

    public func fetchEvents(in window: DateInterval) async throws -> [CalendarEvent] {
        try await ensureAccess()
        let predicate = store.predicateForEvents(withStart: window.start, end: window.end, calendars: selectedCalendars())
        let events = store.events(matching: predicate).map { mapToCalendarEvent($0) }
        return events.sorted { $0.start < $1.start }
    }

    public func upsertProtectedBlock(_ draft: CalendarEventDraft, matchingExternalID: String?) async throws -> CalendarEvent {
        try await ensureAccess()
        let event: EKEvent
        if let matchingExternalID, let existing = store.event(withIdentifier: matchingExternalID) {
            event = existing
        } else {
            event = EKEvent(eventStore: store)
        }

        event.title = draft.title
        event.startDate = draft.start
        event.endDate = draft.end
        event.isAllDay = draft.isAllDay
        event.location = draft.location
        event.notes = draft.notes
        event.calendar = try resolveTargetCalendar()

        try store.save(event, span: .thisEvent, commit: true)
        return mapToCalendarEvent(event)
    }

    public func deleteEvent(externalID: String) async throws {
        try await ensureAccess()
        guard let existing = store.event(withIdentifier: externalID) else { return }
        try store.remove(existing, span: .thisEvent, commit: true)
    }

    private func ensureAccess() async throws {
        let status = EKEventStore.authorizationStatus(for: .event)
        if status == .fullAccess || status == .authorized {
            return
        }
        if status == .denied || status == .restricted {
            throw EventKitCalendarClientError.permissionDenied
        }

        let granted: Bool = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
            store.requestAccess(to: .event) { allowed, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: allowed)
            }
        }
        if !granted {
            throw EventKitCalendarClientError.permissionDenied
        }
    }

    private func selectedCalendars() -> [EKCalendar]? {
        guard let targetCalendarIdentifier else { return nil }
        guard let calendar = store.calendar(withIdentifier: targetCalendarIdentifier) else { return nil }
        return [calendar]
    }

    private func resolveTargetCalendar() throws -> EKCalendar {
        if let targetCalendarIdentifier, let calendar = store.calendar(withIdentifier: targetCalendarIdentifier) {
            return calendar
        }
        if let `default` = store.defaultCalendarForNewEvents {
            return `default`
        }
        throw EventKitCalendarClientError.calendarUnavailable
    }

    private func mapToCalendarEvent(_ event: EKEvent) -> CalendarEvent {
        CalendarEvent(
            externalID: event.eventIdentifier,
            title: event.title,
            start: event.startDate,
            end: event.endDate,
            isAllDay: event.isAllDay,
            location: event.location
        )
    }
}
#endif
