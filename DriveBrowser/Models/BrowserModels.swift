import Foundation
import SwiftData

@Model
final class BrowserHistoryEntry {
    var id: UUID
    var title: String
    var urlString: String
    var visitedAt: Date

    init(title: String, url: URL, visitedAt: Date = .now) {
        self.id = UUID()
        self.title = title
        self.urlString = url.absoluteString
        self.visitedAt = visitedAt
    }

    var url: URL? { URL(string: urlString) }
}

@Model
final class BookmarkItem {
    var id: UUID
    var title: String
    var urlString: String
    var createdAt: Date
    var sortOrder: Int

    init(title: String, url: URL, sortOrder: Int = 0) {
        self.id = UUID()
        self.title = title
        self.urlString = url.absoluteString
        self.createdAt = .now
        self.sortOrder = sortOrder
    }

    var url: URL? { URL(string: urlString) }
}

@Model
final class SiteShortcut {
    var id: UUID
    var title: String
    var urlString: String
    var symbolName: String
    var accentHex: String
    var sortOrder: Int
    var isBuiltIn: Bool
    var createdAt: Date

    init(
        title: String,
        url: URL,
        symbolName: String,
        accentHex: String,
        sortOrder: Int,
        isBuiltIn: Bool = false
    ) {
        self.id = UUID()
        self.title = title
        self.urlString = url.absoluteString
        self.symbolName = symbolName
        self.accentHex = accentHex
        self.sortOrder = sortOrder
        self.isBuiltIn = isBuiltIn
        self.createdAt = .now
    }

    var url: URL? { URL(string: urlString) }

    var accentColor: String { accentHex }
}

@Model
final class SavedSessionHint {
    /// Reminder that WKWebView HTTPCookieStore persists cookies for login sessions.
    var id: UUID
    var host: String
    var note: String
    var updatedAt: Date

    init(host: String, note: String = "Login session cookies retained by WKWebView") {
        self.id = UUID()
        self.host = host
        self.note = note
        self.updatedAt = .now
    }
}

struct BrowserTab: Identifiable, Hashable {
    let id: UUID
    var title: String
    var url: URL?
    var isLoading: Bool
    var canGoBack: Bool
    var canGoForward: Bool
    var estimatedProgress: Double

    init(
        id: UUID = UUID(),
        title: String = "New Tab",
        url: URL? = nil,
        isLoading: Bool = false,
        canGoBack: Bool = false,
        canGoForward: Bool = false,
        estimatedProgress: Double = 0
    ) {
        self.id = id
        self.title = title
        self.url = url
        self.isLoading = isLoading
        self.canGoBack = canGoBack
        self.canGoForward = canGoForward
        self.estimatedProgress = estimatedProgress
    }
}
