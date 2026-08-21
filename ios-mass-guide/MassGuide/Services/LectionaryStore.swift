import Foundation

/// Single point of access for "what are the readings for this Sunday."
/// Order of preference: on-disk cache (from a prior successful live fetch)
/// → live fetch from USCCB → bundled seed data → nothing (UI shows an
/// explanatory empty state instead of guessing).
@MainActor
final class LectionaryStore: ObservableObject {

    static let shared = LectionaryStore()

    @Published private(set) var citationCache: [String: SundayReadingSet] = [:]
    @Published private(set) var textCache: [String: ReadingText] = [:]

    private let cacheURL: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("lectionary-cache.json")
    }()

    private init() {
        loadCacheFromDisk()
    }

    // MARK: - Citations

    func readings(for sunday: LiturgicalSunday) async -> SundayReadingSet? {
        let key = sunday.usccbDateKey

        if let cached = citationCache[key] {
            return cached
        }

        if let live = try? await USCCBReadingsService.fetchCitations(usccbDateKey: key) {
            let merged = SundayReadingSet(
                usccbDateKey: key, sundayName: sunday.name,
                cycle: sunday.cycle.rawValue, readings: live.readings, source: .liveFetch
            )
            citationCache[key] = merged
            persistCacheToDisk()
            return merged
        }

        if let seed = LectionarySeedData.find(usccbDateKey: key) {
            return seed
        }

        return nil
    }

    // MARK: - Verse text

    func text(for citation: String, translation: BibleTranslation) async -> ReadingText? {
        let cacheKey = "\(translation.rawValue)|\(citation)"
        if let cached = textCache[cacheKey] { return cached }
        guard let fetched = try? await ScriptureTextService.fetchText(citation: citation, translation: translation) else {
            return nil
        }
        textCache[cacheKey] = fetched
        persistCacheToDisk()
        return fetched
    }

    // MARK: - Persistence

    private struct DiskCache: Codable {
        var citations: [String: SundayReadingSet]
        var texts: [String: ReadingText]
    }

    private func persistCacheToDisk() {
        let disk = DiskCache(citations: citationCache, texts: textCache)
        guard let data = try? JSONEncoder().encode(disk) else { return }
        try? data.write(to: cacheURL, options: .atomic)
    }

    private func loadCacheFromDisk() {
        guard let data = try? Data(contentsOf: cacheURL),
              let disk = try? JSONDecoder().decode(DiskCache.self, from: data) else { return }
        citationCache = disk.citations
        textCache = disk.texts
    }
}
