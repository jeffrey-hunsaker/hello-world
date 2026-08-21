import SwiftUI

struct MassWalkthroughView: View {
    let sunday: LiturgicalSunday
    @EnvironmentObject private var store: LectionaryStore
    @State private var readingSet: SundayReadingSet?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12, pinnedViews: [.sectionHeaders]) {
                    ForEach(MassSection.allCases, id: \.self) { section in
                        Section {
                            ForEach(OrderOfMassData.parts.filter { $0.section == section }) { part in
                                partRow(part)
                            }
                        } header: {
                            Text(section.rawValue)
                                .font(.headline)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.thinMaterial)
                        }
                        .id(section)
                    }
                }
            }
            .safeAreaInset(edge: .top) {
                jumpBar(proxy: proxy)
            }
        }
        .navigationTitle(sunday.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { readingSet = await store.readings(for: sunday) }
    }

    private func jumpBar(proxy: ScrollViewProxy) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MassSection.allCases, id: \.self) { section in
                    Button(shortName(section)) {
                        withAnimation { proxy.scrollTo(section, anchor: .top) }
                    }
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.accentColor.opacity(0.15)))
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
        }
        .background(.bar)
    }

    private func shortName(_ section: MassSection) -> String {
        switch section {
        case .introductoryRites: return "Introductory"
        case .liturgyOfTheWord: return "Word"
        case .liturgyOfTheEucharist: return "Eucharist"
        case .concludingRites: return "Concluding"
        }
    }

    @ViewBuilder
    private func partRow(_ part: MassPart) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(part.title)
                .font(.caption)
                .foregroundStyle(.secondary)

            switch part.speaker {
            case .peopleResponse, .all:
                Text(annotatedText(for: part))
                    .font(.body.weight(.semibold))
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.accentColor.opacity(0.12)))
                Text(part.speaker == .all ? "Said by all" : "Your response")
                    .font(.caption2)
                    .foregroundStyle(Color.accentColor)
            case .priest:
                Text(annotatedText(for: part))
                    .font(.body)
                    .foregroundStyle(.primary)
            case .instruction:
                Text(annotatedText(for: part))
                    .font(.body.italic())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }

    /// For the placeholder rows ("Today's First Reading — see the Readings tab"),
    /// splice in the actual citation once it's loaded.
    private func annotatedText(for part: MassPart) -> String {
        guard let readingSet else { return part.text }
        let label: String?
        switch part.title {
        case "First Reading": label = "Reading 1"
        case "Responsorial Psalm": label = "Responsorial Psalm"
        case "Second Reading": label = "Reading 2"
        case "Gospel": label = "Gospel"
        default: label = nil
        }
        guard let label, let citation = readingSet.readings.first(where: { $0.label == label }) else {
            return part.text
        }
        return "\(citation.citation)"
    }
}

#Preview {
    NavigationStack {
        MassWalkthroughView(sunday: LiturgicalCalendar.describe(sunday: Date()))
    }
    .environmentObject(AppSettings())
    .environmentObject(LectionaryStore.shared)
}
