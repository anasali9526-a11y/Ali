import Foundation
import SwiftUI
import Combine

enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .system: return "appearance.system"
        case .light: return "appearance.light"
        case .dark: return "appearance.dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system, english, arabic

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .system: return "language.system"
        case .english: return "language.english"
        case .arabic: return "language.arabic"
        }
    }

    var locale: Locale {
        switch self {
        case .system: return .autoupdatingCurrent
        case .english: return Locale(identifier: "en")
        case .arabic: return Locale(identifier: "ar")
        }
    }
}

enum SearchEngine: String, CaseIterable, Identifiable {
    case google, bing, duckDuckGo, yahoo

    var id: String { rawValue }

    var title: String {
        switch self {
        case .google: return "Google"
        case .bing: return "Bing"
        case .duckDuckGo: return "DuckDuckGo"
        case .yahoo: return "Yahoo"
        }
    }

    func searchURL(for query: String) -> URL {
        let q = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        switch self {
        case .google:
            return URL(string: "https://www.google.com/search?q=\(q)")!
        case .bing:
            return URL(string: "https://www.bing.com/search?q=\(q)")!
        case .duckDuckGo:
            return URL(string: "https://duckduckgo.com/?q=\(q)")!
        case .yahoo:
            return URL(string: "https://search.yahoo.com/search?p=\(q)")!
        }
    }
}

@MainActor
final class AppModel: ObservableObject {
    @AppStorage("appearance") var appearanceRaw: String = AppAppearance.dark.rawValue
    @AppStorage("language") var languageRaw: String = AppLanguage.system.rawValue
    @AppStorage("searchEngine") var searchEngineRaw: String = SearchEngine.google.rawValue
    @AppStorage("didBootstrapShortcuts") private var didBootstrapShortcuts = false
    @AppStorage("homeShowsShortcuts") var homeShowsShortcuts = true

    @Published var selectedTab: RootTab = .home
    @Published var pendingURLToOpen: URL?
    @Published var isBrowserFullscreen = false

    var appearance: AppAppearance {
        get { AppAppearance(rawValue: appearanceRaw) ?? .dark }
        set { appearanceRaw = newValue.rawValue }
    }

    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .system }
        set { languageRaw = newValue.rawValue }
    }

    var searchEngine: SearchEngine {
        get { SearchEngine(rawValue: searchEngineRaw) ?? .google }
        set { searchEngineRaw = newValue.rawValue }
    }

    func bootstrapIfNeeded() {
        // Shortcuts are seeded via SwiftData in HomeView on first appear.
        if !didBootstrapShortcuts {
            didBootstrapShortcuts = true
        }
    }

    func openInBrowser(_ url: URL) {
        pendingURLToOpen = url
        selectedTab = .browser
    }
}

enum RootTab: String, Hashable {
    case home, browser, player, settings
}
