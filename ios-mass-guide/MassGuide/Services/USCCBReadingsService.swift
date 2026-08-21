import Foundation

/// Fetches the citations (book/chapter/verse references only — never USCCB's
/// copyrighted NABRE translation text) for a given Sunday's readings from
/// USCCB's public daily-readings page, e.g.
/// https://bible.usccb.org/bible/readings/082326.cfm for August 23, 2026.
///
/// USCCB doesn't publish a stable JSON API for this, so this parses their
/// HTML page as plain text, looking for each reading's label ("Reading 1",
/// "Responsorial Psalm", "Reading 2", "Gospel", ...) followed by a citation
/// that looks like "Book Chapter:Verse-Verse". This is best-effort: if USCCB
/// changes their page markup, parsing may need updating — that's why the app
/// also keeps a bundled seed + local cache as fallbacks (see LectionaryStore).
enum USCCBReadingsService {

    enum ServiceError: Error {
        case badURL
        case noCitationsFound
    }

    private static let labelPatterns: [(label: String, variants: [String])] = [
        ("Reading 1", ["Reading 1", "Reading I", "First Reading"]),
        ("Responsorial Psalm", ["Responsorial Psalm"]),
        ("Reading 2", ["Reading 2", "Reading II", "Second Reading"]),
        ("Alleluia", ["Alleluia", "Gospel Acclamation"]),
        ("Gospel", ["Gospel"]),
    ]

    /// A citation-shaped token, e.g. "Isaiah 22:19-23" or "1 Cor 12:31-13:13" or "Ps 138:1-2, 2-3, 6, 8".
    private static let citationRegex = try! NSRegularExpression(
        pattern: #"([1-4]?\s?[A-Z][a-zA-Z.]+)\s+(\d+:\d+(?:[a-z]?)(?:[-–—,]\s?\d*:?\d+[a-z]?)*)"#
    )

    static func fetchCitations(usccbDateKey: String) async throws -> SundayReadingSet {
        guard let url = URL(string: "https://bible.usccb.org/bible/readings/\(usccbDateKey).cfm") else {
            throw ServiceError.badURL
        }
        var request = URLRequest(url: url)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MassGuide/1.0",
            forHTTPHeaderField: "User-Agent"
        )
        let (data, _) = try await URLSession.shared.data(for: request)
        guard let html = String(data: data, encoding: .utf8) else {
            throw ServiceError.noCitationsFound
        }

        let title = extractTitle(from: html) ?? "Sunday Readings"
        let plain = plainText(from: html)
        var found: [ReadingCitation] = []

        for (canonicalLabel, variants) in labelPatterns {
            for variant in variants {
                guard let labelRange = plain.range(of: variant) else { continue }
                let searchStart = labelRange.upperBound
                let searchEnd = plain.index(searchStart, offsetBy: 200, limitedBy: plain.endIndex) ?? plain.endIndex
                let window = String(plain[searchStart..<searchEnd])
                if let citation = firstCitation(in: window) {
                    found.append(ReadingCitation(label: canonicalLabel, citation: citation))
                    break
                }
            }
        }

        guard !found.isEmpty else { throw ServiceError.noCitationsFound }

        return SundayReadingSet(
            usccbDateKey: usccbDateKey,
            sundayName: title,
            cycle: "",
            readings: found,
            source: .liveFetch
        )
    }

    private static func firstCitation(in text: String) -> String? {
        let ns = text as NSString
        guard let match = citationRegex.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else {
            return nil
        }
        return ns.substring(with: match.range).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func extractTitle(from html: String) -> String? {
        guard let range = html.range(of: "<title>"), let end = html.range(of: "</title>") else { return nil }
        let raw = String(html[range.upperBound..<end.lowerBound])
        let cleaned = raw
            .replacingOccurrences(of: "| USCCB", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? nil : cleaned
    }

    /// Strips tags/scripts/styles and decodes the handful of entities that show up in citations.
    private static func plainText(from html: String) -> String {
        var s = html
        for tag in ["script", "style"] {
            while let open = s.range(of: "<\(tag)", options: .caseInsensitive),
                  let close = s.range(of: "</\(tag)>", options: .caseInsensitive, range: open.upperBound..<s.endIndex) {
                s.removeSubrange(open.lowerBound..<close.upperBound)
            }
        }
        s = s.replacingOccurrences(of: "<", with: " <")
        while let tagStart = s.range(of: "<"), let tagEnd = s.range(of: ">", range: tagStart.upperBound..<s.endIndex) {
            s.removeSubrange(tagStart.lowerBound..<tagEnd.upperBound)
        }
        let entities: [String: String] = [
            "&nbsp;": " ", "&amp;": "&", "&ndash;": "–", "&mdash;": "—",
            "&lt;": "<", "&gt;": ">", "&quot;": "\"", "&#39;": "'",
        ]
        for (entity, replacement) in entities {
            s = s.replacingOccurrences(of: entity, with: replacement)
        }
        return s
    }
}
