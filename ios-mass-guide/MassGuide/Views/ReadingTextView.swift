import SwiftUI

struct ReadingTextView: View {
    let citation: ReadingCitation
    @EnvironmentObject private var store: LectionaryStore
    @EnvironmentObject private var settings: AppSettings
    @State private var readingText: ReadingText?
    @State private var isLoading = false
    @State private var failed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(citation.label)
                    .font(.caption.smallCaps())
                    .foregroundStyle(.secondary)
                Text(citation.citation)
                    .font(.title2.bold())

                if isLoading {
                    ProgressView()
                        .padding(.top, 20)
                } else if let readingText {
                    Text(readingText.text)
                        .font(.body)
                        .lineSpacing(6)
                    Text("Translation: \(readingText.translationName). This public-domain translation is used for licensing reasons — the wording differs from the NABRE text actually proclaimed at Mass.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .padding(.top, 8)
                } else if failed {
                    Text("Couldn't fetch this reading's text. Check your internet connection, or look up \(citation.citation) in a missal or Bible.")
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle(citation.label)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: settings.translation) { await load() }
    }

    private func load() async {
        isLoading = true
        failed = false
        readingText = await store.text(for: citation.citation, translation: settings.translation)
        failed = readingText == nil
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        ReadingTextView(citation: ReadingCitation(label: "Gospel", citation: "Matthew 16:13-20"))
    }
    .environmentObject(AppSettings())
    .environmentObject(LectionaryStore.shared)
}
