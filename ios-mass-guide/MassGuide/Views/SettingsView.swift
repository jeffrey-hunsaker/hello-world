import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Translation", selection: $settings.translation) {
                        ForEach(BibleTranslation.allCases) { translation in
                            Text(translation.displayName).tag(translation)
                        }
                    }
                } header: {
                    Text("Scripture Translation")
                } footer: {
                    Text("At Mass, readings are proclaimed from the New American Bible, Revised Edition (NABRE), which is copyrighted and can't be redistributed here. This app fetches free, public-domain translations instead, so wording will differ from what's read aloud.")
                }

                Section {
                    Toggle("Ascension on Sunday", isOn: $settings.ascensionOnSunday)
                } header: {
                    Text("Ascension of the Lord")
                } footer: {
                    Text("Most U.S. dioceses now celebrate the Ascension on the following Sunday rather than the Thursday 40 days after Easter. Turn this off if your diocese keeps it on Thursday.")
                }

                Section("About the Data") {
                    Label("Sunday readings' citations are fetched live from USCCB's public readings calendar, cached for offline use, with a small bundled fallback list.", systemImage: "book")
                        .font(.footnote)
                    Label("The Order of Mass text is the assembly's parts from the current (2011) Roman Missal, Third Edition, English translation.", systemImage: "text.book.closed")
                        .font(.footnote)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView().environmentObject(AppSettings())
}
