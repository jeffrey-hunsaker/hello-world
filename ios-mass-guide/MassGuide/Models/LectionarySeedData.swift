import Foundation

/// A small set of hand-verified Sunday reading citations, used as an offline
/// fallback / cache primer. This is NOT a complete Lectionary — the app's
/// primary source is a live fetch of the citations from USCCB's daily
/// readings page (see USCCBReadingsService), which works for any Sunday,
/// current or future. These seed entries just make the app show something
/// useful the very first time it runs with no network connection, and were
/// checked against usccb.org at the time this app was written.
///
/// To extend this list yourself: look up the Sunday at
/// https://bible.usccb.org/bible/readings/MMDDYY.cfm and add an entry below.
enum LectionarySeedData {
    static let sundays: [SundayReadingSet] = [
        SundayReadingSet(
            usccbDateKey: "082326",
            sundayName: "Twenty-First Sunday in Ordinary Time",
            cycle: "A",
            readings: [
                ReadingCitation(label: "Reading 1", citation: "Isaiah 22:19-23"),
                ReadingCitation(label: "Responsorial Psalm", citation: "Psalm 138:1-2, 2-3, 6, 8"),
                ReadingCitation(label: "Reading 2", citation: "Romans 11:33-36"),
                ReadingCitation(label: "Gospel", citation: "Matthew 16:13-20"),
            ],
            source: .bundledSeed
        ),
        SundayReadingSet(
            usccbDateKey: "083026",
            sundayName: "Twenty-Second Sunday in Ordinary Time",
            cycle: "A",
            readings: [
                ReadingCitation(label: "Reading 1", citation: "Jeremiah 20:7-9"),
                ReadingCitation(label: "Responsorial Psalm", citation: "Psalm 63:2, 3-4, 5-6, 8-9"),
                ReadingCitation(label: "Reading 2", citation: "Romans 12:1-2"),
                ReadingCitation(label: "Gospel", citation: "Matthew 16:21-27"),
            ],
            source: .bundledSeed
        ),
        SundayReadingSet(
            usccbDateKey: "091326",
            sundayName: "Twenty-Fourth Sunday in Ordinary Time",
            cycle: "A",
            readings: [
                ReadingCitation(label: "Reading 1", citation: "Sirach 27:30–28:7"),
                ReadingCitation(label: "Responsorial Psalm", citation: "Psalm 103:1-2, 3-4, 9-10, 11-12"),
                ReadingCitation(label: "Reading 2", citation: "Romans 14:7-9"),
                ReadingCitation(label: "Gospel", citation: "Matthew 18:21-35"),
            ],
            source: .bundledSeed
        ),
    ]

    static func find(usccbDateKey: String) -> SundayReadingSet? {
        sundays.first { $0.usccbDateKey == usccbDateKey }
    }
}
