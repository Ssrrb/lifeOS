import CalendarKit
import CoreModels
import Foundation
import Testing

struct CalendarClientContractTests {
    @Test
    func inMemoryClientUpsertFetchAndDeleteContract() async throws {
        let client = InMemoryCalendarClient()
        try await assertCalendarClientContract(client)
    }

    private func assertCalendarClientContract(_ client: some CalendarClient) async throws {
        let reference = Date(timeIntervalSince1970: 1_700_000_000)
        let firstDraft = CalendarEventDraft(
            title: "FOCUS - Deep Work",
            start: reference,
            end: reference.addingTimeInterval(60 * 60),
            notes: "Protect this block"
        )
        let secondDraft = CalendarEventDraft(
            title: "COMMITMENT - Family",
            start: reference.addingTimeInterval(2 * 60 * 60),
            end: reference.addingTimeInterval(3 * 60 * 60)
        )

        let created = try await client.upsertProtectedBlock(firstDraft, matchingExternalID: nil)
        #expect(created.title == firstDraft.title)
        #expect(created.externalID != nil)

        let updatedDraft = CalendarEventDraft(
            title: "FOCUS - Deep Work (Updated)",
            start: firstDraft.start.addingTimeInterval(15 * 60),
            end: firstDraft.end.addingTimeInterval(15 * 60)
        )
        let updated = try await client.upsertProtectedBlock(updatedDraft, matchingExternalID: created.externalID)
        #expect(updated.externalID == created.externalID)
        #expect(updated.title == updatedDraft.title)

        _ = try await client.upsertProtectedBlock(secondDraft, matchingExternalID: nil)

        let window = DateInterval(
            start: reference.addingTimeInterval(-30 * 60),
            end: reference.addingTimeInterval(4 * 60 * 60)
        )
        let fetched = try await client.fetchEvents(in: window)
        #expect(fetched.count == 2)
        #expect(fetched.map(\.title) == [updatedDraft.title, secondDraft.title])

        let eventID = try #require(created.externalID, "Expected an externalID for created event")
        try await client.deleteEvent(externalID: eventID)
        let afterDelete = try await client.fetchEvents(in: window)
        #expect(afterDelete.count == 1)
        #expect(afterDelete.first?.title == secondDraft.title)
    }
}
