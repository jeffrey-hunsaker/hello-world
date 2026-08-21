import Foundation

/// Computes Roman Rite (Ordinary Form, USA calendar) liturgical dates and
/// identifies the current Sunday: its season, Lectionary cycle, and name.
///
/// All the date math below (Easter, Advent, Ordinary Time week numbering)
/// follows the standard Roman Calendar rules. Two things are genuinely
/// regional and are exposed as settings rather than hard-coded:
///   - Whether Ascension is kept on Thursday or transferred to the following Sunday.
///   - Corpus Christi and Epiphany are always treated as transferred to Sunday,
///     which is the near-universal US practice.
enum LiturgicalSeason: String, Codable {
    case advent = "Advent"
    case christmas = "Christmas"
    case ordinaryTime = "Ordinary Time"
    case lent = "Lent"
    case triduum = "Easter Triduum"
    case easter = "Easter"
}

enum SundayCycle: String, Codable {
    case a = "A"
    case b = "B"
    case c = "C"
}

struct LiturgicalSunday: Identifiable {
    var id: String { ISO8601DateFormatter().string(from: date) }
    let date: Date
    let name: String
    let season: LiturgicalSeason
    let cycle: SundayCycle
    /// Ordinary Time week number (1-34), nil outside Ordinary Time.
    let ordinaryWeek: Int?
    /// True for solemnities that replace a numbered Ordinary Time Sunday
    /// (Trinity Sunday, Corpus Christi, Christ the King, Holy Family, etc.)
    let isSolemnity: Bool

    /// Filename-style key USCCB uses for its daily readings pages: MMDDYY.
    var usccbDateKey: String {
        let df = DateFormatter()
        df.dateFormat = "MMddyy"
        df.timeZone = TimeZone(identifier: "UTC")
        return df.string(from: date)
    }
}

enum LiturgicalCalendar {

    static var calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    /// Whether Ascension is observed on Sunday (7th Sunday of Easter) rather
    /// than the preceding Thursday. Most US provinces now do this; adjust in Settings.
    static var ascensionTransferredToSunday: Bool = true

