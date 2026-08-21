import Foundation

final class AppSettings: ObservableObject {
    @Published var translation: BibleTranslation {
        didSet { UserDefaults.standard.set(translation.rawValue, forKey: "bibleTranslation") }
    }
    @Published var ascensionOnSunday: Bool {
        didSet {
            UserDefaults.standard.set(ascensionOnSunday, forKey: "ascensionOnSunday")
            LiturgicalCalendar.ascensionTransferredToSunday = ascensionOnSunday
        }
    }

    init() {
        let savedTranslation = UserDefaults.standard.string(forKey: "bibleTranslation")
            .flatMap(BibleTranslation.init(rawValue:)) ?? .web
        let hasSavedAscension = UserDefaults.standard.object(forKey: "ascensionOnSunday") != nil
        let savedAscension = hasSavedAscension ? UserDefaults.standard.bool(forKey: "ascensionOnSunday") : true

        self.translation = savedTranslation
        self.ascensionOnSunday = savedAscension
        LiturgicalCalendar.ascensionTransferredToSunday = savedAscension
    }
}
