import Foundation

/// A single Scripture citation, e.g. "Isaiah 22:19-23".
struct ReadingCitation: Codable, Hashable {
    let label: String       // "Reading 1", "Responsorial Psalm", "Reading 2", "Gospel", "Alleluia Verse"
    let citation: String    // human-readable citation as printed in the Lectionary
}

/// The full set of citations for one Sunday/solemnity, keyed by USCCB date key (MMDDYY).
struct SundayReadingSet: Codable {
    let usccbDateKey: String
    let sundayName: String
    let cycle: String
    let readings: [ReadingCitation]
    /// Where this data came from, shown in the UI so the user knows how much to trust it.
    let source: ReadingSource
}

enum ReadingSource: String, Codable {
    case bundledSeed = "Bundled (verify against usccb.org)"
    case liveFetch = "Fetched from bible.usccb.org"
    case cache = "Cached from a previous fetch"
}

/// Full text of one reading in a chosen public-domain translation.
struct ReadingText: Codable, Hashable {
    let citation: String
    let translationCode: String
    let translationName: String
    let text: String
}

enum BibleTranslation: String, CaseIterable, Identifiable, Hashable {
    case web = "web"   // World English Bible
    case kjv = "kjv"   // King James Version
    case asv = "asv"   // American Standard Version
    case bbe = "bbe"   // Bible in Basic English

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .web: return "World English Bible (public domain)"
        case .kjv: return "King James Version (public domain)"
        case .asv: return "American Standard Version (public domain)"
        case .bbe: return "Bible in Basic English (public domain)"
        }
    }
}
