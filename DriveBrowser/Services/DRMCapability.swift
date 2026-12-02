import Foundation

/// Honest DRM guidance — no fake playback claims.
enum DRMCapability {
    struct Notice: Identifiable, Equatable {
        let id = UUID()
        let titleKey: String
        let messageKey: String
    }

    static func notice(for host: String?) -> Notice? {
        guard let host = host?.lowercased() else { return nil }
        let drmHosts = [
            "netflix.com", "disneyplus.com", "primevideo.com", "tv.apple.com",
            "shahid.mbc.net", "starzplay.com", "hulu.com", "max.com"
        ]
        if drmHosts.contains(where: { host == $0 || host.hasSuffix(".\($0)") }) {
            return Notice(
                titleKey: "drm.title",
                messageKey: "drm.message"
            )
        }
        return nil
    }
}
