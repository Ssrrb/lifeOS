import CoreModels
import CalendarKit
import Foundation
import Testing

struct CalendarSeedingTests {
    @Test
    func calendarClientPopulatesMissingExternalIDs() async throws {
        let eventID = UUID()
        let event = CalendarEvent(
            id: eventID,
            externalID: nil, // Intentionally nil
            title: "Seeded Event",
            start: Date(),
            end: Date().addingTimeInterval(3600),
            isAllDay: false,
            location: "Office"
        )
        
        let client = InMemoryCalendarClient(seed: [event])
        
        let window = DateInterval(start: Date().addingTimeInterval(-3600), end: Date().addingTimeInterval(7200))
        let events = try await client.fetchEvents(in: window)
        
        let fetchedEvent = try #require(events.first(where: { $0.id == eventID }), "Could not find seeded event")
        
        #expect(fetchedEvent.externalID != nil, "Seeded event should have a fallback externalID")
        
        if let externalID = fetchedEvent.externalID {
            try await client.deleteEvent(externalID: externalID)
            let eventsAfterDelete = try await client.fetchEvents(in: window)
            #expect(!eventsAfterDelete.contains(where: { $0.id == eventID }), "Should be able to delete seeded event using assigned externalID")
        }
    }
    
    @Test
    func calendarClientPreservesExistingExternalIDs() async throws {
        let expectedExternalID = "explicit-external-id"
        let event = CalendarEvent(
            id: UUID(),
            externalID: expectedExternalID,
            title: "Explicit Event",
            start: Date(),
            end: Date().addingTimeInterval(3600),
            isAllDay: false,
            location: nil
        )
        
        let client = InMemoryCalendarClient(seed: [event])
        
        let window = DateInterval(start: Date().addingTimeInterval(-3600), end: Date().addingTimeInterval(7200))
        let events = try await client.fetchEvents(in: window)
        
        let fetchedEvent = try #require(events.first, "No events found")
        
        #expect(fetchedEvent.externalID == expectedExternalID, "Should preserve existing externalID")
    }
}
