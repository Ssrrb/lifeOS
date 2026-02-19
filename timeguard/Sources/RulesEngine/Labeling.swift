import CoreModels
import Foundation

public enum LabelingRules {
    public static let focusPrefix = "FOCUS —"
    public static let practicePrefix = "PRACTICE —"
    public static let reviewPrefix = "REVIEW —"
    public static let commitmentPrefix = "COMMITMENT —"

    public static func detectType(for title: String) -> EventBlockType {
        if title.hasPrefix(focusPrefix) { return .focus }
        if title.hasPrefix(practicePrefix) { return .practice }
        if title.hasPrefix(reviewPrefix) { return .review }
        if title.hasPrefix(commitmentPrefix) { return .commitment }
        if looksLikeMeeting(title: title) { return .meeting }
        return .other
    }

    public static func parsePracticeDomain(from title: String) -> String? {
        guard title.hasPrefix(practicePrefix) else { return nil }
        let trimmed = title.replacingOccurrences(of: practicePrefix, with: "").trimmingCharacters(in: .whitespaces)
        let chunks = trimmed.components(separatedBy: " — ")
        return chunks.first?.trimmingCharacters(in: .whitespaces)
    }

    private static func looksLikeMeeting(title: String) -> Bool {
        let normalized = title.lowercased()
        return normalized.contains("meeting") || normalized.contains("sync") || normalized.contains("1:1")
    }
}
