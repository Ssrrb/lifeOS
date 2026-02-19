import CoreModels
import Foundation
import RulesEngine

public struct CalendarIngestor {
    public init() {}

    public func normalize(events: [CalendarEvent], guardrails: GuardrailsProfile) -> NormalizedTimeline {
        let sorted = events.sorted { $0.start < $1.start }

        let normalized = sorted.map { event -> NormalizedEvent in
            let type = LabelingRules.detectType(for: event.title)
            return NormalizedEvent(
                id: event.id,
                title: event.title,
                start: event.start,
                end: event.end,
                type: type,
                blocksScheduling: blocksScheduling(type: type),
                practiceDomain: LabelingRules.parsePracticeDomain(from: event.title)
            )
        }

        var buffers: [NormalizedEvent] = []
        for event in sorted where shouldCreateBuffer(for: event.title) {
            let transitionMinutes = event.location == nil ? guardrails.transitionBufferMinutes : guardrails.travelBufferMinutes
            guard transitionMinutes > 0 else { continue }

            let before = NormalizedEvent(
                id: UUID(),
                title: "BUFFER — Before \(event.title)",
                start: event.start.addingTimeInterval(TimeInterval(-transitionMinutes * 60)),
                end: event.start,
                type: .buffer,
                blocksScheduling: true
            )
            let after = NormalizedEvent(
                id: UUID(),
                title: "BUFFER — After \(event.title)",
                start: event.end,
                end: event.end.addingTimeInterval(TimeInterval(transitionMinutes * 60)),
                type: .buffer,
                blocksScheduling: true
            )
            buffers.append(before)
            buffers.append(after)
        }

        return NormalizedTimeline(events: normalized, buffers: buffers)
    }

    private func shouldCreateBuffer(for title: String) -> Bool {
        let type = LabelingRules.detectType(for: title)
        return type == .meeting || type == .commitment
    }

    private func blocksScheduling(type: EventBlockType) -> Bool {
        switch type {
        case .focus, .practice, .review, .commitment, .buffer:
            return true
        case .meeting, .other:
            return false
        }
    }
}
