import Foundation

enum URLRouter {
    static func resolve(input: String, searchEngine: SearchEngine) -> URL? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let url = URL(string: trimmed), url.scheme == "http" || url.scheme == "https" {
            return url
        }

        if trimmed.contains(".") && !trimmed.contains(" ") {
            if let url = URL(string: "https://\(trimmed)") {
                return url
            }
        }

        return searchEngine.searchURL(for: trimmed)
    }

    static func isLikelyMediaURL(_ url: URL) -> Bool {
        let path = url.path.lowercased()
        let ext = url.pathExtension.lowercased()
        if ["mp4", "m3u8", "m3u", "mov", "m4v"].contains(ext) { return true }
        if path.contains(".m3u8") || path.contains(".mp4") { return true }
        return false
    }

    static func isHLS(_ url: URL) -> Bool {
        url.pathExtension.lowercased() == "m3u8" || url.absoluteString.lowercased().contains(".m3u8")
    }
}