    private static func date(year: Int, month: Int, day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private static func addDays(_ n: Int, to d: Date) -> Date {
        calendar.date(byAdding: .day, value: n, to: d)!
    }

    private static func startOfDay(_ d: Date) -> Date {
        calendar.startOfDay(for: d)
    }

    // MARK: - Easter (Anonymous Gregorian algorithm)

    static func easterSunday(year: Int) -> Date {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return date(year: year, month: month, day: day)
    }

    /// First Sunday of Advent for the given calendar year (i.e. the Advent
    /// that begins the liturgical year running from that year's late-Nov/Dec
    /// into the following calendar year).
    static func adventSunday(year: Int) -> Date {
        let christmas = date(year: year, month: 12, day: 25)
        let weekday = calendar.component(.weekday, from: christmas) // 1 = Sunday
        let sundayOnOrBeforeChristmas = addDays(-(weekday - 1), to: christmas)
        return addDays(-21, to: sundayOnOrBeforeChristmas)
    }

    /// The calendar year in which the liturgical year *containing* `date` began Advent.
    static func adventYear(containing date: Date) -> Int {
        let y = calendar.component(.year, from: date)
        let thisYearsAdvent = adventSunday(year: y)
        return startOfDay(date) >= startOfDay(thisYearsAdvent) ? y : y - 1
    }

    /// Sunday Lectionary cycle (A/B/C) in effect for `date`.
    static func sundayCycle(for date: Date) -> SundayCycle {
        let y = adventYear(containing: date)
        switch ((y % 3) + 3) % 3 {
        case 0: return .a
        case 1: return .b
        default: return .c
        }
    }

    // MARK: - Key fixed points of the liturgical year containing `date`

    private struct YearKeyDates {
        let adventStart: Date       // 1st Sunday of Advent that opened this liturgical year
        let christmas: Date
        let epiphany: Date          // Sunday between Jan 2-8
        let baptismOfLord: Date
        let ashWednesday: Date
        let easter: Date
        let pentecost: Date
        let trinitySunday: Date
        let corpusChristi: Date
        let nextAdventStart: Date   // 1st Sunday of Advent that closes this liturgical year
        let christTheKing: Date
        let holyFamily: Date
    }

    private static func keyDates(containing date: Date) -> YearKeyDates {
        let advY = adventYear(containing: date)
        let adventStart = adventSunday(year: advY)
        let nextAdventStart = adventSunday(year: advY + 1)
        let christmasCalYear = advY
        let christmas = self.date(year: christmasCalYear, month: 12, day: 25)

        // Holy Family: Sunday within the Christmas octave, or Dec 30 if Christmas is a Sunday.
        let christmasWeekday = calendar.component(.weekday, from: christmas)
        let holyFamily: Date
        if christmasWeekday == 1 {
            holyFamily = date(year: christmasCalYear, month: 12, day: 30)
        } else {
            let daysToNextSunday = (8 - christmasWeekday) % 7
            holyFamily = addDays(daysToNextSunday == 0 ? 7 : daysToNextSunday, to: christmas)
        }

        // Epiphany: Sunday falling between Jan 2 and Jan 8 (US).
        let epiphanyYear = christmasCalYear + 1
        var epiphany = date(year: epiphanyYear, month: 1, day: 2)
        while calendar.component(.weekday, from: epiphany) != 1 {
            epiphany = addDays(1, to: epiphany)
        }

        // Baptism of the Lord: Sunday after Epiphany, unless Epiphany falls on
        // Jan 7 or 8, in which case Baptism moves to the following Monday.
        let epiphanyDay = calendar.component(.day, from: epiphany)
        let baptismOfLord: Date
        if epiphanyDay >= 7 {
            baptismOfLord = addDays(1, to: epiphany)
        } else {
            baptismOfLord = addDays(7, to: epiphany)
        }

        let easter = easterSunday(year: epiphanyYear)
        let ashWednesday = addDays(-46, to: easter)
        let pentecost = addDays(49, to: easter)
        let trinitySunday = addDays(7, to: pentecost)
        let corpusChristi = addDays(14, to: pentecost)
        let christTheKing = addDays(-7, to: nextAdventStart)

        return YearKeyDates(
            adventStart: adventStart, christmas: christmas, epiphany: epiphany,
            baptismOfLord: baptismOfLord, ashWednesday: ashWednesday, easter: easter,
            pentecost: pentecost, trinitySunday: trinitySunday, corpusChristi: corpusChristi,
            nextAdventStart: nextAdventStart, christTheKing: christTheKing, holyFamily: holyFamily
        )
    }

    // MARK: - Public: describe the Sunday that `date` falls on (or nearest upcoming Sunday)

    /// Rolls `date` forward to the next Sunday if it isn't already one.
    static func onOrNextSunday(_ date: Date) -> Date {
        let d = startOfDay(date)
        let weekday = calendar.component(.weekday, from: d)
        if weekday == 1 { return d }
        return addDays(8 - weekday, to: d)
    }

    /// Rolls `date` back to the previous Sunday if it isn't already one.
    private static func onOrPreviousSunday(_ date: Date) -> Date {
        let d = startOfDay(date)
        let weekday = calendar.component(.weekday, from: d)
        return addDays(-(weekday - 1), to: d)
    }

    static func describe(sunday rawDate: Date) -> LiturgicalSunday {
        let sunday = startOfDay(onOrNextSunday(rawDate))
        let cycle = sundayCycle(for: sunday)
        let k = keyDates(containing: sunday)

        func weeksBetween(_ a: Date, _ b: Date) -> Int {
            calendar.dateComponents([.day], from: a, to: b).day! / 7
        }

        // Advent
        if sunday >= k.adventStart && sunday < k.christmas {
            let n = weeksBetween(k.adventStart, sunday) + 1
            return LiturgicalSunday(date: sunday, name: ordinal(n) + " Sunday of Advent",
                                     season: .advent, cycle: cycle, ordinaryWeek: nil, isSolemnity: false)
        }

        // Christmas season (Christmas Day through Baptism of the Lord)
        if sunday >= k.christmas && sunday <= k.baptismOfLord {
            if sunday == k.holyFamily {
                return LiturgicalSunday(date: sunday, name: "The Holy Family of Jesus, Mary, and Joseph",
                                         season: .christmas, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            if sunday == k.epiphany {
                return LiturgicalSunday(date: sunday, name: "The Epiphany of the Lord",
                                         season: .christmas, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            if sunday == k.baptismOfLord {
                return LiturgicalSunday(date: sunday, name: "The Baptism of the Lord",
                                         season: .christmas, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            return LiturgicalSunday(date: sunday, name: "Christmas Season",
                                     season: .christmas, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
        }

        // Lent
        if sunday > k.ashWednesday && sunday < k.easter {
            if addDays(7, to: sunday) == k.easter {
                return LiturgicalSunday(date: sunday, name: "Palm Sunday of the Passion of the Lord",
                                         season: .lent, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            let n = weeksBetween(k.ashWednesday, sunday) + 1
            return LiturgicalSunday(date: sunday, name: ordinal(n) + " Sunday of Lent",
                                     season: .lent, cycle: cycle, ordinaryWeek: nil, isSolemnity: false)
        }

        // Easter season
        let easterEnd = k.pentecost
        if sunday >= k.easter && sunday <= easterEnd {
            if sunday == k.easter {
                return LiturgicalSunday(date: sunday, name: "Easter Sunday of the Resurrection of the Lord",
                                         season: .easter, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            if sunday == k.pentecost {
                return LiturgicalSunday(date: sunday, name: "Pentecost Sunday",
                                         season: .easter, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            if ascensionTransferredToSunday, addDays(-7, to: easterEnd) == sunday {
                return LiturgicalSunday(date: sunday, name: "The Ascension of the Lord",
                                         season: .easter, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
            }
            let n = weeksBetween(k.easter, sunday) + 1
            return LiturgicalSunday(date: sunday, name: ordinal(n) + " Sunday of Easter",
                                     season: .easter, cycle: cycle, ordinaryWeek: nil, isSolemnity: false)
        }

        // After Pentecost: Trinity Sunday, Corpus Christi, then back to Ordinary Time.
        if sunday == k.trinitySunday {
            return LiturgicalSunday(date: sunday, name: "The Most Holy Trinity",
                                     season: .ordinaryTime, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
        }
        if sunday == k.corpusChristi {
            return LiturgicalSunday(date: sunday, name: "The Most Holy Body and Blood of Christ (Corpus Christi)",
                                     season: .ordinaryTime, cycle: cycle, ordinaryWeek: nil, isSolemnity: true)
        }
        if sunday == k.christTheKing {
            return LiturgicalSunday(date: sunday, name: "Our Lord Jesus Christ, King of the Universe",
                                     season: .ordinaryTime, cycle: cycle, ordinaryWeek: 34, isSolemnity: true)
        }

        // Ordinary Time week number: before Lent counts forward from Baptism
        // of the Lord; after Pentecost counts backward from Christ the King (34).
        let week: Int
        if sunday < k.ashWednesday {
            // Normally Baptism of the Lord is itself a Sunday. In years where
            // Epiphany falls on Jan 7 or 8, Baptism moves to the following
            // Monday, so anchor on the Sunday before it (Epiphany) instead —
            // otherwise the first Sunday after gets mislabeled "1st" instead
            // of the correct "2nd" Sunday in Ordinary Time.
            let anchor = onOrPreviousSunday(k.baptismOfLord)
            week = weeksBetween(anchor, sunday) + 1
        } else {
            let weeksBeforeKing = weeksBetween(sunday, k.christTheKing)
            week = 34 - weeksBeforeKing
        }
        return LiturgicalSunday(date: sunday, name: ordinal(week) + " Sunday in Ordinary Time",
                                 season: .ordinaryTime, cycle: cycle, ordinaryWeek: week, isSolemnity: false)
    }

    /// The next several upcoming Sundays starting today (today included if it is a Sunday).
    static func upcomingSundays(from referenceDate: Date = Date(), count: Int) -> [LiturgicalSunday] {
        var result: [LiturgicalSunday] = []
        var cursor = onOrNextSunday(referenceDate)
        for _ in 0..<count {
            result.append(describe(sunday: cursor))
            cursor = addDays(7, to: cursor)
        }
        return result
    }

    private static func ordinal(_ n: Int) -> String {
        let suffix: String
        let mod100 = n % 100
        if (11...13).contains(mod100) {
            suffix = "th"
        } else {
            switch n % 10 {
            case 1: suffix = "st"
            case 2: suffix = "nd"
            case 3: suffix = "rd"
            default: suffix = "th"
            }
        }
        return "\(n)\(suffix)"
    }
}
