//
//  Speech.swift
//  OpenParliament
//

import Foundation

/// One intervention on the floor. `billID` is nil for interventions that are
/// not tied to a bill — zero hour, calling attention, special mentions.
struct Speech: Identifiable, Hashable {
    let id: String
    let mpID: String
    let billID: String?
    let topic: String
    let date: Date
    let durationMinutes: Int
    let excerpt: String

    /// The procedural device the intervention was made under. Topics for
    /// interventions outside a bill debate are recorded as
    /// "Zero hour — hospital tariff disclosure", so the kind is read from the
    /// text before the dash.
    var kind: SpeechKind {
        if billID != nil { return .billDebate }
        guard let prefix = topicParts.prefix else { return .other }
        return SpeechKind.allCases.first { $0.matches(prefix) } ?? .other
    }

    /// The topic without its procedural prefix: "hospital tariff disclosure".
    var headline: String {
        guard kind != .billDebate, kind != .other else { return topic }
        let rest = topicParts.rest
        return rest.prefix(1).uppercased() + rest.dropFirst()
    }

    private var topicParts: (prefix: String?, rest: String) {
        guard let range = topic.range(of: " — ") else { return (nil, topic) }
        return (String(topic[..<range.lowerBound]), String(topic[range.upperBound...]))
    }

    /// Searchable text for free-text matching.
    func matches(_ term: String) -> Bool {
        topic.localizedCaseInsensitiveContains(term)
            || excerpt.localizedCaseInsensitiveContains(term)
    }
}

/// Procedural devices through which a member speaks on the floor.
enum SpeechKind: String, CaseIterable, Hashable, Identifiable {
    case billDebate = "Bill debate"
    case zeroHour = "Zero hour"
    case callingAttention = "Calling attention"
    case specialMention = "Special mention"
    case shortDuration = "Short duration discussion"
    case motionOfThanks = "Motion of thanks"
    case budgetDiscussion = "Budget discussion"
    case questionHour = "Question hour"
    case maidenSpeech = "Maiden speech"
    case other = "Other"

    var id: String { rawValue }

    fileprivate func matches(_ prefix: String) -> Bool {
        prefix.caseInsensitiveCompare(rawValue) == .orderedSame
    }

    /// One-line explanation for the speech screen and the glossary.
    var explanation: String {
        switch self {
        case .billDebate:
            "Spoken during the consideration of a bill — at introduction, on a committee report or at passage."
        case .zeroHour:
            "The hour after Question Hour, when members raise urgent matters without the usual notice period."
        case .callingAttention:
            "A notice that draws a minister's attention to an urgent matter of public importance and asks for a statement."
        case .specialMention:
            "A short matter of public importance read out with the Chair's permission, mainly in the Rajya Sabha."
        case .shortDuration:
            "A discussion on an urgent matter of public importance that ends without a formal motion or vote."
        case .motionOfThanks:
            "The debate on the President's address at the start of the Budget session."
        case .budgetDiscussion:
            "The general discussion on the Union Budget, before demands for grants are taken up."
        case .questionHour:
            "A supplementary question put to a minister during Question Hour."
        case .maidenSpeech:
            "A member's first speech on the floor of the House."
        case .other:
            "An intervention made under another rule of procedure."
        }
    }
}
