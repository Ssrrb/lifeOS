import CoreModels
import Foundation

public enum ProjectTemplate {
    public static func render(_ project: Project, milestones: [String] = [], links: [String] = []) -> String {
        let actions = project.nextActions.isEmpty ? "- (add next action)" : project.nextActions.map { "- \($0)" }.joined(separator: "\n")
        let milestoneLines = milestones.isEmpty ? "- (optional)" : milestones.map { "- \($0)" }.joined(separator: "\n")
        let linkLines = links.isEmpty ? "- (add references)" : links.map { "- \($0)" }.joined(separator: "\n")

        return """
        Project: \(project.name)
        Domain: \(project.domain)
        Purpose: \(project.purpose)
        Definition of Done: \(project.definitionOfDone)
        Next 3 Actions:
        \(actions)
        Milestones:
        \(milestoneLines)
        Cadence: \(project.cadence)
        Links:
        \(linkLines)
        Decision Log:
        - \(DateFormatter.iso8601Date.string(from: Date())) -> Project created -> Seeded from onboarding
        """
    }
}

private extension DateFormatter {
    static let iso8601Date: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
