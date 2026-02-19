import CoreModels
import Foundation
import Templates

public protocol NotesClient: Sendable {
    func createProjectNote(for project: Project, milestones: [String], links: [String]) async throws -> NoteRef
    func appendProjectUpdate(noteRef: NoteRef, update: String) async throws
    func createDailyBriefNote(_ brief: DailyBrief) async throws -> NoteRef
    func fetchNote(noteRef: NoteRef) async throws -> NoteRecord?
}

public actor InMemoryNotesClient: NotesClient {
    private var storageByID: [String: String]
    private var refsByTitle: [String: NoteRef]

    public init(seed: [String: String] = [:]) {
        var initialStorage: [String: String] = [:]
        var initialRefs: [String: NoteRef] = [:]
        for (title, body) in seed {
            let ref = NoteRef(id: "seed-note-\(title)", title: title)
            initialStorage[ref.id] = body
            initialRefs[title] = ref
        }
        self.storageByID = initialStorage
        self.refsByTitle = initialRefs
    }

    public func createProjectNote(for project: Project, milestones: [String], links: [String]) async throws -> NoteRef {
        var body = ProjectTemplate.render(project, milestones: milestones, links: links)
        let ref = NoteRef(id: project.id.uuidString, title: project.name)
        body += "\n\n---\nTimeGuardRef: \(ref.id)\n"
        storageByID[ref.id] = body
        refsByTitle[ref.title] = ref
        return ref
    }

    public func appendProjectUpdate(noteRef: NoteRef, update: String) async throws {
        let date = DateFormatter.iso8601DateTime.string(from: Date())
        let line = "\n- \(date) -> \(update)"
        let original = storageByID[noteRef.id] ?? "Project: \(noteRef.title)\nDecision Log:"
        storageByID[noteRef.id] = original + line
        refsByTitle[noteRef.title] = noteRef
    }

    public func createDailyBriefNote(_ brief: DailyBrief) async throws -> NoteRef {
        let date = DateFormatter.iso8601Date.string(from: brief.date)
        let title = "Daily Brief \(date)"
        let ref = NoteRef(id: "daily-brief-\(date)", title: title)
        var payload = "Daily Brief: \(date)\n"
        payload += "Mission:\n" + brief.mission.map { "- \($0)" }.joined(separator: "\n") + "\n"
        payload += "Alerts:\n" + brief.alerts.map { "- \($0)" }.joined(separator: "\n") + "\n"
        if let recommendation = brief.recommendation {
            payload += "Recommendation:\n- \(recommendation)\n"
        }
        payload += "\n---\nTimeGuardRef: \(ref.id)\n"

        storageByID[ref.id] = payload
        refsByTitle[title] = ref
        return ref
    }

    public func fetchNote(noteRef: NoteRef) async throws -> NoteRecord? {
        guard let body = storageByID[noteRef.id] else { return nil }
        return NoteRecord(ref: noteRef, body: body)
    }
}

public protocol ShortcutRunner: Sendable {
    func run(named shortcutName: String, payload: Data) async throws -> Data
}

public enum NotesClientError: Error, Sendable {
    case decodingFailure
}

public final class ShortcutsNotesClient: @unchecked Sendable, NotesClient {
    public struct Configuration: Sendable {
        public var createProjectShortcutName: String
        public var appendUpdateShortcutName: String
        public var writeDailyBriefShortcutName: String
        public var fetchNoteShortcutName: String

        public init(
            createProjectShortcutName: String = "create-project",
            appendUpdateShortcutName: String = "append-update",
            writeDailyBriefShortcutName: String = "daily-brief-to-notes",
            fetchNoteShortcutName: String = "fetch-note"
        ) {
            self.createProjectShortcutName = createProjectShortcutName
            self.appendUpdateShortcutName = appendUpdateShortcutName
            self.writeDailyBriefShortcutName = writeDailyBriefShortcutName
            self.fetchNoteShortcutName = fetchNoteShortcutName
        }
    }

    private struct CreateRequest: Codable {
        var ref: NoteRef
        var body: String
    }

    private struct AppendRequest: Codable {
        var ref: NoteRef
        var update: String
    }

    private struct BriefRequest: Codable {
        var ref: NoteRef
        var body: String
    }

    private struct FetchRequest: Codable {
        var ref: NoteRef
    }

    public struct FetchResponse: Codable, Sendable {
        public var ref: NoteRef
        public var body: String
    }

    private let runner: ShortcutRunner
    private let config: Configuration


    public init(runner: ShortcutRunner, config: Configuration = Configuration()) {
        self.runner = runner
        self.config = config
    }

    public func createProjectNote(for project: Project, milestones: [String], links: [String]) async throws -> NoteRef {
        let ref = NoteRef(id: project.id.uuidString, title: project.name)
        var body = ProjectTemplate.render(project, milestones: milestones, links: links)
        body += "\n\n---\nTimeGuardRef: \(ref.id)\n"
        let encoder = JSONEncoder()
        let payload = try encoder.encode(CreateRequest(ref: ref, body: body))
        _ = try await runner.run(named: config.createProjectShortcutName, payload: payload)
        return ref
    }

    public func appendProjectUpdate(noteRef: NoteRef, update: String) async throws {
        let encoder = JSONEncoder()
        let payload = try encoder.encode(AppendRequest(ref: noteRef, update: update))
        _ = try await runner.run(named: config.appendUpdateShortcutName, payload: payload)
    }

    public func createDailyBriefNote(_ brief: DailyBrief) async throws -> NoteRef {
        let date = DateFormatter.iso8601Date.string(from: brief.date)
        let ref = NoteRef(id: "daily-brief-\(date)", title: "Daily Brief \(date)")
        var body = "Daily Brief: \(date)\n"
        body += "Mission:\n" + brief.mission.map { "- \($0)" }.joined(separator: "\n") + "\n"
        body += "Alerts:\n" + brief.alerts.map { "- \($0)" }.joined(separator: "\n") + "\n"
        if let recommendation = brief.recommendation {
            body += "Recommendation:\n- \(recommendation)\n"
        }
        body += "\n---\nTimeGuardRef: \(ref.id)\n"
        let encoder = JSONEncoder()
        let payload = try encoder.encode(BriefRequest(ref: ref, body: body))
        _ = try await runner.run(named: config.writeDailyBriefShortcutName, payload: payload)
        return ref
    }

    public func fetchNote(noteRef: NoteRef) async throws -> NoteRecord? {
        let encoder = JSONEncoder()
        let payload = try encoder.encode(FetchRequest(ref: noteRef))
        let output = try await runner.run(named: config.fetchNoteShortcutName, payload: payload)
        guard !output.isEmpty else { return nil }
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(FetchResponse.self, from: output)
        return NoteRecord(ref: decoded.ref, body: decoded.body)
    }
}

private extension DateFormatter {
    static let iso8601Date: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static let iso8601DateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter
    }()
}
