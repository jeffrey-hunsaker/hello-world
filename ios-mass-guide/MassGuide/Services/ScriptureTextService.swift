import Foundation

/// Fetches the actual verse text for a citation from bible-api.com, a free,
/// no-key-required API that serves several public-domain translations
/// (World English Bible, King James Version, American Standard Version,
/// Bible in Basic English). These are NOT the NABRE translation used at
/// Mass, so wording will differ from what the lector actually proclaims —
/// the app surfaces that caveat in the UI rather than hiding it.
enum ScriptureTextService {

    enum ServiceError: Error {
        case badURL
        case emptyResponse
    }

    private struct APIResponse: Decodable {
        let reference: String
        let text: String
        let translation_name: String?
    }

    static func fetchText(citation: String, translation: BibleTranslation) async throws -> ReadingText {
        let query = apiQuery(for: citation)
        var comps = URLComponents(string: "https://bible-api.com/\(query)")
        comps?.queryItems = [URLQueryItem(name: "translation", value: translation.rawValue)]
        guard let url = comps?.url else { throw ServiceError.badURL }

        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(APIResponse.self, from: data)
        let text = decoded.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw ServiceError.emptyResponse }

        return ReadingText(
            citation: citation,
            translationCode: translation.rawValue,
            translationName: decoded.translation_name ?? translation.displayName,
            text: text
        )
    }

    /// Lectionary citations often list selected, non-contiguous verses
    /// (e.g. "Psalm 138:1-2, 2-3, 6, 8"), which bible-api.com can't express.
    /// We collapse those to a single contiguous range spanning the first
    /// through last verse mentioned, and note in the UI that a few extra
    /// verses may appear beyond what's proclaimed at Mass.
    static func apiQuery(for citation: String) -> String {
        let normalized = citation
            .replacingOccurrences(of: "–", with: "-")
            .replacingOccurrences(of: "—", with: "-")

        guard let colonRange = normalized.range(of: ":") else {
            return normalized.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? normalized
        }

        let bookAndChapter = normalized[..<colonRange.lowerBound] // e.g. "Isaiah 22"
        let versesPart = normalized[colonRange.upperBound...]     // e.g. "19-23" or "1-2, 2-3, 6, 8"

        let numbers = versesPart.split(whereSeparator: { !$0.isNumber })
            .compactMap { Int($0) }
        guard let first = numbers.first, let last = numbers.last, last >= first else {
            return normalized.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? normalized
        }

        let range = first == last ? "\(first)" : "\(first)-\(last)"
        let result = "\(bookAndChapter):\(range)"
        return result.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? result
    }
}
