import CoreModels
import Foundation
import NotesInterop
import Testing

struct NotesClientContractTests {
    @Test
    func inMemoryClientContract() async throws {
        let client = InMemoryNotesClient()
        try await assertNotesClientContract(client)
    }

    @Test
    func shortcutsClientContract() async throws {
        let runner = TestShortcutRunner()
        let config = ShortcutsNotesClient.Configuration(
            createProjectShortcutName: "create-project-test",
            appendUpdateShortcutName: "append-update-test",
            writeDailyBriefShortcutName: "daily-brief-test",
            fetchNoteShortcutName: "fetch-note-test"
        )
        let client = ShortcutsNotesClient(runner: runner, config: config)
        try await assertNotesClientContract(client)
    }

    private func assertNotesClientContract(_ client: some NotesClient) async throws {
        let project = Project(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111") ?? UUID(),
            name: "Ship TimeGuard MVP",
            domain: "Product",
            purpose: "Deliver a stable planning core",
            definitionOfDone: "Core flow is deterministic and documented",
            nextActions: ["Lock contracts", "Add tests", "Publish docs"],
            cadence: "Weekly review"
        )

        let projectRef = try await client.createProjectNote(
            for: project,
            milestones: ["Contract coverage complete"],
            links: ["https://example.com/spec"]
        )
        #expect(projectRef.id == project.id.uuidString)
        #expect(projectRef.title == project.name)

        let createdProjectNote = try await client.fetchNote(noteRef: projectRef)
        #expect(createdProjectNote != nil)
        #expect(createdProjectNote?.body.contains("TimeGuardRef: \(projectRef.id)") == true)
        #expect(createdProjectNote?.body.contains("Definition of Done") == true)

        try await client.appendProjectUpdate(noteRef: projectRef, update: "Validated NotesClient contract")
        let appendedProjectNote = try await client.fetchNote(noteRef: projectRef)
        #expect(appendedProjectNote?.body.contains("Validated NotesClient contract") == true)

        let briefDate = Date(timeIntervalSince1970: 1_700_000_000)
        let brief = DailyBrief(
            date: briefDate,
            mission: ["Protect one deep work block"],
            protectedBlocks: [],
            commitments: [],
            alerts: ["Meeting cap exceeded"],
            recommendation: "Move one meeting into tomorrow"
        )
        let briefRef = try await client.createDailyBriefNote(brief)
        #expect(briefRef.id == "daily-brief-2023-11-14")
        #expect(briefRef.title == "Daily Brief 2023-11-14")

        let storedBrief = try await client.fetchNote(noteRef: briefRef)
        #expect(storedBrief != nil)
        #expect(storedBrief?.body.contains("Recommendation:") == true)
        #expect(storedBrief?.body.contains("TimeGuardRef: \(briefRef.id)") == true)

        let missing = try await client.fetchNote(noteRef: NoteRef(id: "missing", title: "Missing"))
        #expect(missing == nil)
    }
}

private actor TestShortcutRunner: ShortcutRunner {
    private struct CreatePayload: Decodable {
        let ref: NoteRef
        let body: String
    }

    private struct AppendPayload: Decodable {
        let ref: NoteRef
        let update: String
    }

    private struct FetchPayload: Decodable {
        let ref: NoteRef
    }

    private struct FetchResponse: Encodable {
        let ref: NoteRef
        let body: String
    }

    private var storageByID: [String: String] = [:]
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    func run(named shortcutName: String, payload: Data) async throws -> Data {
        if shortcutName == "create-project-test" || shortcutName == "daily-brief-test" {
            let create = try decoder.decode(CreatePayload.self, from: payload)
            storageByID[create.ref.id] = create.body
            return Data()
        }

        if shortcutName == "append-update-test" {
            let append = try decoder.decode(AppendPayload.self, from: payload)
            let original = storageByID[append.ref.id] ?? "Project: \(append.ref.title)\nDecision Log:"
            storageByID[append.ref.id] = original + "\n- 1970-01-01T00:00:00 -> \(append.update)"
            return Data()
        }

        if shortcutName == "fetch-note-test" {
            let request = try decoder.decode(FetchPayload.self, from: payload)
            guard let body = storageByID[request.ref.id] else { return Data() }
            let response = FetchResponse(ref: request.ref, body: body)
            return try encoder.encode(response)
        }

        return Data()
    }
}
