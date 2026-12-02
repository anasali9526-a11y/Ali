import Foundation

/// Built-in shortcuts. Brand marks load from each site's favicon at runtime.
/// Trademark notice: logos/names belong to their owners; used for navigation only.
enum DefaultShortcuts {
    struct Seed: Hashable {
        let title: String
        let url: URL
        let symbol: String
        let accentHex: String
    }

    static let all: [Seed] = [
        .init(title: "YouTube", url: URL(string: "https://www.youtube.com")!, symbol: "play.rectangle.fill", accentHex: "FF0000"),
        .init(title: "YouTube Music", url: URL(string: "https://music.youtube.com")!, symbol: "music.note", accentHex: "FF0033"),
        .init(title: "Netflix", url: URL(string: "https://www.netflix.com")!, symbol: "play.tv.fill", accentHex: "E50914"),
        .init(title: "Google", url: URL(string: "https://www.google.com")!, symbol: "magnifyingglass", accentHex: "4285F4"),
        .init(title: "TikTok", url: URL(string: "https://www.tiktok.com")!, symbol: "music.quarternote.3", accentHex: "69C9D0"),
        .init(title: "Facebook", url: URL(string: "https://www.facebook.com")!, symbol: "person.2.fill", accentHex: "1877F2"),
        .init(title: "Instagram", url: URL(string: "https://www.instagram.com")!, symbol: "camera.fill", accentHex: "E4405F"),
        .init(title: "X", url: URL(string: "https://x.com")!, symbol: "bubble.left.and.bubble.right.fill", accentHex: "111111"),
        .init(title: "Twitch", url: URL(string: "https://www.twitch.tv")!, symbol: "dot.radiowaves.left.and.right", accentHex: "9146FF"),
        .init(title: "Vimeo", url: URL(string: "https://vimeo.com")!, symbol: "v.circle.fill", accentHex: "1AB7EA"),
        .init(title: "Dailymotion", url: URL(string: "https://www.dailymotion.com")!, symbol: "play.circle.fill", accentHex: "00AAFF"),
        .init(title: "Shahid", url: URL(string: "https://shahid.mbc.net")!, symbol: "tv.fill", accentHex: "00A3E0"),
        .init(title: "STARZPLAY", url: URL(string: "https://www.starzplay.com")!, symbol: "star.circle.fill", accentHex: "000000"),
        .init(title: "Amazon Prime Video", url: URL(string: "https://www.primevideo.com")!, symbol: "shippingbox.fill", accentHex: "00A8E1"),
        .init(title: "Disney+", url: URL(string: "https://www.disneyplus.com")!, symbol: "sparkles.tv", accentHex: "113CCF"),
        .init(title: "Apple TV+", url: URL(string: "https://tv.apple.com")!, symbol: "apple.logo", accentHex: "000000"),
        .init(title: "Spotify", url: URL(string: "https://open.spotify.com")!, symbol: "headphones", accentHex: "1DB954"),
        .init(title: "SoundCloud", url: URL(string: "https://soundcloud.com")!, symbol: "waveform", accentHex: "FF5500"),
        .init(title: "Reddit", url: URL(string: "https://www.reddit.com")!, symbol: "text.bubble.fill", accentHex: "FF4500"),
        .init(title: "Telegram", url: URL(string: "https://web.telegram.org")!, symbol: "paperplane.fill", accentHex: "229ED9")
    ]

    static func faviconURL(for siteURL: URL, size: Int = 128) -> URL? {
        guard let host = siteURL.host else { return nil }
        return URL(string: "https://www.google.com/s2/favicons?domain=\(host)&sz=\(size)")
    }
}
