import SwiftUI

struct SundayDetailView: View {
    let sunday: LiturgicalSunday
    @EnvironmentObject private var store: LectionaryStore
    @State private var readingSet: SundayReadingSet?
    @State private var isLoading = false

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .full
        df.timeZone = TimeZone(identifier: "UTC")
        return df
    }()

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(sunday.name).font(.title2.bold())
                    Text(Self.dateFormatter.string(from: sunday.date))
                        .foregroundStyle(.secondary)
                    Text("\(sunday.season.rawValue) · Cycle \(sunday.cycle.rawValue)")
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }

            Section {
                NavigationLink {
                    MassWalkthroughView(sunday: sunday)
                } label: {
                    Label("Follow Along During Mass", systemImage: "text.book.closed")
                }
            }

            Section("Today's Readings") {
                if isLoading {
                    ProgressView()
                } else if let readingSet {
                    ForEach(readingSet.readings, id: \.label) { citation in
                        NavigationLink {
                            ReadingTextView(citation: citation)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(citation.label).font(.subheadline.bold())
                                Text(citation.citation).foregroundStyle(.secondary)
                            }
                        }
                    }
                    Text(readingSet.source.rawValue)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    Text("Readings aren't available offline for this Sunday yet. Connect to the internet to fetch them from usccb.org.")
                        .foregroundStyle(.secondary)
                        .font(.footnote)
                }
            }
        }
        .navigationTitle(sunday.season == .ordinaryTime ? "Sunday" : sunday.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        readingSet = await store.readings(for: sunday)
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        SundayDetailView(sunday: LiturgicalCalendar.describe(sunday: Date()))
    }
    .environmentObject(AppSettings())
    .environmentObject(LectionaryStore.shared)
}
