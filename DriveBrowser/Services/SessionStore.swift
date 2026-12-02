import Foundation
import WebKit

@MainActor
final class SessionStore: ObservableObject {
    static let shared = SessionStore()

    @Published private(set) var cookieHosts: [String] = []
    @Published var statusMessage: String?

    func refreshHosts() async {
        let store = WKWebsiteDataStore.default()
        let cookies = await store.httpCookieStore.allCookies()
        let hosts = Set(cookies.compactMap { $0.domain.trimmingCharacters(in: CharacterSet(charactersIn: ".")) })
        cookieHosts = hosts.sorted()
    }

    func clearAll() async {
        let store = WKWebsiteDataStore.default()
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        let records = await store.dataRecords(ofTypes: types)
        await store.removeData(ofTypes: types, for: records)
        await refreshHosts()
        statusMessage = String(localized: "sessions.clearedAll")
    }

    func clear(host: String) async {
        let store = WKWebsiteDataStore.default()
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        let records = await store.dataRecords(ofTypes: types)
        let matched = records.filter {
            $0.displayName.contains(host) || host.contains($0.displayName)
        }
        await store.removeData(ofTypes: types, for: matched)
        await refreshHosts()
        statusMessage = String(localized: "sessions.clearedHost") + ": \(host)"
    }
}
