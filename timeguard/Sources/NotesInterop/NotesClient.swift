import CoreModels
import Foundation
import Templates

public protocol NotesClient: Sendable {
    func createProjectNote(for project: Project, milestones: [String], links: [String]) throws -> String
    func appendProjectUpdate(projectName: String, update: String) throws
    func createDailyBriefNote(_ brief: DailyBrief) throws
    func fetchNote(named: String) -> String?
}

public final class InMemoryNotesClient: @unchecked Sendable, NotesClient {
    private var storage: [String: String]
    private let lock = NSLock()

    public init(seed: [String: String] = [:]) {
        self.storage = seed
    }

    public func createProjectNote(for project: Project, milestones: [String], links: [String]) throws -> String {
        let body = ProjectTemplate.render(project, milestones: milestones, links: links)
        lock.lock()
        storage[project.name] = body
        lock.unlock()
        return body
    }

    public func appendProjectUpdate(projectName: String, update: String) throws {
        let date = DateFormatter.iso8601DateTime.string(from: Date())
        let line = "\n- \(date) -> \(update)"
        lock.lock()
        let original = storage[projectName] ?? "Project: \(projectName)\nDecision Log:"
        storage[projectName] = original + line
        lock.unlock()
    }

    public func createDailyBriefNote(_ brief: DailyBrief) throws {
        let date = DateFormatter.iso8601Date.string(from: brief.date)
        var payload = "Daily Brief: \(date)\n"
        payload += "Mission:\n" + brief.mission.map { "- \($0)" }.joined(separator: "\n") + "\n"
        payload += "Alerts:\n" + brief.alerts.map { "- \($0)" }.joined(separator: "\n") + "\n"
        if let recommendation = brief.recommendation {
            payload += "Recommendation:\n- \(recommendation)\n"
        }

        lock.lock()
        storage["Daily Brief \(date)"] = payload
        lock.unlock()
    }

    public func fetchNote(named: String) -> String? {
        lock.lock()
        defer { lock.unlock() }
        return storage[named]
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
