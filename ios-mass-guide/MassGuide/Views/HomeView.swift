import SwiftUI

struct HomeView: View {
    private let sundays = LiturgicalCalendar.upcomingSundays(count: 12)

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .full
        df.timeZone = TimeZone(identifier: "UTC")
        return df
    }()

    var body: some View {
        NavigationStack {
            List(sundays) { sunday in
                NavigationLink(value: sunday) {
                    row(for: sunday)
                }
            }
            .navigationTitle("Upcoming Sundays")
            .navigationDestination(for: LiturgicalSunday.self) { sunday in
                SundayDetailView(sunday: sunday)
            }
        }
    }

    private func row(for sunday: LiturgicalSunday) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(sunday.name)
                .font(.headline)
            HStack {
                Text(Self.dateFormatter.string(from: sunday.date))
                Spacer()
                Text("Cycle \(sunday.cycle.rawValue)")
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

extension LiturgicalSunday: Hashable {
    static func == (lhs: LiturgicalSunday, rhs: LiturgicalSunday) -> Bool {
        lhs.date == rhs.date
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(date)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppSettings())
        .environmentObject(LectionaryStore.shared)
}
