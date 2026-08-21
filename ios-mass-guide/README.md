# Mass Guide

A SwiftUI iOS app that follows along with the Sunday Mass (Roman Rite,
Ordinary Form, USA calendar): it tells you which Sunday it is, what the
readings are, and gives you the assembly's spoken/sung responses for every
part of the Mass so you can pray along.

## What it does

- **Liturgical calendar** — computes the current/upcoming Sunday's name,
  season, and Lectionary cycle (A/B/C) from the actual Roman Calendar rules
  (Easter via the Gregorian algorithm, Advent/Lent/Easter/Ordinary Time
  boundaries, Trinity Sunday, Corpus Christi, Christ the King, etc.). See
  `MassGuide/Models/LiturgicalCalendar.swift`.
- **Today's readings** — fetches the First Reading, Psalm, Second Reading,
  and Gospel citations for any Sunday from USCCB's public readings
  calendar, caches them on-device, and falls back to a small bundled seed
  list when offline. Full verse text is pulled from a free public-domain
  translation (World English Bible by default; KJV/ASV/BBE also available)
  via bible-api.com.
- **Order of Mass** — a scrollable, always-available guide through the
  entire Mass (Introductory Rites → Liturgy of the Word → Liturgy of the
  Eucharist → Concluding Rites), with the assembly's parts in the current
  (2011) Roman Missal, Third Edition translation highlighted so you can
  follow along and respond correctly.

## Why the readings aren't the exact words read at Mass

The Lectionary used at Mass in the U.S. is translated from the *New
American Bible, Revised Edition (NABRE)*, which is copyrighted by the
USCCB/Confraternity of Christian Doctrine — it isn't licensable for
redistribution in an app like this. So the app instead:

1. Fetches the correct **citations** (e.g. "Isaiah 22:19-23") — factual
   references, not copyrighted text — from USCCB's public readings page.
2. Looks up the actual verse **text** in a public-domain translation.

The passages will be the same; the wording will differ from what the
lector proclaims. If you get (or already have) a licensed NABRE source,
swap it into `ScriptureTextService.swift`.

### A note on the citation scraper

`USCCBReadingsService.swift` parses USCCB's readings page as plain text
looking for section labels ("Reading 1", "Responsorial Psalm", etc.)
followed by a citation. It's intentionally tolerant of markup rather than
tied to specific CSS classes, but if USCCB changes their page structure
significantly, this may need updating. Three Sundays (Aug 23, Aug 30, and
Sep 13, 2026) were manually verified and bundled as an offline seed/cache
primer — everything else relies on the live fetch, with cache built up as
you use the app.

## Building

Open `MassGuide.xcodeproj` in Xcode (15+), select a simulator or device,
and Run. No external dependencies — it's pure SwiftUI + Foundation, so
there's nothing to install via SPM/CocoaPods.

- Deployment target: iOS 16.0
- No API keys required (USCCB readings page and bible-api.com are both
  free/public, no authentication)

## Settings

- **Translation** — choose which public-domain Bible translation is used
  for reading text.
- **Ascension on Sunday** — most U.S. dioceses transfer the Ascension to
  the following Sunday rather than keeping it on Thursday; toggle this to
  match your diocese.

## Known limitations

- Feast days and weekday Masses aren't covered — this is Sunday-focused,
  as requested.
- The Universal Prayer (Prayer of the Faithful) response can vary by
  parish; the app notes the common "Lord, hear our prayer" but doesn't
  assume it.
- Only Eucharistic Prayer II's Memorial Acclamation option is shown as the
  representative example; the priest may use a different Eucharistic
  Prayer or a different one of the three acclamation options, which he
  announces at Mass.
